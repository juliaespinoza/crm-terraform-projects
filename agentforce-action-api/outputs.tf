output "api_url" {
  description = "URL for the Salesforce Named Credential."
  value       = aws_apigatewayv2_api.actions.api_endpoint
}

output "token_url" {
  description = "Token endpoint for the External Credential."
  value       = "https://${aws_cognito_user_pool_domain.token.domain}.auth.${var.region}.amazoncognito.com/oauth2/token"
}

output "client_id" {
  value = aws_cognito_user_pool_client.salesforce.id
}

output "client_secret" {
  value     = aws_cognito_user_pool_client.salesforce.client_secret
  sensitive = true
}
