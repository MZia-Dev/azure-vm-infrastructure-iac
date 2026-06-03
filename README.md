# 🌍 Azure Landing Zone — Terraform Multi-Environment Infrastructure

> 🏗️ **Production-Ready**, Multi-Environment Azure Infrastructure managed entirely through Terraform.  
> Deploy isolated **Dev** and **Prod** environments with standardized Resource Groups, Virtual Networks, and Compute instances across Azure's Central US region.

---

## 📋 Table of Contents

- [📋 Overview](#-overview)
- [🏗️ Architecture](#️-architecture)
- [📂 Project Structure](#-project-structure)
- [🔧 Prerequisites](#-prerequisites)
- [🚀 Quick Start](#-quick-start)
- [📥 Inputs (Variables)](#-inputs-variables)
- [📤 Outputs](#-outputs)
- [🛠️ Operations Guide](#️-operations-guide)
- [📦 Modules](#-modules)
- [🔒 Security & Best Practices](#-security--best-practices)
- [📝 Notes](#-notes)

---

## 🎯 Overview

This project provisions a complete **Azure Landing Zone** infrastructure across multiple environments using Terraform's modular architecture. Each environment (`dev` and `prod`) is fully isolated with its own:

- ✅ **Resource Group** — Logical container for all Azure resources
- ✅ **Virtual Network (VNet)** — Isolated network with dedicated address spaces
- ✅ **Subnets** — Application and database subnets with service endpoints
- ✅ **Compute Instances** — Azure Virtual Machines (Ubuntu 22.04 LTS)

### ✨ Key Features

| Feature | Description |
|---------|-------------|
| 🔄 **Multi-Environment** | Separate `dev` and `prod` configurations with identical module structure |
| 🧩 **Modular Design** | Reusable Terraform modules for RG, Networking, and Compute |
| 🏷️ **Tagging Strategy** | Consistent metadata tagging across all resources |
| 🔐 **Service Endpoints** | Secure connectivity to Azure Storage and SQL services |
| 📊 **State Isolation** | Independent terraform state per environment |
| 🌐 **Azure Provider** | HashiCorp Azurerm provider v4.x with feature flags |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                     Azure Subscription                              │
│  ┌──────────────────────────┐    ┌──────────────────────────┐      │
│  │    🟡 Dev Environment     │    │    🟢 Prod Environment    │      │
│  │   (environment/dev)      │    │  (environment/prod)       │      │
│  │                          │    │                           │      │
│  │  📦 rg-landing-zone-dev  │    │  📦 rg-landing-zone-prod  │      │
│  │     │                    │    │     │                     │      │
│  │  ┌─▼──────────────┐      │    │  ┌─▼──────────────┐      │      │
│  │  │  🌐 VNet:      │      │    │  │  🌐 VNet:      │      │      │
│  │  │  10.1.0.0/16   │      │    │  │  10.2.0.0/16   │      │      │
│  │  │  ┌─────────┐   │      │    │  │  ┌─────────┐   │      │      │
│  │  │  │ 📁 snet │   │      │    │  │  │ 📁 snet │   │      │      │
│  │  │  │  .app   │   │      │    │  │  │  .app   │   │      │      │
│  │  │  │10.1.1.0/│   │      │    │  │  │10.2.1.0/│   │      │      │
│  │  │  │   24    │   │      │    │  │  │   24    │   │      │      │
│  │  │  ├─────────┤   │      │    │  │  ├─────────┤   │      │      │
│  │  │  │ 📁 snet │   │      │    │  │  │ 📁 snet │   │      │      │
│  │  │  │   .db   │   │      │    │  │  │  .db    │   │      │      │
│  │  │  │10.1.2.0/│   │      │    │  │  │10.2.2.0/│   │      │      │
│  │  │  │   24    │   │      │    │  │  │   24    │   │      │      │
│  │  │  └─────────┘   │      │    │  │  └─────────┘   │      │      │
│  │  └────────────────┘      │    │  └────────────────┘      │      │
│  │                          │    │                           │      │
│  │  💻 vm-dev-01            │    │  💻 vm-prod-01            │      │
│  │  Standard_E2s_v3         │    │  Standard_E2s_v3          │      │
│  └──────────────────────────┘    └──────────────────────────┘      │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌─────────────────┐
                    │  📦 Custom      │
                    │  Terraform      │
                    │  Modules        │
                    │  ─────────────  │
                    │  01_rg          │
                    │  02_networking  │
                    │  03_compute     │
                    └─────────────────┘
```

### 🔑 Environment Isolation

| Aspect | Dev Environment | Prod Environment |
|--------|-----------------|------------------|
| **Config Path** | `environment/dev/` | `environment/prod/` |
| **Resource Group** | `rg-landing-zone-dev` | `rg-landing-zone-prod` |
| **VNet CIDR** | `10.1.0.0/16` | `10.2.0.0/16` |
| **App Subnet** | `10.1.1.0/24` | `10.2.1.0/24` |
| **DB Subnet** | `10.1.2.0/24` | `10.2.2.0/24` |
| **VM Name** | `vm-dev-01` | `vm-prod-01` |
| **VM Size** | `Standard_E2s_v3` | `Standard_E2s_v3` |
| **Disk Type** | `Standard_LRS` | `Premium_LRS` |
| **Public IP** | ✅ Enabled | ❌ Disabled |
| **Provider Features** | Minimal | Resource Group cleanup enabled |

---

## 📂 Project Structure

```
├── README.md                                    # 🌟 Project documentation (this file)
│
├── environment/                                 # 📁 Environment-specific configurations
│   ├── dev/                                     # 🟡 Development environment
│   │   ├── main.tf                              # 📝 Module calls & resource orchestration
│   │   ├── variables.tf                         # 🔧 Input variable definitions (types & schemas)
│   │   ├── outputs.tf                           # 📤 Output value exports
│   │   ├── provider.tf                          # 🔌 Terraform & Azure provider configuration
│   │   ├── terraform.tfvars                     # 📋 Variable values for dev environment
│   │   ├── terraform.tfstate                    # 💾 Dev state file (track Azure resources)
│   │   ├── terraform.tfstate.backup             # 💾 State backup snapshot
│   │   ├── .terraform.lock.hcl                  # 🔒 Provider lock file (pinned versions)
│   │   └── variables.tf.backup                  # 📦 Variables backup file
│   │
│   └── prod/                                    # 🟢 Production environment
│       ├── main.tf                              # 📝 Module calls & resource orchestration
│       ├── variables.tf                         # 🔧 Input variable definitions (types & schemas)
│       ├── outputs.tf                           # 📤 Output value exports
│       ├── provider.tf                          # 🔌 Terraform & Azure provider configuration
│       ├── terraform.tfvars                     # 📋 Variable values for prod environment
│       ├── terraform.tfstate                    # 💾 Prod state file (track Azure resources)
│       ├── terraform.tfstate.backup             # 💾 State backup snapshot
│       └── .terraform.lock.hcl                  # 🔒 Provider lock file (pinned versions)
│
└── modules/                                     # 📁 Reusable Terraform modules
    │
    ├── 01_resource_group/                       # 📦 Module: Azure Resource Group
    │   ├── main.tf                              # 🏗️ Resource group resource definition
    │   ├── variables.tf                         # 🔤 Module input variables
    │   └── outputs.tf                           # 📊 Module output values
    │
    ├── 02_networking/                           # 🌐 Module: Virtual Network & Subnets
    │   ├── main.tf                              # 🏗️ VNet, Subnet, DDoS, Delegation resources
    │   ├── variables.tf                         # 🔤 Module input variables
    │   └── outputs.tf                           # 📊 Module output values
    │
    └── 03_compute/                              # 💻 Module: Azure Virtual Machines
        ├── main.tf                              # 🏗️ VM, NIC, OS Disk, Public IP resources
        ├── variables.tf                         # 🔤 Module input variables
        └── outputs.tf                           # 📊 Module output values
```

### 📄 File Roles Explained

| File | Environment/Module | Purpose |
|------|-------------------|---------|
| `main.tf` | All | Orchestrates module calls — defines which Azure resources to provision |
| `variables.tf` | All | Declares input variable schemas (types, defaults, descriptions) |
| `outputs.tf` | All | Exports computed values (resource IDs, names, locations) for consumption |
| `provider.tf` | All | Configures Terraform CLI version requirements and Azure provider settings |
| `terraform.tfvars` | dev/prod | Provides concrete values for all variables (environment-specific) |
| `terraform.tfstate` | dev/prod | **Critical**: Terraform's record of managed Azure resources |
| `.terraform.lock.hcl` | dev/prod | Cryptographically pinned provider versions for reproducible deployments |

---

## 🔧 Prerequisites

| Tool | Minimum Version | Purpose |
|------|----------------|---------|
| 🟦 **Terraform** | `>= 1.5.0` | Infrastructure as Code engine |
| 🟪 **Azure CLI (`az`)** | Latest | Authentication & management |
| 🔑 **Azure Account** | — | With Contributor role on target subscription |
| 🌐 **Network Access** | — | Outbound internet for Terraform API calls |

### 🔐 Azure Authentication

```bash
# Login to Azure CLI
az login

# Optionally set subscription (if you have multiple)
az account set --subscription "<YOUR_SUBSCRIPTION_ID>"
```

---

## 🚀 Quick Start

### 📌 Step 1: Initialize Terraform

```bash
# Navigate to your environment directory
cd environment/dev   # or environment/prod

# Download providers and initialize modules
terraform init
```

### 📌 Step 2: Format & Validate

```bash
# Format HCL files (consistent style)
terraform fmt -recursive

# Validate variable values against schemas
terraform validate
```

### 📌 Step 3: Review Plan

```bash
# Generate and review execution plan
terraform plan -out=tfplan

# See what Terraform will create/modify/destroy
terraform plan -out=tfplan --var-file=terraform.tfvars
```

### 📌 Step 4: Apply Changes

```bash
# Execute the plan and provision Azure resources
terraform apply -auto-approve tfplan
```

### 📌 Step 5: Verify Deployment

```bash
# View all exported outputs
terraform output

# View a specific output
terraform output resource_group_ids
```

---

## 📥 Inputs (Variables)

### Global Variables (All Environments)

#### 📦 Resource Group Variables

| Variable | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `name` | `string` | ✅ Yes | — | Name of the Azure Resource Group |
| `location` | `string` | ✅ Yes | — | Azure region (e.g., `centralus`) |
| `tags` | `map(string)` | ❌ No | `{}` | Metadata tags for the resource group |
| `managed_by` | `string` | ❌ No | `null` | Entity managing this resource group |
| `custom_properties` | `map(string)` | ❌ No | `{}` | Additional custom metadata |

#### 🌐 Networking Variables

| Variable | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `resource_group_name` | `string` | ✅ Yes | — | Parent resource group name |
| `location` | `string` | ✅ Yes | — | Azure region for network resources |
| `virtual_network_name` | `string` | ✅ Yes | — | Name of the Azure VNet |
| `address_space` | `list(string)` | ✅ Yes | — | CIDR blocks for the VNet (e.g., `["10.1.0.0/16"]`) |
| `subnets` | `list(object({...}))` | ✅ Yes | — | List of subnet configurations |
| `tags` | `map(string)` | ❌ No | `{}` | Metadata tags for network resources |
| `ddos_protection_enabled` | `bool` | ❌ No | `false` | Enable Azure DDoS Protection |
| `flow_timeout_in_minutes` | `number` | ❌ No | `10` | Flow log idle timeout |

#### 💻 Compute Variables

| Variable | Type | Required | Default | Description |
|----------|------|----------|---------|-------------|
| `resource_group_name` | `string` | ✅ Yes | — | Parent resource group name |
| `location` | `string` | ✅ Yes | — | Azure region for VM |
| `subnet_id` | `string` | ✅ Yes | — | Target subnet for VM network |
| `vm_instances` | `list(object({...}))` | ✅ Yes | — | List of VM configurations |
| `tags` | `map(string)` | ❌ No | `{}` | Metadata tags for compute resources |

#### 📋 VM Instance Details (Nested Object)

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| `name` | `string` | — | VM hostname |
| `size` | `string` | — | VM SKU (e.g., `Standard_E2s_v3`) |
| `admin_username` | `string` | — | OS admin username |
| `admin_password` | `string` | `null` | Admin password (if null, uses SSH key) |
| `admin_ssh_key_path` | `string` | `null` | Path to SSH public key file |
| `os_disk_caching` | `string` | `"ReadWrite"` | OS disk caching mode |
| `os_disk_storage_account_type` | `string` | `"Standard_LRS"` | Disk tier (Standard/Premium) |
| `image_publisher` | `string` | `"Canonical"` | Marketplace publisher |
| `image_offer` | `string` | `"0001-com-ubuntu-server-jammy"` | Marketplace offer |
| `image_sku` | `string` | `"22_04-lts"` | OS version SKU |
| `image_version` | `string` | `"latest"` | Image version |
| `enable_accelerated_networking` | `bool` | `false` | Enable SR-IOV networking |
| `enable_public_ip` | `bool` | `false` | Assign public IP to VM |
| `private_ip_allocation` | `string` | `"Dynamic"` | Private IP assignment method |

---

## 📤 Outputs

### All Environments Export

| Output | Type | Description |
|--------|------|-------------|
| `resource_group_ids` | `map(string)` | Map of resource group IDs by key |
| `virtual_network_ids` | `map(string)` | Map of VNet IDs by key |
| `subnet_ids` | `map(map(string))` | Nested map of subnet IDs by VNet and subnet name |
| `compute_vm_ids` | `map(list(string))` | Map of VM IDs by compute group key |

### 🔍 Dev Environment Outputs Example

```hcl
resource_group_ids   = { "dev_rg" = "/subscriptions/xxx/resourceGroups/rg-landing-zone-dev" }
virtual_network_ids  = { "dev_vnet" = "/subscriptions/xxx/resourceGroups/.../providers/Microsoft.Network/virtualNetworks/vnet-landing-zone-dev" }
subnet_ids           = { "dev_vnet" = { "snet-app" = "...", "snet-db" = "..." } }
compute_vm_ids       = { "dev_compute" = ["/subscriptions/xxx/.../vm-dev-01"] }
```

### 🔍 Prod Environment Outputs Example

```hcl
resource_group_ids   = { "prod_rg" = "/subscriptions/xxx/resourceGroups/rg-landing-zone-prod" }
virtual_network_ids  = { "prod_vnet" = "/subscriptions/xxx/.../vnet-landing-zone-prod" }
subnet_ids           = { "prod_vnet" = { "snet-app" = "...", "snet-db" = "..." } }
compute_vm_ids       = { "prod_compute" = ["/subscriptions/xxx/.../vm-prod-01"] }
```

---

## 🛠️ Operations Guide

### 🔄 Full Lifecycle Commands

```bash
# ═══════════════════════════════════════════════════
# 🚀 DEPLOYMENT LIFECYCLE
# ═══════════════════════════════════════════════════

# ── 1️⃣ Initialize ──
cd environment/dev
terraform init

# ── 2️⃣ Format Check ──
terraform fmt -recursive

# ── 3️⃣ Validate ──
terraform validate

# ── 4️⃣ Plan ──
terraform plan -out=tfplan -var-file=terraform.tfvars

# ── 5️⃣ Apply ──
terraform apply -auto-approve tfplan

# ── 6️⃣ Output ──
terraform output -raw resource_group_ids

# ── 7️⃣ Destroy (Delete ALL resources) ──
terraform destroy -auto-approve -var-file=terraform.tfvars

# ═══════════════════════════════════════════════════
# 🔍 MANAGEMENT COMMANDS
# ═══════════════════════════════════════════════════

# View resource tree
terraform graph | dot -Tpng > graph.png

# Show state resources
terraform state list

# Import existing resource
terraform import azurerm_resource_group.landing_zone "/subscriptions/<sub-id>/resourceGroups/<rg-name>"

# Refresh state from cloud
terraform refresh

# ── Environment Switching ──
cd environment/dev && terraform plan    # Dev preview
cd environment/prod && terraform plan   # Prod preview
```

### ⚡ Quick Scripts

```bash
# 🟡 Deploy Dev Environment (one-liner)
cd environment/dev && terraform init -reconfigure -var-file=terraform.tfvars && terraform apply -auto-approve

# 🟢 Deploy Prod Environment (one-liner)
cd environment/prod && terraform init -reconfigure -var-file=terraform.tfvars && terraform apply -auto-approve

# 🗑️ Destroy Dev Environment
cd environment/dev && terraform destroy -auto-approve -var-file=terraform.tfvars

# 🗑️ Destroy Prod Environment
cd environment/prod && terraform destroy -auto-approve -var-file=terraform.tfvars
```

---

## 📦 Modules

### 01 — `resource_group` 📦

> **Purpose**: Creates an Azure Resource Group as a logical container for all other resources.

| Inputs | Type | Description |
|--------|------|-------------|
| `name` | `string` | Resource group name |
| `location` | `string` | Azure region |
| `tags` | `map(string)` | Resource tags |

**Outputs**: `id`, `name`, `location`

---

### 02 — `networking` 🌐

> **Purpose**: Provisions an Azure Virtual Network with configurable subnets, service endpoints, and optional DDoS protection.

| Inputs | Type | Description |
|--------|------|-------------|
| `resource_group_name` | `string` | Parent RG name |
| `location` | `string` | Azure region |
| `virtual_network_name` | `string` | VNet name |
| `address_space` | `list(string)` | CIDR blocks |
| `subnets` | `list(object)` | Subnet configs |
| `tags` | `map(string)` | Resource tags |
| `ddos_protection_enabled` | `bool` | Enable DDoS protection |

**Outputs**: `virtual_network_id`, `subnet_ids`

---

### 03 — `compute` 💻

> **Purpose**: Deploys Azure Virtual Machines with configurable OS images, networking, and disk settings.

| Inputs | Type | Description |
|--------|------|-------------|
| `resource_group_name` | `string` | Parent RG name |
| `location` | `string` | Azure region |
| `subnet_id` | `string` | Target subnet |
| `vm_instances` | `list(object)` | VM configurations |
| `tags` | `map(string)` | Resource tags |

**Outputs**: `vm_ids`, `nic_ids`, `public_ip_addresses`

---

## 🔒 Security & Best Practices

| Practice | Status | Notes |
|----------|--------|-------|
| 🔐 **State File Protection** | ✅ | Each environment has isolated `terraform.tfstate` |
| 🏷️ **Resource Tagging** | ✅ | All resources tagged with `environment` and `managed_by` |
| 🚫 **No Hardcoded Secrets** | ⚠️ | Passwords in `terraform.tfvars` — use Azure Key Vault in production |
| 🛡️ **DDoS Protection** | ⚙️ | Configurable per environment (default: disabled) |
| 🔍 **Public IP Control** | ✅ | Dev: enabled / Prod: disabled per security requirements |
| 💾 **Disk Tier** | ✅ | Prod uses `Premium_LRS`, Dev uses `Standard_LRS` |
| 📝 **State Backups** | ✅ | `.backup` files preserved for rollback |

---

## 📝 Notes

### 🔄 Dev vs Prod Differences

| Configuration | Dev | Prod | Reason |
|--------------|-----|------|--------|
| `os_disk_storage_account_type` | `Standard_LRS` | `Premium_LRS` | Production performance & durability |
| `enable_public_ip` | `true` | `false` | Production security — no direct internet access |
| `prevent_deletion_if_contains_resources` | `false` (default) | `false` (explicit) | Allows prod cleanup without manual intervention |
| `image_offer` | `UbuntuServer` | `0001-com-ubuntu-server-jammy` | Dev uses default offer; Prod uses specific Ubuntu 22.04 image |

### 📌 Maintenance

- **State Rotation**: Regularly backup `terraform.tfstate` files before major changes
- **Provider Updates**: Run `terraform init -upgrade` to update provider versions
- **Drift Detection**: Use `terraform plan` regularly to detect manual changes in Azure portal

### 🆘 Troubleshooting

| Issue | Solution |
|-------|----------|
| Provider download fails | Check network/proxy settings; use `terraform init -reconfigure` |
| State lock errors | Run `terraform force-unlock <LOCK_ID>` |
| Azure auth errors | Run `az login` and verify subscription |
| Module path errors | Verify `source` paths in `main.tf` point to correct module directories |

---

<div align="center">

**🏗️ Built with ❤️ using Terraform & Azure** • 📦 Multi-Environment Infrastructure as Code

</div>