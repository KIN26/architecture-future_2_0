terraform {
  required_version = ">= 1.0"
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

resource "docker_network" "app_network" {
  name = "${var.app_name}-network-${var.environment}"
  driver = "bridge"

  labels {
    label = "environment"
    value = var.environment
  }

  labels {
    label = "project"
    value = var.app_name
  }

  ipam_config {
    subnet = var.network_subnet
    gateway = var.network_gateway
  }
}

resource "docker_image" "redis" {
  name = "redis:${var.redis_version}-alpine"
  keep_locally = true
}

resource "docker_container" "redis" {
  name = "${var.app_name}-redis-${var.environment}"
  image = docker_image.redis.image_id
  restart = var.restart_policy

  networks_advanced {
    name = docker_network.app_network.name
    ipv4_address = var.redis_ip_address
  }

  volumes {
    container_path = "/data"
    volume_name = docker_volume.redis_data.name
  }

  ports {
    internal = 6379
    external = var.redis_external_port
    ip = "0.0.0.0"
  }

  env = [
    "REDIS_PORT=6379",
    "REDIS_DB=${var.redis_db}"
  ]

  healthcheck {
    test = ["CMD", "redis-cli", "--raw", "incr", "ping"]
    interval = "30s"
    timeout = "10s"
    retries = 5
    start_period = "10s"
  }

  labels {
    label = "service"
    value = "redis"
  }

  labels {
    label = "environment"
    value = var.environment
  }
}

resource "docker_volume" "redis_data" {
  name = "${var.app_name}-redis-data-${var.environment}"

  labels {
    label = "service"
    value = "redis"
  }

  labels {
    label = "environment"
    value = var.environment
  }
}

resource "docker_image" "fastapi_app" {
  name = "${var.app_name}:${var.app_version}"

  build {
    context = "${path.module}/app"
    dockerfile = "${path.module}/Dockerfile"
    build_args = {
      APP_VERSION = var.app_version
    }
  }

  triggers = {
    dir_sha1 = sha1(join("", [
      for f in fileset("${path.module}/app", "**") : filesha1("${path.module}/app/${f}")
    ]))
  }

  keep_locally = true
}

resource "docker_container" "fastapi_app" {
  name = "${var.app_name}-api-${var.environment}"
  image = docker_image.fastapi_app.image_id
  restart = var.restart_policy

  networks_advanced {
    name = docker_network.app_network.name
    ipv4_address = var.api_ip_address
  }

  ports {
    internal = 8000
    external = var.api_external_port
    ip = "0.0.0.0"
    protocol = "tcp"
  }

  env = [
    "REDIS_HOST=${var.redis_ip_address}",
    "REDIS_PORT=6379",
    "REDIS_DB=${var.redis_db}",
    "ITEMS_PREFIX=${var.items_prefix}",
    "ENVIRONMENT=${var.environment}",
    "APP_VERSION=${var.app_version}",
    "API_HOST=0.0.0.0",
    "API_PORT=8000"
  ]

  depends_on = [
    docker_container.redis
  ]

  healthcheck {
    test = ["CMD-SHELL", "curl -f http://localhost:8000/api/v1/items || exit 1"]
    interval = "30s"
    timeout = "10s"
    retries = 3
    start_period = "20s"
  }

  labels {
    label = "service"
    value = "api"
  }

  labels {
    label = "environment"
    value = var.environment
  }

  labels {
    label = "version"
    value = var.app_version
  }
}