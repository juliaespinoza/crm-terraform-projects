# Agentforce action API

A secured API that gives an Agentforce agent one narrow skill: look up the status of an order.

Agentforce action -> Named Credential (OAuth) -> API Gateway -> Lambda -> DynamoDB

1. `terraform init && terraform apply -var 'name=YOUR-UNIQUE-PREFIX'`
2. In Salesforce, create an External Credential (client credentials) with `token_url`, `client_id`, the secret (`terraform output client_secret`) and the scope `orders/read`.
3. Create a Named Credential with `api_url`.
4. Import `openapi.yaml` in External Services and add the action to your agent.

Run the function tests with `python -m unittest discover tests`.

The client secret is stored in Terraform state. Use an encrypted remote backend.
