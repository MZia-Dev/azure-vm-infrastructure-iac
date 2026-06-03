# Azure Landing Zone — Terraform Multi-Environment Infrastructure

> **Production-Ready**, Multi-Environment Azure Infrastructure managed entirely through Terraform.
> Deploy isolated environments with standardized Resource Groups, Virtual Networks, and Compute instances across Azure.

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

This project provides a complete **Azure Landing Zone** infrastructure blueprint across multiple environments using Terraform's modular architecture. Each environment is fully isolated with its own:

- ✅ **Resource Group** — Logical container for all Azure resources
- ✅ **Virtual Network (VNet)** — Isolated network with dedicated address spaces
- ✅ **Subnets** — Application and database subnets with service endpoints
- ✅ **Compute Instances** — Azure Virtual Machines with configurable OS images

### ✨ Key Features

| Feature | Description |
|---------|-------------|
| 🔄 **Multi-Environment** | Separate configurations with identical module structure |
| 🧩 **Modular Design** | Reusable Terraform modules for RG, Networking, and Compute |
| 🏷️ **Tagging Strategy** | Consistent metadata tagging across all resources |
| 🔐 **Service Endpoints** | Secure connectivity to Azure Storage and SQL services |
| 📊 **State Isolation** | Independent terraform state per environment |
| 🌐 **Azure Provider** | HashiCorp Azurerm provider with version pinning |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     Azure Subscription                          │
│  ┌─────────────────────────┐    ┌─────────────────────────┐    │
│  │    Dev Environment      │    │    Prod Environment     │    │
│  │   (environment/dev)     │    │  (environment/prod)     │    │
│  │                         │    │                         │    │
│  │  📦 Resource Group      │    │  📦 Resource Group      │    │
│  │     │                   │    │     │                   │    │
│  │  ┌─▼────────────────┐   │    │  ┌─▼────────────────┐   │    │
│  │  │  🌐 VNet:        │   │    │  │  🌐 VNet:        │   │    │
│  │  │  Configurable     │   │    │  │  Configurable     │   │    │
│  │  │  ┌───────────┐   │    │    │  │  ┌───────────┐   │    │    │
│  │  │  │ Subnet:   │   │    │    │  │  │ Subnet:   │   │    │    │
│  │  │  │ .app      │   │    │    │  │  │ .app      │   │    │    │
│  │  │  ├───────────┤   │    │    │  │  ├───────────┤   │    │    │
│  │  │  │ Subnet:   │   │    │    │  │  │ Subnet:   │   │    │    │
│  │  │  │  .db      │   │    │    │  │  │  .db      │   │    │    │
│  │  │  └───────────┘   │    │    │  │  └───────────┘   │    │    │
│  │  └──────────────────┘   │    │  └──────────────────┘   │    │
│  │                         │    │                         │    │
│  │  💻 VM Instances        │    │  💻 VM Instances        │    │
│  │  (Configurable)         │    │  (Configurable)         │    │
│  └─────────────────────────┘    └─────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
                            │
                            ▼
                  ┌─────────────────┐
                  │  Custom        │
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
| **VNet CIDR** | Configurable | Configurable |
| **App Subnet** | Configurable | Configurable |
| **DB Subnet** | Configurable | Configurable |
| **VM Count** | Configurable | Configurable |
| **VM Size** | Configurable | Configurable |
| **Public IP** | Configurable | Configurable |
| **Disk Tier** | Configurable | Configurable |
| **Provider Features** | Minimal | Extended |

---

## 📂 Project Structure

```
├── README.md                                    # 🌟 Project documentation
├── .gitignore                                   # 🚫 Ignored files (state, .terraform)
│
├── environment/                                 # 📁 Environment configurations
│   ├── dev/                                     # 🟡 Development environment
│   │   ├── main.tf                              # 📝 Module calls & orchestration
│   │   ├── variables.tf                         # 🔧 Input variable schemas
│   │   ├── outputs.tf                           # 📤 Output value exports
│   │   ├── provider.tf                          # 🔌 Provider configuration
│   │   └── terraform.tfvars                     # 📋 Variable values (dev)
│   │
│   └── prod/                                    # 🟢 Production environment
│       ├── main.tf                              # 📝 Module calls & orchestration
│       ├── variables.tf                         # 🔧 Input variable schemas
│       ├── outputs.tf                           # 📤 Output value exports
│       ├── provider.tf                          # 🔌 Provider configuration
│       └── terraform.tfvars                     # 📋 Variable values (prod)
│
└── modules/                                     # 📁 Reusable Terraform modules
    │
    ├── 01_resource_group/                       # 📦 Azure Resource Group
    │   ├── main.tf                              # 🏗️ Resource group definition
    │   ├── variables.tf                         # 🔤 Input variables
    │   ├── outputs.tf                           # 📊 Output values
    │   └── README.md                            # 📖 Module documentation
    │
    ├── 02_networking/                           # 🌐 Virtual Network & Subnets
    │   ├── main.tf                              # 🏗️ VNet, Subnet, NSG resources
    │   ├── variables.tf                         # 🔤 Input variables
    │   ├── outputs.tf                           # 📊 Output values
    │   └── README.md                            # 📖 Module documentation
    │
    └── 03_compute/                              # 💻 Azure Virtual Machines
        ├── main.tf                              # 🏗️ VM, NIC, OS Disk resources
        ├── variables.tf                         # 🔤 Input variables
        ├── outputs.tf                           # 📊 Output values
        └── README.md                            # 📖 Module documentation
```

### 📄 File Roles Explained

| File | Purpose |
|------|---------|
| `main.tf` | Orchestrates module calls — defines which Azure resources to provision |
| `variables.tf` | Declares input variable schemas (types, defaults, descriptions) |
| `outputs.tf` | Exports computed values (resource IDs, names, locations) |
| `provider.tf` | Configures Terraform CLI version requirements and Azure provider settings |
| `terraform.tfvars` | Provides concrete values for all variables (environment-specific) |
| `terraform.tfstate` | **Critical**: Terraform's record of managed Azure resources |
| `.terraform.lock.hcl` | Cryptographically pinned provider versions for reproducible deployments |

---

## 🔧 Prerequisites

| Tool | Minimum Version | Purpose |
|------|-----------------|---------|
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
| `address_space` | `list(string)` | ✅ Yes | — | CIDR blocks for the VNet |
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

---

## 🛠️ Operations Guide

### 🔄 Full Lifecycle Commands

```bash
# ═══════════════════════════════════
# 🚀 DEPLOYMENT LIFECYCLE
# ═══════════════════════════════════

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

# ═══════════════════════════════════
# 🔍 MANAGEMENT COMMANDS
# ═══════════════════════════════════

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
| 🔍 **Public IP Control** | ✅ | Per-environment configurable |
| 💾 **Disk Tier** | ✅ | Configurable per environment |
| 📝 **State Backups** | ✅ | `.backup` files preserved for rollback |

---

## 📝 Notes

### 🔄 Customization Guide

This template is fully parameterized. To adapt it to your needs:

1. **Modify `.tfvars` files** — Change environment-specific values (CIDRs, VM sizes, counts)
2. **Add environments** — Copy `environment/dev/` to a new directory (e.g., `staging/`)
3. **Adjust modules** — Extend module inputs/outputs for additional resource types
4. **Update tagging** — Customize tags in `variables.tf` to match your organization's standards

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
| Quota exceeded | Reduce `vm_instances` count in `terraform.tfvars` |

---

<div align="center">

**🏗️ Built with ❤️ using Terraform & Azure** • 📦 Multi-Environment Infrastructure as Code

</div>