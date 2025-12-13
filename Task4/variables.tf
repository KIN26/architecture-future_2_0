variable "app_name" {
  description = "Название приложения"
  type = string
  default = "fastapi-task4"
}

variable "environment" {
  description = "Окружение (dev, staging, prod)"
  type = string
  default = "dev"

  validation {
    condition = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Допустимые значения: dev, staging, prod"
  }
}

variable "app_version" {
  description = "Версия приложения"
  type = string
  default = "1.0.0"
}

variable "api_external_port" {
  description = "Внешний порт для FastAPI приложения"
  type = number
  default = 8000
}

variable "redis_external_port" {
  description = "Внешний порт для Redis"
  type = number
  default = 6379
}

variable "redis_db" {
  description = "Номер базы данных Redis"
  type = number
  default = 0
}

variable "redis_version" {
  description = "Версия Redis"
  type = string
  default = "7.2"
}

variable "restart_policy" {
  description = "Политика перезапуска контейнеров"
  type  = string
  default = "unless-stopped"

  validation {
    condition = contains(["no", "always", "unless-stopped", "on-failure"], var.restart_policy)
    error_message = "Допустимые значения: no, always, unless-stopped, on-failure"
  }
}

variable "network_subnet" {
  description = "Подсеть для Docker сети"
  type = string
  default = "172.20.0.0/24"
}

variable "network_gateway" {
  description = "Шлюз для Docker сети"
  type = string
  default = "172.20.0.1"
}

variable "redis_ip_address" {
  description = "Статический IP адрес для Redis в Docker сети"
  type = string
  default = "172.20.0.10"
}

variable "api_ip_address" {
  description = "Статический IP адрес для FastAPI в Docker сети"
  type = string
  default = "172.20.0.20"
}

variable "items_prefix" {
  description = "Префикс для ключей Redis"
  type = string
  default = "task4"
}