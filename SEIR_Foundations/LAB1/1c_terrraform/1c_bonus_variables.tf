variable "domain_name" {
  description = "Base domain students registered (e.g., beanpieheaven.com)."
  type        = string
  default     = "beanpieheaven.com"
}

variable "app_subdomain" {
  description = "App hostname prefix (e.g., app.beanpieheaven.com)."
  type        = string
  default     = "app"
}

variable "certificate_validation_method" {
  description = "ACM validation method. Students can do DNS (Route53) or EMAIL."
  type        = string
  default     = "DNS"
}

variable "enable_waf" {
  description = "Toggle WAF creation."
  type        = bool
  default     = true
}

variable "alb_5xx_threshold" {
  description = "Alarm threshold for ALB 5xx count."
  type        = number
  default     = 10
}

variable "alb_5xx_period_seconds" {
  description = "CloudWatch alarm period."
  type        = number
  default     = 300
}

variable "alb_5xx_evaluation_periods" {
  description = "Evaluation periods for alarm."
  type        = number
  default     = 1
}

variable "alb_name" {
  type    = string
  default = "malgus-alb01"
}

variable "app_port" {
  type    = number
  default = 80
}

variable "enable_alb_access_logs" {
  description = "Enables access logs for ALB"
  type        = bool
  default     = true
}

variable "alb_access_logs_prefix" {
  description = "Enables access logs for ALB"
  type        = string
  default     = "malgus_alb01-lb"
}

variable "waf_log_destination" {
  description = "Where WAF logs should be sent: cloudwatch | firehose"
  type        = string
  default     = "firehose"
}

variable "waf_log_retention_days" {
  description = "WAF logs retention"
  type        = number
  default     = 14
}

