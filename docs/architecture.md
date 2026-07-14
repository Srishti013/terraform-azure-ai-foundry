# Architecture

This document describes the components, data flow, network topology, and identity model of the Azure AI Foundry environment provisioned by this repository.

## Component diagram

```mermaid
flowchart TD
    subgraph RG[Resource Group]
        Hub[AI Foundry Hub]
        Proj[AI Foundry Project]
        Search[Azure AI Search]
        SA[Storage Account]
        KV[Key Vault]
        LAW[Log Analytics Workspace]
        AI[Application Insights]

        Proj -->|child workspace| Hub
        Hub -->|CognitiveSearch connection| Search
        Hub -->|AzureBlob connection| SA
        Hub -->|secrets| KV
        Hub -->|telemetry| AI
        AI -->|linked| LAW

        Hub -.diagnostics.-> LAW
        Search -.diagnostics.-> LAW
        SA -.diagnostics.-> LAW
        KV -.diagnostics.-> LAW
    end
```

At the top sits the **AI Foundry Hub**, the shared workspace that owns storage, secrets, and telemetry. The **Project** is a child workspace scoped to a specific initiative. The Hub connects out to **Azure AI Search** (retrieval/vector store) and the **Storage Account** (artifacts, prompt flows, uploaded data). Every resource forwards logs and metrics to **Log Analytics**, and **Application Insights** provides the application-level telemetry surface.

## Data flow

1. A developer or app authenticates to the **Project** using Entra ID.
2. The Project runs prompt flows / evaluations that read and write artifacts to the **Storage Account** via the Hub's `AzureBlob` connection.
3. Retrieval-augmented generation queries hit **Azure AI Search** through the Hub's `CognitiveSearch` connection, authenticated with the Hub's managed identity (no keys).
4. Secrets (model endpoints, connection strings) are resolved from **Key Vault** using RBAC.
5. All operational logs and metrics flow to **Log Analytics**; application traces flow to **Application Insights**.

## Network topology

The `enable_private_endpoints` flag switches the entire environment between two modes.

### Public mode (`enable_private_endpoints = false`)

```mermaid
flowchart LR
    Client[Client / Developer] -->|HTTPS + Entra ID| Hub[AI Foundry Hub]
    Hub --> Search[Azure AI Search]
    Hub --> SA[Storage Account]
    Hub --> KV[Key Vault]
```

Services expose public endpoints protected by Entra ID authentication and service-level network ACLs (`AzureServices` bypass). Suitable for dev/test and rapid iteration.

### Private mode (`enable_private_endpoints = true`)

```mermaid
flowchart LR
    subgraph VNet[Virtual Network]
        Subnet[Private Endpoint Subnet]
    end
    Client[Client / Developer] -->|Private DNS| Subnet
    Subnet --> PE1[PE: Search] --> Search[Azure AI Search]
    Subnet --> PE2[PE: Storage] --> SA[Storage Account]
    Subnet --> PE3[PE: Key Vault] --> KV[Key Vault]
```

Public network access is disabled on Key Vault, Storage, Search, and the Hub. Traffic flows exclusively through private endpoints in the caller-supplied subnet. You are responsible for the VNet, subnet, and Private DNS zones (intentionally out of scope so this composes with an existing landing zone).

## Identity model

The environment is key-less end to end. The managed identity chain:

```mermaid
flowchart TD
    HubMI[Hub System-Assigned Identity]
    ProjMI[Project System-Assigned Identity]
    SearchMI[Search System-Assigned Identity]

    HubMI -->|Search Index Data Contributor| Search[Azure AI Search]
    HubMI -->|Search Service Contributor| Search
    HubMI -->|resolves secrets| KV[Key Vault]
    HubMI -->|reads/writes blobs| SA[Storage Account]
```

- The **Hub** and **Project** each receive a system-assigned managed identity.
- The **Hub identity** is granted `Search Index Data Contributor` and `Search Service Contributor` on the Search service — the least privilege needed to manage and query indexes.
- Key Vault uses **RBAC authorization**, so access is granted via role assignments rather than access policies.
- Storage has **shared access keys disabled**; callers use Entra ID exclusively.

No service principals, no client secrets, no access keys ever land in Terraform state.
