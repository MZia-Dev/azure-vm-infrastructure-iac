# 🏗️ Azure Enterprise Landing Zone Architecture

## Production-Ready Infrastructure-as-Code Diagram

```mermaid
graph LR
    subgraph GIT_GOV["🌿 GIT GOVERNANCE LAYER"]
        direction TB
        TFLINT["🔍 TFLint<br/>Static Analysis<br/>(0 Errors, 0 Warnings)"]
        TFSEC["🛡️ TFSec<br/>Security Baseline<br/>(0 Issues Found)"]
        INFRACOST["📊 Infracost<br/>Cost Governance<br/>(Pre-Deploy Estimates)"]
    end

    subgraph ENV_LAYER["🌐 ENVIRONMENT TIER LAYER"]
        direction TB
        DEV_ENV["💻 Dev Environment<br/>(Standard_LRS)"]
        PROD_ENV["🏢 Prod Environment<br/>(Premium_LRS)"]
    end

    subgraph NETWORKING["🔗 CORE NETWORKING LAYER"]
        direction TB
        VNET["🌐 Virtual Network<br/>(Per Environment)"]
        subgraph SUBNETS["📂 Subnet Layer"]
            FRONT_SUBNET["🟢 Frontend Subnet"]
            BACK_SUBNET["🔵 Backend Subnet"]
        end
        NAT_GW["🚪 NAT Gateway<br/>(Outbound Routing)"]
        DDoS["🛡️ DDoS Protection Plan"]
    end

    subgraph DEV_COMPUTE["⚡ DEV COMPUTE TIER<br/>(Standard_LRS)"]
        direction TB
        DEV_FE_VM["🖥️ Frontend VM #1<br/>(nic-fe-01 + pip-fe-01)"]
        DEV_BE_VM["🖥️ Backend VM #1<br/>(nic-be-01)"]
    end

    subgraph PROD_COMPUTE["⚡ PROD COMPUTE TIER<br/>(Premium_LRS)"]
        direction TB
        PROD_FE_VM1["🖥️ Frontend VM #1<br/>(nic-fe-01 + pip-fe-01)"]
        PROD_FE_VM2["🖥️ Frontend VM #2<br/>(nic-fe-02 + pip-fe-02)"]
        PROD_BE_VM1["🖥️ Backend VM #1<br/>(nic-be-01)"]
        PROD_BE_VM2["🖥️ Backend VM #2<br/>(nic-be-02)"]
    end

    subgraph SECURITY_MGMT["🔐 SECURITY MANAGEMENT LAYER<br/>(Standalone Module: 04_key_vault)"]
        direction TB
        KV["🔐 Azure Key Vault<br/>(Soft-Delete: 90d<br/>RBAC: Enabled)"]
        KV_SECRETS["🗝️ Dynamic Secrets<br/>(for_each Loop)"]
        ACCESS_POLICY["👤 Key Vault Contributor<br/>(Deployment Principal)"]
        RBAC["🔑 RBAC Authorization<br/>(Role-Based Access)"]
    end

    subgraph COMPLIANCE["🧹 COMPLIANCE CHECK GATES"]
        direction TB
        CLEAN_CODE["🧹 Clean-Code Headers<br/>(No Inline Comments)"]
        BRANCH_GW["🌿 Feature Branch<br/>(PR Required)"]
    end

    %% --- Git Governance Flow ---
    TFLINT -.-> ENV_LAYER
    TFSEC -.-> ENV_LAYER
    INFRACOST -.-> ENV_LAYER

    %% --- Networking to VMs ---
    VNET --> SUBNETS
    SUBNETS --> FRONT_SUBNET
    SUBNETS --> BACK_SUBNET
    FRONT_SUBNET --> DEV_FE_VM
    FRONT_SUBNET --> PROD_FE_VM1
    FRONT_SUBNET --> PROD_FE_VM2
    BACK_SUBNET --> DEV_BE_VM
    BACK_SUBNET --> PROD_BE_VM1
    BACK_SUBNET --> PROD_BE_VM2
    NAT_GW --> DEV_COMPUTE
    NAT_GW --> PROD_COMPUTE
    DDoS --> VNET

    %% --- Compute to Secrets ---
    DEV_FE_VM -->|🔑 Extract Password| KV_SECRETS
    DEV_BE_VM -->|🔑 Extract Password| KV_SECRETS
    PROD_FE_VM1 -->|🔑 Extract Password| KV_SECRETS
    PROD_FE_VM2 -->|🔑 Extract Password| KV_SECRETS
    PROD_BE_VM1 -->|🔑 Extract Password| KV_SECRETS
    PROD_BE_VM2 -->|🔑 Extract Password| KV_SECRETS

    %% --- Key Vault Internal ---
    KV --> KV_SECRETS
    ACCESS_POLICY --> KV
    RBAC --> KV

    %% --- Environment to Compute ---
    DEV_ENV --> DEV_COMPUTE
    PROD_ENV --> PROD_COMPUTE

    %% --- Compliance Flow ---
    CLEAN_CODE --> GIT_GOV
    BRANCH_GW --> GIT_GOV

    %% --- Styling ---
    classDef envLayer fill:#1e3a5f,stroke:#2d5f8f,color:#fff,font-size:14px,font-weight:bold
    classDef computeDev fill:#2d5a27,stroke:#4a8f3f,color:#fff,font-size:13px
    classDef computeProd fill:#5c2d2d,stroke:#8f4a4a,color:#fff,font-size:13px
    classDef netLayer fill:#1a3a5e,stroke:#2d6f8f,color:#fff,font-size:13px
    classDef securityLayer fill:#3d2d5c,stroke:#6f4a8f,color:#fff,font-size:13px
    classDef complianceLayer fill:#4a3a1a,stroke:#8f7f2d,color:#fff,font-size:13px
    classDef gateway fill:#2a4a3a,stroke:#4a8f6f,color:#fff,font-size:12px

    class DEV_ENV,PROD_ENV envLayer
    class DEV_COMPUTE computeDev
    class PROD_COMPUTE computeProd
    class VNET,SUBNETS,FRONT_SUBNET,BACK_SUBNET,NAT_GW,DDoS netLayer
    class SECURITY_MGMT,KV,KV_SECRETS,ACCESS_POLICY,RBAC securityLayer
    class GIT_GOV,COMPLIANCE,TFLINT,TFSEC,INFRACOST,CLEAN_CODE,BRANCH_GW complianceLayer
```

---

## 📐 Diagram Legend

| Symbol | Component | Description |
|:---:|---|---|
| 🌐 | **Networking Layer** | VNet per environment with Frontend & Backend subnets, NAT Gateway, DDoS protection |
| 💻 | **Dev Compute** | 1 Frontend VM + 1 Backend VM on Standard_LRS storage |
| 🏢 | **Prod Compute** | 2 Frontend VMs (+ Public IPs) + 2 Backend VMs on Premium_LRS storage |
| 🔐 | **Security Layer** | Standalone Key Vault with dynamic secrets via `for_each` loop |
| 🔍 | **QA Gates** | TFLint, TFSec, Infracost — all configurations audited before merge |
| 🌿 | **Git Governance** | Feature branch routing with required PR code reviews |

---

## 🔄 Data Flow Summary

```mermaid
sequenceDiagram
    participant DEV as DevOps Engineer
    participant CI as CI/CD Pipeline
    participant TF as Terraform Engine
    participant AZ as Azure Platform

    DEV->>CI: Push to feature branch
    CI->>CI: TFLint (Static Analysis)
    CI->>CI: TFSec (Security Scan)
    CI->>CI: Infracost (Cost Estimate)
    CI->>DEV: PR for Review
    DEV->>CI: Approve & Merge
    CI->>TF: terraform plan
    TF->>AZ: Create VNet + Subnets
    TF->>AZ: Provision Compute (Dev/Prod)
    TF->>AZ: Deploy Key Vault
    TF->>AZ: Generate Dynamic Secrets
    AZ->>DEV: Admin Password (Secret)
    DEV->>DEV: VM Extract Password (Secure)