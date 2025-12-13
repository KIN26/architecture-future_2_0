output "api_endpoint" {
  description = "Конечная точка API"
  value = "http://localhost:${var.api_external_port}/api/v1"
}

output "api_documentation" {
  description = "Ссылка на документацию API"
  value = "http://localhost:${var.api_external_port}/api/v1/docs"
}

output "redis_endpoint" {
  description = "Конечная точка Redis"
  value = "redis://localhost:${var.redis_external_port}"
}

output "network_name" {
  description = "Имя Docker сети"
  value = docker_network.app_network.name
}

output "container_status" {
  description = "Статусы контейнеров"
  value = {
    redis = {
      name = docker_container.redis.name
      internal_ip = var.redis_ip_address
      external_port = var.redis_external_port
    }
    fastapi = {
      name = docker_container.fastapi_app.name
      internal_ip = var.api_ip_address
      external_port = var.api_external_port
    }
  }
}

output "deployment_info" {
  description = "Информация о развертывании"
  value = {
    app_name = var.app_name
    environment = var.environment
    app_version = var.app_version
    deployed_at = timestamp()
    components = ["redis", "fastapi"]
  }
}