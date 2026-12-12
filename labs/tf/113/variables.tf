variable "name" {
  description = "الاسم"
  type        = string
  default     = "default-name"

  validation {
    condition     = length(var.name) >= 3
    error_message = "الاسم لازم 3 حروف على الأقل."
  }
}

variable "environment" {
  description = "البيئة"
  type        = string
  default     = "dev"
}
