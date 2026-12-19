# Salesforce creates the partner source; this accepts it by attaching a bus.
data "aws_cloudwatch_event_source" "salesforce" {
  name_prefix = var.event_source_prefix
}

resource "aws_cloudwatch_event_bus" "crm" {
  name              = data.aws_cloudwatch_event_source.salesforce.name
  event_source_name = data.aws_cloudwatch_event_source.salesforce.name
}

# Keep a replayable copy of everything that arrives.
resource "aws_cloudwatch_event_archive" "crm" {
  name             = "${var.name}-archive"
  event_source_arn = aws_cloudwatch_event_bus.crm.arn
  retention_days   = var.archive_days
}

# Queue for the systems that consume CRM changes, with a place for failures.
resource "aws_sqs_queue" "dead_letter" {
  name                      = "${var.name}-dlq"
  message_retention_seconds = 1209600
  sqs_managed_sse_enabled   = true
}

resource "aws_sqs_queue" "events" {
  name                       = "${var.name}-events"
  visibility_timeout_seconds = 60
  sqs_managed_sse_enabled    = true

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dead_letter.arn
    maxReceiveCount     = 5
  })
}

resource "aws_cloudwatch_event_rule" "forward" {
  name           = "${var.name}-forward"
  event_bus_name = aws_cloudwatch_event_bus.crm.name

  event_pattern = jsonencode(merge(
    { source = [{ prefix = "aws.partner/salesforce.com" }] },
    length(var.event_types) > 0 ? { "detail-type" = var.event_types } : {}
  ))
}

resource "aws_cloudwatch_event_target" "queue" {
  rule           = aws_cloudwatch_event_rule.forward.name
  event_bus_name = aws_cloudwatch_event_bus.crm.name
  arn            = aws_sqs_queue.events.arn
}

# Only this rule may write to the queue.
data "aws_iam_policy_document" "queue" {
  statement {
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.events.arn]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_cloudwatch_event_rule.forward.arn]
    }
  }
}

resource "aws_sqs_queue_policy" "events" {
  queue_url = aws_sqs_queue.events.id
  policy    = data.aws_iam_policy_document.queue.json
}

# Raise an alarm as soon as one event cannot be processed.
resource "aws_cloudwatch_metric_alarm" "failed_events" {
  alarm_name          = "${var.name}-failed-events"
  namespace           = "AWS/SQS"
  metric_name         = "ApproximateNumberOfMessagesVisible"
  statistic           = "Maximum"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  period              = 300
  evaluation_periods  = 1
  treat_missing_data  = "notBreaching"

  dimensions = {
    QueueName = aws_sqs_queue.dead_letter.name
  }
}
