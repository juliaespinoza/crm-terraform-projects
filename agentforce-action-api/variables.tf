variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Prefix for every resource name. Also used in the token domain, so it must be unique in the region."
  type        = string
  default     = "agent-action-api"
}
