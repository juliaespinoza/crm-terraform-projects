output "event_bus_name" {
  value = aws_cloudwatch_event_bus.crm.name
}

output "queue_url" {
  value = aws_sqs_queue.events.url
}
