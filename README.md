# Terraform Azure AI Foundry

[![Azure](https://img.shields.io/badge/Azure-AI%20Foundry-0078D4?logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/products/ai-foundry)
[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.6-844FBA?logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](./LICENSE)
[![Terraform Validate](https://github.com/srishti-ahlawat/terraform-azure-ai-foundry/actions/workflows/terraform-validate.yml/badge.svg)](https://github.com/srishti-ahlawat/terraform-azure-ai-foundry/actions/workflows/terraform-validate.yml)

> Provision a production-ready Azure AI Foundry environment — Hub, Project, AI Search, Key Vault, Storage, and observability — with a single `terraform apply`.

## Why this exists

Most Azure AI Foundry samples stop at "click through the portal." I built this because real GenAI workloads need repeatable, reviewable, RBAC-first infrastructure that survives audits and scales past a demo. This repo is the opinionated starting point I wish existed when I first wired Foundry into an enterprise landing zone.

## What you get

- ✅ **Azure AI Foundry Hub + Project** provisioned via the AzAPI provider (ahead of AzureRM coverage)
- ✅ **Azure AI Search** (Standard SKU, configurable) with RBAC access for Foundry
- ✅ **Key Vault** in RBAC-authorization mode — no legacy access policies
- ✅ **Storage Account** with blob versioning on and hierarchical namespace off
- ✅ **Log Analytics + Application Insights** wired into every resource via diagnostic settings
- ✅ **Managed identity everywhere** — zero access keys in state
- ✅ **Public or private endpoint** deployment behind a single boolean
- ✅ **CI on every PR** — `fmt`, `validate`, `tflint`, and `checkov`

## Architecture

```
Azure AI Foundry Hub ─┬─► Azure AI Search
                      ├─► Storage Account
                      ├─► Key Vault
                      └─► Log Analytics ◄── Application Insights
```

> Full component, data-flow, network, and identity diagrams live in [docs/architecture.md](./docs/architecture.md).

## Quick start

```bash
cd examples/dev
cp terraform.tfvars.example terraform.tfvars   # edit with your values
terraform init && terraform apply -var-file=terraform.tfvars
```

You'll have a working Foundry environment in under 10 minutes.

## Repo structure

```
terraform-azure-ai-foundry/
├── .github/workflows/       # CI: fmt, validate, tflint, checkov
├── modules/
│   ├── foundry/             # AI Foundry Hub + Project (AzAPI)
│   ├── ai-search/           # Azure AI Search + RBAC
│   └── supporting/          # Key Vault, Storage, Log Analytics, App Insights
├── examples/dev/            # Runnable end-to-end example
├── docs/                    # Architecture + design decisions
├── LICENSE
├── CONTRIBUTING.md
├── CHANGELOG.md
└── README.md
```

## Modules

| Module | Description | Docs |
| ------ | ----------- | ---- |
| `supporting` | Key Vault (RBAC), Storage (versioned), Log Analytics, Application Insights | [README](./modules/supporting/README.md) |
| `ai-search` | Azure AI Search + system-assigned identity + Foundry RBAC | [README](./modules/ai-search/README.md) |
| `foundry` | Azure AI Foundry Hub + Project, Search/Storage connections | [README](./modules/foundry/README.md) |

## Design decisions

The "why" behind AzAPI, RBAC-over-access-policies, managed identity, modular layout, and SKU trade-offs is documented in [docs/design-decisions.md](./docs/design-decisions.md).

## Roadmap

- [x] Core Foundry Hub + Project provisioning
- [x] Public / private endpoint toggle
- [x] Diagnostic settings on every resource
- [ ] Customer-managed keys (CMK) for Storage and Key Vault
- [ ] Model deployment automation (GPT-4o, embeddings)
- [ ] Multi-region Search replica example
- [ ] Terratest integration coverage

## About the author

**Srishti Ahlawat**
Microsoft Consultant | Azure GenAI Solutions Architect

- LinkedIn: [linkedin.com/in/your-handle](https://www.linkedin.com/in/your-handle) <!-- TODO: replace -->
- Upwork: [upwork.com/freelancers/your-handle](https://www.upwork.com/freelancers/your-handle) <!-- TODO: replace -->

Available for freelance engagements — GenAI infrastructure, Azure landing zones, and Terraform automation.

## License

[MIT](./LICENSE) © 2026 Srishti Ahlawat
