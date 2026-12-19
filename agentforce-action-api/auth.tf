# OAuth client credentials: Salesforce asks for a short-lived token, then calls the API.
resource "aws_cognito_user_pool" "machines" {
  name = "${var.name}-machines"
}

resource "aws_cognito_user_pool_domain" "token" {
  domain       = var.name
  user_pool_id = aws_cognito_user_pool.machines.id
}

resource "aws_cognito_resource_server" "orders" {
  identifier   = "orders"
  name         = "Orders"
  user_pool_id = aws_cognito_user_pool.machines.id

  scope {
    scope_name        = "read"
    scope_description = "Read order status"
  }
}

resource "aws_cognito_user_pool_client" "salesforce" {
  name                                 = "salesforce"
  user_pool_id                         = aws_cognito_user_pool.machines.id
  generate_secret                      = true
  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["client_credentials"]
  allowed_oauth_scopes                 = aws_cognito_resource_server.orders.scope_identifiers
}

resource "aws_apigatewayv2_authorizer" "token" {
  api_id           = aws_apigatewayv2_api.actions.id
  name             = "salesforce-token"
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]

  jwt_configuration {
    audience = [aws_cognito_user_pool_client.salesforce.id]
    issuer   = "https://${aws_cognito_user_pool.machines.endpoint}"
  }
}
