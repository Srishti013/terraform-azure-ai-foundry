# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-07-14

### Added

- Initial release.
- `modules/supporting` — Key Vault (RBAC authorization), Storage Account (blob versioning on, hierarchical namespace off), Log Analytics Workspace (PerGB2018, 30-day retention), and Application Insights linked to Log Analytics.
- `modules/ai-search` — Azure AI Search service (Standard SKU by default), system-assigned managed identity, RBAC role assignment for Foundry, and diagnostic settings.
- `modules/foundry` — Azure AI Foundry Hub and Project via the AzAPI provider, system-assigned managed identity, connections to AI Search and Storage, and diagnostic settings.
- `examples/dev` — runnable end-to-end deployment wiring all three modules.
- Public and private endpoint deployment modes behind a single `enable_private_endpoints` flag.
- GitHub Actions workflow running `terraform fmt`, `validate`, `tflint`, and `checkov`.
- Architecture and design-decision documentation.

[Unreleased]: https://github.com/srishti-ahlawat/terraform-azure-ai-foundry/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/srishti-ahlawat/terraform-azure-ai-foundry/releases/tag/v0.1.0
