variable "region" {
  description = "AWS region that the Salesforce event relay points to."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Prefix for every resource name."
  type        = string
  default     = "crm-event-relay"
}

variable "event_source_prefix" {
  description = "Start of the partner event source name that Salesforce creates, e.g. aws.partner/salesforce.com/00Dxx..."
  type        = string
}

variable "event_types" {
  description = "Salesforce events to forward, e.g. [\"Order_Update__e\"]. An empty list forwards all of them."
  type        = list(string)
  default     = []
}

variable "archive_days" {
  description = "How long events stay available for replay."
  type        = number
  default     = 30
}
