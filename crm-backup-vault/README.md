# CRM backup vault

A daily encrypted copy of key Salesforce objects, kept in storage you own.

Salesforce -> AppFlow (daily, changed records only) -> encrypted S3 bucket -> cold storage -> expiry

1. In Amazon AppFlow, create and authorise a Salesforce connection. It needs a person to sign in, so it stays outside Terraform.
2. `terraform init`
3. `terraform apply -var 'salesforce_connection=YOUR_CONNECTION'`
4. Activate each flow in the AppFlow console.

This copies records, not metadata or files, and it is not a restore tool by itself.
