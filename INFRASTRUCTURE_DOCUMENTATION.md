# Azure Landing Zone - Infrastructure Documentation

> **Generated:** 6/3/2026
> **Infrastructure Type:** Azure (Terraform)
> **Cloud Provider:** Microsoft Azure

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Project Structure](#project-structure)
3. [Modules](#modules)
   - [01_resource_group](#01_resource_group)
   - [02_networking](#02_networking)
   - [03_compute](#03_compute)
4. [Environments](#environments)
   - [Dev Environment](#dev-environment)
   - [Prod Environment](#prod-environment)
5. [Resource Inventory](#resource-inventory)
6. [Network Topology](#network-topology)
7. [Variables Reference](#variables-reference)
8. [Outputs Reference](#outputs-reference)
9. [Security Considerations](#security-considerations)
10. [Deployment Guide](#deployment-guide)

---

## Architecture Overview

This Terraform project provisions an **Azure Landing Zone** infrastructure with a modular, multi-environment architecture. It follows Infrastructure as Code (IaC) best practices with:

- **Modular Design:** Three reusable modules for resource groups, networking, and compute
- **Multi-Environment Support:** Separate `dev` and `prod` environments with isolated configurations
- **Azure Resource Manager:** Uses `azurerm` provider for all Azure resources
- **Dynamic Provisioning:** Supports multiple subnets, VMs, and network configurations via `for_each`

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                        Azure Subscription                           │
│                                                                     │
│  ┌──────────────────────┐    ┌──────────────────────┐              │
│  │   Dev Environment    │    │   Prod Environment   │              │
│  │                      │    │                      │              │
│  │  rg-landing-zone-dev │    │  rg-landing-zone-prod│              │
│  │  ├─ vnet-landing-    │    │  ├─ vnet-landing-    │              │
│  │  │   zone-dev        │    │  │   zone-prod        │              │
│  │  │   ├─ snet-app     │    │  │   ├─ snet-app     │              │
│  │  │   └─ snet-db      │    │  │   └─ snet-db      │              │
│  │  │   ├─ frontend-01  │    │  │   ├─ frontend-01  │              │
│  │  │   └─ backend-01   │    │  │   ├─ frontend-02  │              │
│  │  │                    │    │  │   ├─ backend-01   │              │
│  │  │                    │    │  │   └─ backend-02   │              │
│  │  └────────────────────┘    │  └────────────────────┘              │
│  └──────────────────────┘    └──────────────────────┘              │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Project Structure

```
.
├── environment/
│   ├── dev/
│   │   ├── main.tf           # Module orchestration
│   │   ├── variables.tf      # Variable schemas
│   │   ├── outputs.tf        # Environment outputs
│   │   ├── provider.tf       # Azure provider config
│   │   └── terraform.tfvars # Configuration values
│   └── prod/
│       ├── main.tf           # Module orchestration
│       ├── variables.tf      # Variable schemas
│       ├── outputs.tf        # Environment outputs
│       ├── provider.tf       # Azure provider config
│       └── terraform.tfvars # Configuration values
├── modules/
│   ├── 01_resource_group/
│   │   ├── main.tf           # Resource group resource
│   │   ├── variables.tf      # Input variables
│   │   ├── outputs.tf        # Module outputs
│   │   └── README.md         # Module documentation
│   ├── 02_networking/
│   │   ├── main.tf           # VNet + Subnet resources
│   │   ├── variables.tf      # Input variables
│   │   ├── outputs.tf        # Module outputs
│   │   └── README.md         # Module documentation
│   └── 03_compute/
│       ├── main.tf           # VM + NIC + Public IP resources
│       ├── variables.tf      # Input variables
│       ├── outputs.tf        # Module outputs
│       └── README.md         # Module documentation
├── .gitignore
├── README.md
└── INFRASTRUCTURE_DOCUMENTATION.md
```

---

## Modules

### 01_resource_group

**Purpose:** Creates an Azure Resource Group to logically organize resources.

**Resources Created:**
| Resource Type | Resource Name | Description |
|---|---|---|
| `azurerm_resource_group` | `landing_zone` | Azure Resource Group |

**Inputs:**
| Variable | Type | Description | Default |
|---|---|---|---|
| `name` | `string` | Resource Group name | - |
| `location` | `string` | Azure region | - |
| `tags` | `map(string)` | Resource tags | - |

**Outputs:**
| Output | Type | Description |
|---|---|---|
| `id` | `string` | Resource Group Resource ID |

---

### 02_networking

**Purpose:** Creates Azure Virtual Networks (VNet) with configurable subnets, service endpoints, and optional DDoS protection.

**Resources Created:**
| Resource Type | Resource Name | Description |
|---|---|---|
| `azurerm_virtual_network` | `landing_zone` | Main VNet |
| `azurerm_subnet` | `subnet` (dynamic) | Subnets within VNet |

**Inputs:**
| Variable | Type | Description | Default |
|---|---|---|---|
| `resource_group_name` | `string` | Parent RG name | - |
| `location` | `string` | Azure region | - |
| `virtual_network_name` | `string` | VNet name | - |
| `address_space` | `list(string)` | VNet CIDR blocks | - |
| `subnets` | `list(object)` | Subnet configurations | - |
| `tags` | `map(string)` | Resource tags | - |
| `ddos_protection_enabled` | `bool` | Enable DDoS protection | `false` |

**Subnet Object Schema:**
```hcl
{
  name                = string
  prefix              = string
  service_endpoints   = optional(list(string), [])
  delegations         = optional(list(string), [])
}
```

**Outputs:**
| Output | Type | Description |
|---|---|---|
| `virtual_network_id` | `string` | VNet Resource ID |
| `subnet_ids` | `map(string)` | Map of subnet_name → subnet_id |

---

### 03_compute

**Purpose:** Creates Azure Linux Virtual Machines with associated Network Interfaces (NICs) and optional Public IP addresses.

**Resources Created:**
| Resource Type | Resource Name | Description |
|---|---|---|
| `azurerm_network_interface` | `nic-{vm_name}` | NIC per VM |
| `azurerm_public_ip` | `pip-{vm_name}` | Public IP (conditional) |
| `azurerm_linux_virtual_machine` | `{vm_name}` | Linux VM |

**Inputs:**
| Variable | Type | Description | Default |
|---|---|---|---|
| `resource_group_name` | `string` | Parent RG name | - |
| `location` | `string` | Azure region | - |
| `subnet_id` | `string` | Subnet for VMs | - |
| `vm_instances` | `list(object)` | VM configurations | - |
| `tags` | `map(string)` | Resource tags | - |

**VM Instance Object Schema:**
```hcl
{
  name                           = string
  size                           = string
  admin_username                 = string
  admin_password                 = optional(string, null)
  admin_ssh_key_path             = optional(string, null)
  os_disk_caching                = optional(string, "ReadWrite")
  os_disk_storage_account_type   = optional(string, "Standard_LRS")
  image_publisher                = optional(string, "Canonical")
  image_offer                    = optional(string, "UbuntuServer")
  image_sku                      = optional(string, "22_04-lts")
  image_version                  = optional(string, "latest")
  enable_accelerated_networking  = optional(bool, false)
  enable_public_ip               = optional(bool, false)
  private_ip_allocation          = optional(string, "Dynamic")
}
```

**Outputs:**
| Output | Type | Description |
|---|---|---|
| `nic_ids` | `map(string)` | Map of VM name → NIC ID |
| `vm_ids` | `map(string)` | Map of VM name → VM ID |
| `public_ip_addresses` | `map(string)` | Map of VM name → Public IP |

---

## Environments

### Dev Environment

**Purpose:** Development environment for testing and staging changes before production deployment.

#### Resource Group
| Property | Value |
|---|---|
| Name | `rg-landing-zone-dev` |
| Region | `centralus` (Central US) |
| Tags | `environment=dev`, `managed_by=terraform` |

#### Virtual Network
| Property | Value |
|---|---|
| Name | `vnet-landing-zone-dev` |
| Address Space | `10.1.0.0/16` (65,536 IPs) |
| Tags | `environment=dev`, `workload=landing-zone` |

#### Subnets
| Subnet Name | CIDR | Service Endpoints | Delegations |
|---|---|---|---|
| `snet-app` | `10.1.1.0/24` (256 IPs) | Microsoft.Storage, Microsoft.Sql | - |
| `snet-db` | `10.1.2.0/24` (256 IPs) | Microsoft.Sql | - |

#### Compute Instances
| Compute Group | VM Name | Size | Public IP |
|---|---|---|---|
| `dev_compute` | `frontend-01` | Standard_E2s_v3 (2 vCPU, 8 GB) | ✅ Yes |
| `dev_compute` | `backend-01` | Standard_E2s_v3 (2 vCPU, 8 GB) | ❌ No |

**VM Details:**
| Property | Value |
|---|---|
| OS | Ubuntu Server 22.04 LTS |
| Disk Type | Standard_LRS (HDD) |
| Admin User | `azureuser` |
| Accelerated Networking | Disabled |

---

### Prod Environment

**Purpose:** Production environment for live workloads with high availability requirements.

#### Resource Group
| Property | Value |
|---|---|
| Name | `rg-landing-zone-prod` |
| Region | `centralus` (Central US) |
| Tags | `environment=prod`, `managed_by=terraform` |

#### Virtual Network
| Property | Value |
|---|---|
| Name | `vnet-landing-zone-prod` |
| Address Space | `10.2.0.0/16` (65,536 IPs) |
| Tags | `environment=prod`, `workload=landing-zone` |

#### Subnets
| Subnet Name | CIDR | Service Endpoints | Delegations |
|---|---|---|---|
| `snet-app` | `10.2.1.0/24` (256 IPs) | Microsoft.Storage, Microsoft.Sql | - |
| `snet-db` | `10.2.2.0/24` (256 IPs) | Microsoft.Sql | - |

#### Compute Instances
| Compute Group | VM Name | Size | Public IP |
|---|---|---|---|
| `prod_compute` | `frontend-01` | Standard_E2s_v3 (2 vCPU, 8 GB) | ❌ No |
| `prod_compute` | `frontend-02` | Standard_E2s_v3 (2 vCPU, 8 GB) | ❌ No |
| `prod_compute` | `backend-01` | Standard_E2s_v3 (2 vCPU, 8 GB) | ❌ No |
| `prod_compute` | `backend-02` | Standard_E2s_v3 (2 vCPU, 8 GB) | ❌ No |

**VM Details:**
| Property | Value |
|---|---|
| OS | Ubuntu Server 22.04 LTS |
| Disk Type | Premium_LRS (SSD) |
| Admin User | `azureuser` |
| Accelerated Networking | Disabled |

---

## Resource Inventory

### Dev Environment Summary

| Resource Type | Count | Names |
|---|---|---|
| Resource Groups | 1 | `rg-landing-zone-dev` |
| Virtual Networks | 1 | `vnet-landing-zone-dev` |
| Subnets | 2 | `snet-app`, `snet-db` |
| Network Interfaces | 2 | `nic-frontend-01`, `nic-backend-01` |
| Public IP Addresses | 1 | `pip-frontend-01` |
| Virtual Machines | 2 | `frontend-01`, `backend-01` |

**Total Monthly Cost Estimate (Dev):**
| Resource | Estimated Cost (USD/month) |
|---|---|
| VM (Standard_E2s_v3 x2) | ~$73.00 |
| Standard Disk (OS + Data) | ~$10.00 |
| Public IP (Static) | ~$3.60 |
| VNet + Subnets | Free |
| **Total** | **~$86.60** |

### Prod Environment Summary

| Resource Type | Count | Names |
|---|---|---|
| Resource Groups | 1 | `rg-landing-zone-prod` |
| Virtual Networks | 1 | `vnet-landing-zone-prod` |
| Subnets | 2 | `snet-app`, `snet-db` |
| Network Interfaces | 4 | `nic-frontend-01`, `nic-frontend-02`, `nic-backend-01`, `nic-backend-02` |
| Public IP Addresses | 0 | - |
| Virtual Machines | 4 | `frontend-01`, `frontend-02`, `backend-01`, `backend-02` |

**Total Monthly Cost Estimate (Prod):**
| Resource | Estimated Cost (USD/month) |
|---|---|
| VM (Standard_E2s_v3 x4) | ~$146.00 |
| Premium Disk (OS + Data) | ~$40.00 |
| VNet + Subnets | Free |
| **Total** | **~$186.00** |

---

## Network Topology

### Dev Network

```
vnet-landing-zone-dev (10.1.0.0/16)
├── rg-landing-zone-dev
│
├── snet-app (10.1.1.0/24)
│   ├── frontend-01 (Public IP: Enabled)
│   │   └── nic-frontend-01
│   └── backend-01 (Public IP: Disabled)
│       └── nic-backend-01
│
└── snet-db (10.1.2.0/24)
    └── [Reserved for future use]
```

### Prod Network

```
vnet-landing-zone-prod (10.2.0.0/16)
├── rg-landing-zone-prod
│
├── snet-app (10.2.1.0/24)
│   ├── frontend-01 (Public IP: Disabled)
│   │   └── nic-frontend-01
│   ├── frontend-02 (Public IP: Disabled)
│   │   └── nic-frontend-02
│   ├── backend-01 (Public IP: Disabled)
│   │   └── nic-backend-01
│   └── backend-02 (Public IP: Disabled)
│       └── nic-backend-02
│
└── snet-db (10.2.2.0/24)
    └── [Reserved for future use]
```

---

## Variables Reference

### Environment-Level Variables

All environments use the same variable schema:

```hcl
# Resource Groups
variable "resource_groups" {
  type = map(object({
    name     = string
    location = string
    tags     = map(string)
  }))
}

# Virtual Networks
variable "virtual_networks" {
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    address_space       = list(string)
    subnets = list(object({
      name                = string
      prefix              = string
      service_endpoints   = optional(list(string), [])
      delegations         = optional(list(string), [])
    }))
    tags = map(string)
  }))
}

# Compute Instances
variable "compute_instances" {
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    network_module      = string
    subnet_name         = string
    vm_instances = list(object({
      name                           = string
      size                           = string
      admin_username                 = string
      admin_password                 = optional(string, null)
      admin_ssh_key_path             = optional(string, null)
      os_disk_caching                = optional(string, "ReadWrite")
      os_disk_storage_account_type   = optional(string, "Standard_LRS")
      image_publisher                = optional(string, "Canonical")
      image_offer                    = optional(string, "UbuntuServer")
      image_sku                      = optional(string, "22_04-lts")
      image_version                  = optional(string, "latest")
      enable_accelerated_networking  = optional(bool, false)
      enable_public_ip               = optional(bool, false)
      private_ip_allocation          = optional(string, "Dynamic")
    }))
    tags = map(string)
  }))
}
```

---

## Outputs Reference

### Dev Environment Outputs

| Output Name | Type | Description |
|---|---|---|
| `resource_group_ids` | `map(string)` | Map of RG name → RG ID |
| `virtual_network_ids` | `map(string)` | Map of VNet name → VNet ID |
| `subnet_ids` | `map(map(string))` | Nested map: VNet → subnet_name → subnet_id |
| `compute_vm_ids` | `map(map(string))` | Nested map: compute_group → VM name → VM ID |

### Prod Environment Outputs

| Output Name | Type | Description |
|---|---|---|
| `resource_group_ids` | `map(string)` | Map of RG name → RG ID |
| `virtual_network_ids` | `map(string)` | Map of VNet name → VNet ID |
| `subnet_ids` | `map(map(string))` | Nested map: VNet → subnet_name → subnet_id |
| `compute_vm_ids` | `map(map(string))` | Nested map: compute_group → VM name → VM ID |

---

## Security Considerations

### Current Security Posture

| Security Control | Dev | Prod | Notes |
|---|---|---|---|
| Password Authentication | ✅ | ✅ | Consider SSH keys for prod |
| Public IP (Frontend) | ✅ | ❌ | Prod VMs are private only |
| Public IP (Backend) | ❌ | ❌ | Backend VMs are private |
| SSH Key Auth | ❌ | ❌ | Not configured |
| DDoS Protection | ❌ | ❌ | Not enabled |
| Network Security Groups | ❌ | ❌ | Not configured |
| Key Vault Integration | ❌ | ❌ | Not configured |

### Recommendations

1. **SSH Key Authentication:** Replace password authentication with SSH key pairs for both environments
2. **Network Security Groups (NSGs):** Add NSRs to restrict inbound/outbound traffic
3. **DDoS Protection:** Enable DDoS protection plan on production VNet
4. **Key Vault Integration:** Store sensitive values (admin passwords) in Azure Key Vault
5. **Private Endpoints:** Use private endpoints for Azure resource access
6. **Azure Monitor:** Enable diagnostic logs and metrics collection
7. **Policy Compliance:** Apply Azure Policy rules for resource governance

---

## Deployment Guide

### Prerequisites

1. **Azure Account** with appropriate permissions
2. **Terraform CLI** (v1.0+) installed
3. **Infracost** (optional) for cost estimation
4. **Azure CLI** or Azure PowerShell for authentication

### Authentication

```bash
# Using Azure CLI
az login

# Set your API key for Infracost
export INFRACOST_API_KEY="your-api-key-here"
```

### Deployment Steps

#### 1. Initialize Terraform

```bash
cd environment/dev

# Initialize the working directory
terraform init

# Initialize with Infracost
infracost init
```

#### 2. Preview Costs (Optional)

```bash
infracost breakdown --path . --format table
```

#### 3. Plan Changes

```bash
terraform plan -out=tfplan
```

#### 4. Apply Changes

```bash
terraform apply tfplan
```

#### 5. Verify Deployment

```bash
# Check outputs
terraform output

# Check state
terraform state list
```

### Environment-Specific Commands

```bash
# Dev Environment
cd environment/dev
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars

# Prod Environment
cd environment/prod
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

### Destroy Infrastructure

```bash
# Dev Environment
cd environment/dev
terraform destroy -var-file=terraform.tfvars

# Prod Environment
cd environment/prod
terraform destroy -var-file=terraform.tfvars
```

---

## Glossary

| Term | Description |
|---|---|
| **RG** | Resource Group - Azure logical container for resources |
| **VNet** | Virtual Network - Azure's networking service |
| **VNet Peering** | Connection between two virtual networks |
| **Subnet** | Subdivision of a virtual network |
| **CIDR** | Classless Inter-Domain Routing - IP address range |
| **VM** | Virtual Machine - Azure compute instance |
| **NIC** | Network Interface Card - Network connection for VM |
| **IP** | Internet Protocol - Network addressing |
| **LRS** | Locally Redundant Storage - Azure storage replication |
| **Premium_LRS** | High-performance SSD storage replication |
| **Standard_LRS** | Cost-effective HDD storage replication |
| **eTLD** | Effective Top-Level Domain |
| **NSG** | Network Security Group - Azure firewall |
| **IaC** | Infrastructure as Code |

---

## Support & Maintenance

### Regular Tasks

| Task | Frequency | Description |
|---|---|---|
| **Cost Monitoring** | Monthly | Review Azure cost reports |
| **State File Management** | Weekly | Check for state drift |
| **Module Updates** | Quarterly | Update module versions |
| **Security Review** | Monthly | Review NSG and access controls |
| **Backup & Restore** | As needed | Backup Terraform state |

### Contact

For issues or questions, please contact the Infrastructure team or check the project's issue tracker.

---

*Document generated on 6/3/2026*
*This document is auto-generated from the Terraform configuration files.*