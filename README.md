# azure-terraform-lab

Azure infrastructure with Terraform, run on HCP Terraform.

## bootstrap

`bootstrap/` is a one-time setup, run locally with an own Azure account.
It lets HCP Terraform deploy to Azure through OIDC (dynamic credentials),
with no client secrets.

### run
```
az login
az account set --subscription <subscription-id>
cd bootstrap
terraform init
terraform apply \
  -var tfc_organization=<org> \
  -var tfc_project=<project> \
  -var tfc_workspace=<workspace>
```

State stays local. Keep `terraform.tfstate` safe or re-import before changing.

## HCP Terraform workspace

Set these environment variables on the workspace, using the bootstrap outputs:

| Variable                  | Value                              |
|---------------------------|------------------------------------|
| `TFC_AZURE_PROVIDER_AUTH` | `true`                             |
| `TFC_AZURE_RUN_CLIENT_ID` | output `TFC_AZURE_RUN_CLIENT_ID`   |
| `ARM_TENANT_ID`           | output `ARM_TENANT_ID`             |
| `ARM_SUBSCRIPTION_ID`     | output `ARM_SUBSCRIPTION_ID`       |

Workspace runs then authenticate to Azure without stored credentials.
