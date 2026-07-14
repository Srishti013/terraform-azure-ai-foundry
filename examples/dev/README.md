# Example: `dev`

A complete, runnable Azure AI Foundry deployment wiring all three modules together: `supporting`, `ai-search`, and `foundry`.

## What it deploys

A resource group containing:

- Log Analytics + Application Insights
- Key Vault (RBAC mode) + Storage Account (blob versioning on)
- Azure AI Search (Standard SKU) with Foundry RBAC access
- Azure AI Foundry Hub + Project, connected to Search and Storage

## Prerequisites

- Terraform >= 1.6
- Azure CLI, authenticated: `az login`
- Contributor + User Access Administrator (or Owner) on the target subscription — the deployment creates RBAC role assignments.

## Quickstart (3 commands)

```bash
cp terraform.tfvars.example terraform.tfvars   # 1. edit with your subscription ID
terraform init                                 # 2. download providers
terraform apply -var-file=terraform.tfvars     # 3. deploy
```

Tear down with:

```bash
terraform destroy -var-file=terraform.tfvars
```

## Configuration

All knobs live in [terraform.tfvars.example](./terraform.tfvars.example). The only value you *must* set is `subscription_id`. To deploy in private-endpoint mode, set `enable_private_endpoints = true` and supply `private_endpoint_subnet_id`.

## Outputs

After apply, Terraform prints the Foundry Hub/Project IDs, the Search endpoint, the Key Vault URI, the Storage account name, and the Log Analytics workspace ID.
