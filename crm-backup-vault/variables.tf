variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Prefix for every resource name. The bucket name adds the account number."
  type        = string
  default     = "crm-backup-vault"
}

variable "salesforce_connection" {
  description = "Name of the Salesforce connection authorised in Amazon AppFlow."
  type        = string
}

variable "objects" {
  description = "Salesforce objects to copy every day."
  type        = set(string)
  default     = ["Account", "Contact", "Opportunity", "Case"]
}

variable "keep_days" {
  description = "Days to keep each copy."
  type        = number
  default     = 365

  validation {
    condition     = var.keep_days > 90
    error_message = "Copies move to cold storage after 90 days, so keep_days must be more than 90."
  }
}
