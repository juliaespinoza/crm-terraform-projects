output "bucket" {
  value = aws_s3_bucket.vault.bucket
}

output "flows" {
  description = "Activate these once in the AppFlow console to start the schedule."
  value       = [for flow in aws_appflow_flow.daily : flow.name]
}
