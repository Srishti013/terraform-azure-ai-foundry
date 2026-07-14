# Design decisions

The "why" behind the choices in this repository. Every decision below was made with production operability, security review, and long-term maintenance in mind.

## Why AzAPI for Foundry resources

Azure AI Foundry Hubs and Projects are `Microsoft.MachineLearningServices/workspaces` resources differentiated by `kind`. The AzureRM provider's `azurerm_machine_learning_workspace` does not yet expose the Foundry-specific properties (`kind = "Hub"/"Project"`, `hubResourceId`, the connection sub-resources) in a stable, complete way. The **AzAPI** provider talks directly to the ARM REST API, so I get day-one access to the latest API version (`2024-10-01`) without waiting for AzureRM to catch up. The trade-off is slightly more verbose `body` blocks and manual `response_export_values` for outputs — an acceptable cost for correctness and forward compatibility. As AzureRM matures its Foundry coverage, individual resources can be migrated with `moved` blocks.

## Why RBAC over access policies for Key Vault

Access policies are per-vault, per-identity ACLs that don't integrate with Azure's central authorization plane. **RBAC authorization** (`enable_rbac_authorization = true`) means Key Vault permissions are managed the same way as every other Azure resource: through role assignments visible in Azure Policy, PIM, and access reviews. It supports least-privilege data-plane roles (e.g. `Key Vault Secrets User`), scales across many identities, and is Microsoft's recommended model. Access policies are effectively legacy.

## Why managed identity over service principals

Service principals require secret or certificate lifecycle management — rotation, expiry, and a secret that inevitably ends up in a pipeline variable or, worse, in state. **System-assigned managed identities** have no credentials to manage: Azure handles issuance and rotation, and the identity's lifecycle is bound to its resource. This keeps Terraform state free of secrets and eliminates an entire class of credential-leak incidents. The only place a human credential is used is the `az login` context that runs the deployment.

## Why separate modules vs a monolith

Three focused modules (`supporting`, `ai-search`, `foundry`) instead of one large configuration because:

- **Blast radius** — changing Search partitioning shouldn't force a re-plan of Key Vault.
- **Reuse** — the `supporting` module is generic enough to back other workloads.
- **Reviewability** — a reviewer can reason about one concern at a time.
- **Testability** — each module can be validated and documented independently.

The trade-off is a deliberate two-way relationship between `foundry` and `ai-search` (the Hub identity grants Search access; the Search endpoint feeds the Hub connection). This is resolved at the resource level so Terraform's graph stays acyclic — see the `foundry` module README.

## Why Log Analytics + Application Insights together

They answer different questions. **Log Analytics** is the platform-telemetry sink: diagnostic logs and metrics from every Azure resource, queried with KQL for security and operational analysis. **Application Insights** is the application-performance surface: request traces, dependencies, and distributed telemetry from Foundry workloads. Linking App Insights to the Log Analytics workspace (workspace-based mode) unifies billing, retention, and querying while preserving the purpose-built App Insights experience. You want both; one without the other leaves a blind spot.

## Standard vs Basic AI Search SKU

`standard` is the default because real GenAI workloads need it:

| Dimension | Basic | Standard (default) |
| --------- | ----- | ------------------ |
| Replicas / partitions | Limited (no scale-out to speak of) | Scale replicas + partitions independently |
| Storage | ~2 GB / smaller quotas | Much larger, production-grade |
| High availability | No meaningful replica HA | Multi-replica SLA |
| Semantic ranker / vector scale | Constrained | Full support at scale |

**Basic** is fine for a cost-sensitive dev/test spike, and the SKU is a single variable (`search_sku`) so you can drop down explicitly. But shipping `basic` as the default would set people up to hit ceilings the moment they load a real index — so the opinionated default is `standard`.
