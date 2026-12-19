# Salesforce event relay

Sends Salesforce platform events to AWS, so other systems react to CRM changes instead of polling for them.

Salesforce event relay -> EventBridge partner bus -> SQS queue (with dead-letter queue, replay archive and alarm)

1. In Salesforce, create an event relay that points to your AWS account and region.
2. `terraform init`
3. `terraform plan -var 'event_source_prefix=aws.partner/salesforce.com/YOUR_ORG_ID'`
4. `terraform apply` with the same variable, then start the relay in Salesforce.

The partner source expires if no bus is attached to it, so apply soon after step 1.
