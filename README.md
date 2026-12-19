# CRM infrastructure with Terraform

| Project | What it does |
| --- | --- |
| `salesforce-event-relay` | Streams Salesforce events to AWS |
| `agentforce-action-api` | Gives an Agentforce agent a secured order lookup |
| `crm-backup-vault` | Copies key Salesforce objects to encrypted storage daily |

Reference builds. Each one creates AWS resources that cost money; run `terraform destroy` when you finish testing.
