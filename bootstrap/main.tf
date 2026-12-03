terraform {}

provider "azuread" {}

provider "azurerm" { 
  features {} 
}

data "azurerm_subscription" "current" {}

data "azuread_client_config" "current" {}

variable "tfc_organization" {
  type = string
  default = "project"
}

variable "tfc_project" {
  type    = string
  default = "Project"
}

variable "tfc_workspace" {
  type = string
  default = "project-dev"
}

resource "azuread_application" "tfc_application" {
  display_name = "hcp-terraform-infrastructure"
  owners       = [data.azuread_client_config.current.object_id]
}

resource "azuread_service_principal" "tfc_service_principal" {
  client_id                    = azuread_application.tfc_application.client_id
  app_role_assignment_required = false
  owners                       = [data.azuread_client_config.current.object_id]
}

resource "azurerm_role_assignment" "tfc_role_assignment_rbac_admin" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Role Based Access Control Administrator"
  principal_id         = azuread_service_principal.tfc_service_principal.object_id
}

resource "azurerm_role_assignment" "tfc_role_assignment_contributor" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.tfc_service_principal.object_id
}

resource "azuread_application_federated_identity_credential" "tfc_federated_credential" {
  for_each       = toset(["plan", "apply"])
  application_id = azuread_application.tfc_application.id
  display_name   = "tfc-federated-credential-${each.key}"
  description    = "HCP Terraform ${each.key} runs for workspace '${var.tfc_workspace}' (project '${var.tfc_project}', org '${var.tfc_organization}')"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://app.terraform.io"
  subject        = "organization:${var.tfc_organization}:project:${var.tfc_project}:workspace:${var.tfc_workspace}:run_phase:${each.key}"
}

output "TFC_AZURE_RUN_CLIENT_ID" {
  value = azuread_application.tfc_application.client_id
}

output "ARM_TENANT_ID" {
  value = data.azuread_client_config.current.tenant_id
}

output "ARM_SUBSCRIPTION_ID" {
  value = data.azurerm_subscription.current.subscription_id
}