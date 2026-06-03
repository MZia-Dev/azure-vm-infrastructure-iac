# 🧮 Module 03: Compute (Virtual Machines)

> **Purpose:** 🖥️ Provisions Linux Virtual Machines (VMs) with full networking connectivity including NICs and optional Public IPs in Azure.

---

## 📋 Overview

This module creates and manages **Azure Linux Virtual Machines** at scale. It handles all the infrastructure needed for compute:

- ✅ **Virtual Machines** (`azurerm_linux_virtual_machine`) - Ubuntu/Custom Linux OS
- ✅ **Network Interfaces** (`azurerm_network_interface`) - Per-VM NICs
- ✅ **Public IPs** (`azurerm_public_ip`) - Optional static public IPs
- ✅ **SSH Key / Password Authentication** - Both methods supported
- ✅ **Custom OS Images** - Any Azure Marketplace image or custom image
- ✅ **Multi-Instance Deployment** - Scale to any number of VMs

---

## 🏗️ Resources Created

| # | Resource Type | Resource Name | Count | Purpose |
|---|--------------|---------------|-------|---------|
| 1 | `azurerm_linux_virtual_machine` | `vm[{name}]` | Per VM | Compute instance with OS disk and image |
| 2 | `azurerm_network_interface` | `nic-{name}` | Per VM | Network interface connecting VM to VNet/subnet |
| 3 | `azurerm_public_ip` | `pip-{name}` | Conditional | Static public IP (only if `enable_public_ip = true`) |

---

## 🔧 Core Engineering Purpose

This module enables **infrastructure-as-code compute provisioning**. Instead of manually clicking through the Azure Portal to create VMs, you define your compute topology declaratively:

```hcl
# Example: Deploy 2 VMs
vm_instances = [
  {
    name            = "webserver01"
    size            = "Standard_B2s"
    enable_public_ip = true
    # ... other config
  },
  {
    name            = "webserver02"
    size            = "Standard_B2s"
    enable_public_ip = true
    # ... other config
  }
]
```

**Key Features:**
- 🔄 **`for_each` Pattern:** Each VM/NIC/IP is managed independently
- 🔐 **Dual Auth:** Supports both password and SSH key authentication
- 🖼️ **Custom Images:** Any Azure Marketplace publisher/offer/sku
- 💾 **Disk Options:** Configurable caching and storage tiers (Premium/Standard)
- ⚡ **Accelerated Networking:** SR-IOV support for low-latency workloads

---

## 📥 Localized Inputs (Variables)

### Required Variables

| Variable | Type | Description | Example Value |
|----------|------|-------------|---------------|
| `resource_group_name` | `string` | RG where resources are deployed | `"rg-landing-zone-dev"` |
| `location` | `string` | Azure region | `"eastus2"` |
| `subnet_id` | `string` | Subnet ARM ID for NIC placement | `/subs/.../subnets/snet-backend` |
| `vm_instances` | `list(object(...))` | List of VM definitions | See below |

### `vm_instances` Object Schema

Each item in `vm_instances` has these fields:

| Field | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `name` | `string` | ✅ Yes | - | VM display name |
| `size` | `string` | ✅ Yes | - | VM SKU (e.g., `Standard_B2s`) |
| `admin_username` | `string` | ✅ Yes | - | OS admin user (e.g., `azureuser`) |
| `admin_password` | `string` | ❌ No | `null` | Password auth (if null, uses SSH) |
| `enable_public_ip` | `bool` | ❌ No | `false` | Assign public IP? |
| `enable_accelerated_networking` | `bool` | ❌ No | `false` | SR-IOV networking? |
| `private_ip_allocation` | `string` | ❌ No | `"Dynamic"` | `Dynamic` or `Static` |
| `os_disk_caching` | `string` | ❌ No | `"ReadWrite"` | `None`, `ReadOnly`, `ReadWrite` |
| `os_disk_storage_account_type` | `string` | ❌ No | `"Premium_LRS"` | Storage tier |
| `image_publisher` | `string` | ❌ No | `"Canonical"` | OS publisher |
| `image_offer` | `string` | ❌ No | `"0001-com-ubuntu-server-jammy"` | Image offer |
| `image_sku` | `string` | ❌ No | `"22_04-lts"` | Image SKU |
| `image_version` | `string` | ❌ No | `"latest"` | Image version |

---

## 📤 Exported Outputs

| Output | Type | Description | Use Case |
|--------|------|-------------|----------|
| `vm_ids` | `map(string)` | VM ARM resource IDs | Link to other resources |
| `nic_ids` | `map(string)` | NIC ARM resource IDs | Network management |
| `public_ip_addresses` | `map(string)` | Public IP addresses | SSH, DNS, external access |
| `private_ip_addresses` | `map(string)` | Private IP addresses | Internal service discovery |

---

## 🚀 Usage Example

```hcl
module "compute" {
  source = "../../modules/03_compute"

  resource_group_name = module.resource_group.name
  location            = var.location
  subnet_id           = module.networking.subnet_ids["snet-backend"]

  vm_instances = [
    {
      name                       = "webserver01"
      size                       = "Standard_B2s"
      admin_username             = "azureuser"
      admin_password             = "Str0ngP@ssw0rd!"
      enable_public_ip           = true
      enable_accelerated_networking = false
      private_ip_allocation      = "Dynamic"
      os_disk_caching            = "ReadWrite"
      os_disk_storage_account_type = "Premium_LRS"
      image_publisher            = "Canonical"
      image_offer                = "0001-com-ubuntu-server-jammy"
      image_sku                  = "22_04-lts"
      image_version              = "latest"
    },
    {
      name                       = "webserver02"
      size                       = "Standard_B2s"
      admin_username             = "azureuser"
      admin_password             = "Str0ngP@ssw0rd!"
      enable_public_ip           = true
      enable_accelerated_networking = false
      private_ip_allocation      = "Dynamic"
      os_disk_caching            = "ReadWrite"
      os_disk_storage_account_type = "Premium_LRS"
      image_publisher            = "Canonical"
      image_offer                = "0001-com-ubuntu-server-jammy"
      image_sku                  = "22_04-lts"
      image_version              = "latest"
    }
  ]

  tags = {
    Environment = "dev"
    Module      = "compute"
    Team        = "platform"
  }
}
```

---

## 📊 VM SKU Recommendations

| Tier | SKU | vCPUs | RAM | Storage | Best For |
|------|-----|-------|-----|---------|----------|
| Dev/Test | `Standard_B2s` | 2 | 4 GB | Premium | Dev workloads |
| Prod Small | `Standard_B2ms` | 2 | 8 GB | Premium | Small apps |
| Prod Medium | `Standard_D2s_v3` | 2 | 8 GB | Premium | Web servers |
| Prod Large | `Standard_D4s_v3` | 4 | 16 GB | Premium | Databases |
| Compute Opt | `Standard_F4s_v2` | 4 | 8 GB | Premium | Batch processing |

---

## 🔐 Authentication Modes

| Mode | `admin_password` | `disable_password_auth` | Use Case |
|------|------------------|------------------------|----------|
| Password | `"MyP@ssw0rd!"` | `false` | Quick testing |
| SSH Key | `null` | `true` | ✅ Production (recommended) |

---

## 🌍 Supported Azure Regions

This module works in **all Azure regions** including:
- 🇺🇸 East US 2, West US 2, Central US
- 🇬🇧 UK South, West Europe
- 🇯🇵 Japan East, Southeast Asia
- 🇦🇺 Australia East, Germany Central
- 🇮🇳 India Central, Korea South
- And 50+ more...

---

## ⚠️ Important Notes

1. **Subnet Must Exist:** The `subnet_id` must reference a subnet in the same VNet as your VMs
2. **Password Security:** Never commit `admin_password` in plain text. Use Azure Key Vault or Terraform Cloud variables
3. **Public IP Cost:** Each public IP incurs a small hourly charge (~$3.65/mo per static IP)
4. **SKU Availability:** Some VM SKUs are region-specific. Check [Azure SKU availability](https://azure.microsoft.com/pricing/details/virtual-machines/linux/)
5. **Image Licensing:** Some images (SQL Server, CentOS) have additional licensing costs

---

## 📁 Module Files

| File | Purpose |
|------|---------|
| `main.tf` | VM, NIC, and Public IP resource definitions with detailed comments |
| `variables.tf` | Input variable definitions (vm_instances schema, config) |
| `outputs.tf` | Output definitions (vm_ids, nic_ids, IPs) |
| `README.md` | This documentation file |