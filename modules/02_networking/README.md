# 🌐 Module 02: Networking (Virtual Networks & Subnets)

> **Purpose:** 🏗️ Creates complete Azure networking infrastructure including VNets, Subnets (6 types), NSGs (3), and Public IPs for secure, segmented network topology in Azure.

---

## 📋 Overview

This module provisions **enterprise-grade Azure networking** infrastructure at scale. It handles:

- ✅ **Virtual Network** (`azurerm_virtual_network`) - Core network with /16 CIDR
- ✅ **6 Subnet Types** - Gateway, Frontend, Backend, Redis, AzureServices, Database
- ✅ **3 Network Security Groups** - Frontend, Backend, Redis with NRP and ICMP rules
- ✅ **Public IP Resources** - Optional static public IPs for external access
- ✅ **DNS Servers Block** - Custom DNS configuration support
- ✅ **Automatic CIDR Allocation** - Locals block manages IP ranges

---

## 🏗️ Resources Created

| # | Resource Type | Resource Name | Count | Purpose |
|---|---|--|-------|---------|
| 1 | `azurerm_virtual_network` | `vnet["main"]` | 1 | Core Azure VNet with address space and DNS config |
| 2 | `azurerm_subnet` | `subnet[{name}]` | 6 | Segmented subnets (Gateway, Frontend, Backend, Redis, AzureServices, Database) |
| 3 | `azurerm_network_security_group` | `nsg-{name}` | 3 | NSGs for Frontend, Backend, Redis subnets |
| 4 | `azurerm_network_security_rule` | `nsg-{nsg}-{name}` | Per rule | Inbound/outbound NSG rules (RDP, SSH, HTTP, HTTPS, MySQL, Redis, ICMP) |
| 5 | `azurerm_public_ip` | `pip-{name}` | Per subnet | Static public IPs (only when `enable_public_ip = true`) |

---

## 🔧 Core Engineering Purpose

This module enables **infrastructure-as-code network provisioning**. Instead of manually creating VNets and subnets in the Azure Portal, you define your network topology declaratively:

```hcl
# Example: Deploy segmented network with custom CIDRs
module "networking" {
  source = "../../modules/02_networking"

  vnet_cidg            = ["10.0.0.0/16"]
  subnet_configs = [
    { name: "snet-gateway", address: ["10.0.1.0/24"], delegations: [...] },
    { name: "snet-frontend", address: ["10.0.2.0/24"], nsg_name: "nsg-frontend" },
    { name: "snet-backend", address: ["10.0.3.0/24"], nsg_name: "nsg-backend" },
    # ... more subnets
  ]

  nsg_rules = {
    frontend = [
      { name: "AllowRDP", priority: 100, direction: "Inbound", access: "Allow", protocol: "Tcp", source_ports: "*", destination_ports: "3389" },
      { name: "AllowSSH", priority: 110, direction: "Inbound", access: "Allow", protocol: "Tcp", source_ports: "*", destination_ports: "22" },
      { name: "AllowHTTP", priority: 120, direction: "Inbound", access: "Allow", protocol: "Tcp", source_ports: "*", destination_ports: "80" },
      { name: "AllowHTTPS", priority: 130, direction: "Inbound", access: "Allow", protocol: "Tcp", source_ports: "*", destination_ports: "443" },
      { name: "DenyICMP", priority: 140, direction: "Inbound", access: "Deny", protocol: "Icmp", source_ports: "*", destination_ports: "*" },
    ]
  }
}
```

**Key Features:**
- 🔒 **Network Segmentation** - 6 isolated subnets for layered security
- 🛡️ **NSG with NRP** - Network Security Groups with NetworkRules (NRP) enabled
- 📐 **Automatic CIDR Management** - Locals block handles IP allocation
- 🌐 **Public IP Support** - Optional per-subnet public IPs
- 🔄 **Scalable Design** - Easy to add more subnets or rules

---

## 📥 Localized Inputs (Variables)

### Required Variables

| Variable | Type | Description | Example Value |
|----------|------|-------------|------------|
| `resource_group_name` | `string` | RG where networking is deployed | `"rg-landing-zone-dev"` |
| `location` | `string` | Azure region | `"eastus2"` |

### Optional Variables

| Variable | Type | Description | Default |
|------|------|-------------|---------|
| `vnet_name` | `string` | VNet display name | `"vnet-new"` |
| `vnet_address_space` | `list(string)` | VNet CIDR blocks | `["10.0.0.0/16"]` |
| `subnet_configs` | `list(object(...))` | Subnet definitions (see schema below) | See below |
| `nsg_rules` | `map(list(object(...)))` | NSG rules per NSG | See below |
| `public_ip_configs` | `list(object(...))` | Public IP definitions | `[]` |
| `dns_servers` | `list(string)` | Custom DNS server IPs | `[]` |
| `tags` | `map(string)` | Resource tags | `{}` |

### `subnet_configs` Object Schema

Each item in `subnet_configs` has these fields:

| Field | Type | Required | Default | Description |
|-------|------|----------|---------|-------------|
| `name` | `string` | ✅ Yes | - | Subnet name (e.g., `"snet-gateway"`) |
| `address` | `list(string)` | ✅ Yes | - | CIDR blocks (e.g., `["10.0.1.0/24"]`) |
| `nsg_name` | `string` | ❌ No | `null` | NSG name to link |
| `nsg_associated` | `bool` | ❌ No | `false` | Link NSG to subnet? |
| `delegations` | `list(object({ name = string, service = string }))` | ❌ No | `[]` | Service delegations |
| `service_endpoints` | `list(string)` | ❌ No | `[]` | Service endpoints |
| `private_endpoint_ip_configs` | `list(object({ ... }))` | ❌ No | `[]` | PE IP configs |
| `private_endpoint_network_policies` | `string` | ❌ No | `"Disabled"` | PE network policies |
| `enable_public_ip` | `bool` | ❌ No | `false` | Assign public IP? |

### `nsg_rules` Object Schema

Each NSG (frontend, backend, redis) accepts a list of rules:

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `name` | `string` | ✅ Yes | Rule name (e.g., `"AllowHTTP"`) |
| `priority` | `number` | ✅ Yes | Rule priority (100-4096) |
| `direction` | `string` | ✅ Yes | `"Inbound"` or `"Outbound"` |
| `access` | `string` | ✅ Yes | `"Allow"` or `"Deny"` |
| `protocol` | `string` | ✅ Yes | `"Tcp"`, `"Udp"`, `"Icmp"`, `"*"` |
| `source_ports` | `string` | ✅ Yes | Source ports (`"*"` for all) |
| `destination_ports` | `string` | ✅ Yes | Dest ports (`"*"` for all) |
| `source_address` | `string` | ❌ No | Source CIDR (default: `"*"`) |
| `destination_address` | `string` | ❌ No | Dest CIDR (default: `"*"`) |

### `public_ip_configs` Object Schema

Each item in `public_ip_configs` has these fields:

| Field | Type | Required | Default | Description |
|-------|------|----------|---------|---------|
| `name` | `string` | ✅ Yes | - | PIP name (e.g., `"pip-gateway"`) |
| `subnet_name` | `string` | ✅ Yes | - | Parent subnet name |
| `allocation` | `string` | ❌ No | `"Static"` | PIP allocation method |
| `sku` | `string` | ❌ No | `"Standard"` | PIP SKU |
| `domain_name_label` | `string` | ❌ No | `null` | DNS label |
| `ip_version` | `string` | ❌ No | `"IPv4"` | IP version |
| `inbound_rule` | `string` | ❌ No | `"DenyAllInbound"` | Inbound rule name |
| `outbound_rule` | `string` | ❌ No | `"DenyAllOutbound"` | Outbound rule name |

---

## 📤 Exported Outputs

| Output | Type | Description | Use Case |
|--------|------|-------------|----------|
| `vnet_id` | `string` | VNet ARM resource ID | Link VNets, peer VNets |
| `vnet_name` | `string` | VNet display name | Reference, tagging |
| `vnet_address_space` | `list(string)` | VNet CIDR blocks | IP planning |
| `vnet_dns_servers` | `list(string)` | Configured DNS servers | Custom DNS |
| `subnet_ids` | `map(string)` | Subnet ARM IDs by name | Delegate resources |
| `subnet_names` | `map(string)` | Subnet names by key | Reference |
| `subnet_address_spaces` | `map(list(string))` | Subnet CIDRs by name | IP planning |
| `subnet_delegations` | `map(list(object({ ... })))` | Subnet delegations | Service links |
| `subnet_service_endpoints` | `map(list(string))` | Subnet service endpoints | Azure services |
| `subnet_private_endpoint_network_policies` | `map(string)` | PE network policies | Security |
| `nsg_ids` | `map(string)` | NSG ARM IDs by name | Link NSGs |
| `nsg_name` | `map(string)` | NSG display names | Reference |
| `public_ip_ids` | `map(string)` | PIP ARM IDs by name | Link PIPs |
| `public_ip_addresses` | `map(string)` | PIP IP addresses | External access |

---

## 🚀 Usage Example

```hcl
module "networking" {
  source = "../../modules/02_networking"

  resource_group_name = module.resource_group.name
  location            = var.location

  vnet_name           = "vnet-hub-dev"
  vnet_address_space  = ["10.10.0.0/16"]

  subnet_configs = [
    {
      name            = "snet-gateway"
      address         = ["10.10.1.0/24"]
      nsg_name        = null
      nsg_associated  = false
      delegations = [
        { name = "gateway", service = "Microsoft.Network/virtualNetworkGateways" }
      ]
      service_endpoints = ["Microsoft.Storage", "Microsoft.Sql"]
      enable_public_ip  = true
    },
    {
      name            = "snet-frontend"
      address         = ["10.10.2.0/24"]
      nsg_name        = "nsg-frontend"
      nsg_associated  = true
      service_endpoints = ["Microsoft.AzureActiveDirectory"]
      enable_public_ip  = true
    },
    {
      name            = "snet-backend"
      address         = ["10.10.3.0/24"]
      nsg_name        = "nsg-backend"
      nsg_associated  = true
      service_endpoints = ["Microsoft.Storage", "Microsoft.Sql"]
    },
    {
      name            = "snet-redis"
      address         = ["10.10.4.0/24"]
      nsg_name        = "nsg-redis"
      nsg_associated  = true
      delegations = [
        { name = "redis", service = "Microsoft.Cache/redises" }
      ]
    },
    {
      name            = "snet-azureservices"
      address         = ["10.10.5.0/24"]
      service_endpoints = ["Microsoft.AzureActiveDirectory"]
    },
    {
      name            = "snet-database"
      address         = ["10.10.6.0/24"]
      nsg_name        = "nsg-backend"
      nsg_associated  = true
      service_endpoints = ["Microsoft.Storage", "Microsoft.Sql"]
    }
  ]

  nsg_rules = {
    frontend = [
      { name = "AllowRDP", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_ports = "*", destination_ports = "3389", source_address = "*" },
      { name = "AllowSSH", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_ports = "*", destination_ports = "22", source_address = "*" },
      { name = "AllowHTTP", priority = 120, direction = "Inbound", access = "Allow", protocol = "Tcp", source_ports = "*", destination_ports = "80", source_address = "*" },
      { name = "AllowHTTPS", priority = 130, direction = "Inbound", access = "Allow", protocol = "Tcp", source_ports = "*", destination_ports = "443", source_address = "*" },
      { name = "DenyICMP", priority = 140, direction = "Inbound", access = "Deny", protocol = "Icmp", source_ports = "*", destination_ports = "*", source_address = "*" },
      { name = "DenyAllInbound", priority = 4096, direction = "Inbound", access = "Deny", protocol = "*", source_ports = "*", destination_ports = "*", source_address = "*" },
      { name = "AllowVNetOutbound", priority = 100, direction = "Outbound", access = "Allow", protocol = "*", source_ports = "*", destination_ports = "*", source_address = "*", destination_address = "*" },
      { name = "AllowAzureOutbound", priority = 110, direction = "Outbound", access = "Allow", protocol = "*", source_ports = "*", destination_ports = "*", source_address = "*", destination_address = "AzureCloud" },
      { name = "DenyAllOutbound", priority = 4096, direction = "Outbound", access = "Deny", protocol = "*", source_ports = "*", destination_ports = "*", source_address = "*", destination_address = "*" },
    ]
    backend = [
      { name = "AllowMySQL", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_ports = "*", destination_ports = "3306", source_address = "10.10.0.0/16" },
      { name = "AllowMariaDB", priority = 110, direction = "Inbound", access = "Allow", protocol = "Tcp", source_ports = "*", destination_ports = "3307", source_address = "10.10.0.0/16" },
      { name = "DenyICMP", priority = 120, direction = "Inbound", access = "Deny", protocol = "Icmp", source_ports = "*", destination_ports = "*", source_address = "*" },
      { name = "DenyAllInbound", priority = 4096, direction = "Inbound", access = "Deny", protocol = "*", source_ports = "*", destination_ports = "*", source_address = "*" },
      { name = "AllowVNetOutbound", priority = 100, direction = "Outbound", access = "Allow", protocol = "*", source_ports = "*", destination_ports = "*", source_address = "*", destination_address = "*" },
      { name = "DenyAllOutbound", priority = 4096, direction = "Outbound", access = "Deny", protocol = "*", source_ports = "*", destination_ports = "*", source_address = "*", destination_address = "*" },
    ]
    redis = [
      { name = "AllowRedis", priority = 100, direction = "Inbound", access = "Allow", protocol = "Tcp", source_ports = "*", destination_ports = "6379,6380", source_address = "10.10.0.0/16" },
      { name = "DenyICMP", priority = 120, direction = "Inbound", access = "Deny", protocol = "Icmp", source_ports = "*", destination_ports = "*", source_address = "*" },
      { name = "DenyAllInbound", priority = 4096, direction = "Inbound", access = "Deny", protocol = "*", source_ports = "*", destination_ports = "*", source_address = "*" },
      { name = "AllowVNetOutbound", priority = 100, direction = "Outbound", access = "Allow", protocol = "*", source_ports = "*", destination_ports = "*", source_address = "*", destination_address = "*" },
      { name = "DenyAllOutbound", priority = 4096, direction = "Outbound", access = "Deny", protocol = "*", source_ports = "*", destination_ports = "*", source_address = "*", destination_address = "*" },
    ]
  }

  public_ip_configs = [
    { name = "pip-gateway", subnet_name = "snet-gateway", allocation = "Static", sku = "Standard", domain_name_label = "gateway-dev" },
    { name = "pip-frontend", subnet_name = "snet-frontend", allocation = "Static", sku = "Standard", domain_name_label = "frontend-dev" },
  ]

  tags = {
    Environment = "dev"
    Module      = "networking"
    Team        = "platform"
  }
}
```

---

## 📊 CIDR Allocation Reference

| Subnet Name | CIDR | Purpose | Max Hosts |
|---|---|---|---|
| `snet-gateway` | `10.0.1.0/24` | Virtual Network Gateway | 254 |
| `snet-frontend` | `10.0.2.0/24` | Frontend tier (web apps, load balancers) | 254 |
| `snet-backend` | `10.0.3.0/24` | Backend tier (APIs, databases) | 254 |
| `snet-redis` | `10.0.4.0/24` | Azure Cache for Redis | 254 |
| `snet-azureservices` | `10.0.5.0/24` | Azure service integration | 254 |
| `snet-database` | `10.0.6.0/24` | Database tier (SQL, storage) | 254 |

**Total VNet Address Space:** `10.0.0.0/16` (65,536 IP addresses)  
**Remaining Address Space:** `10.0.7.0 - 10.0.255.0` (16,322+ subnets available)

---

## 🛡️ NSG Rules Summary

### Frontend NSG (`nsg-frontend`)

| # | Rule | Priority | Direction | Access | Protocol | Ports | Purpose |
|---|------|----------|-----------|--------|----------|-------|---------|
| 1 | AllowRDP | 100 | Inbound | Allow | Tcp | 3389 | Remote desktop |
| 2 | AllowSSH | 110 | Inbound | Allow | Tcp | 22 | SSH access |
| 3 | AllowHTTP | 120 | Inbound | Allow | Tcp | 80 | Web traffic |
| 4 | AllowHTTPS | 130 | Inbound | Allow | Tcp | 443 | Secure web |
| 5 | DenyICMP | 140 | Inbound | Deny | Icmp | * | Block ping |
| 6 | DenyAllInbound | 4096 | Inbound | Deny | * | * | Default deny |
| 7 | AllowVNetOutbound | 100 | Outbound | Allow | * | * | VNet communication |
| 8 | AllowAzureOutbound | 110 | Outbound | Allow | * | * | Azure services |
| 9 | DenyAllOutbound | 4096 | Outbound | Deny | * | * | Default deny |

### Backend NSG (`nsg-backend`)

| # | Rule | Priority | Direction | Access | Protocol | Ports | Purpose |
|---|------|----------|-----------|--------|----------|-------|---------|
| 1 | AllowMySQL | 100 | Inbound | Allow | Tcp | 3306 | MySQL access |
| 2 | AllowMariaDB | 110 | Inbound | Allow | Tcp | 3307 | MariaDB access |
| 3 | DenyICMP | 120 | Inbound | Deny | Icmp | * | Block ping |
| 4 | DenyAllInbound | 4096 | Inbound | Deny | * | * | Default deny |
| 5 | AllowVNetOutbound | 100 | Outbound | Allow | * | * | VNet communication |
| 6 | DenyAllOutbound | 4096 | Outbound | Deny | * | * | Default deny |

### Redis NSG (`nsg-redis`)

| # | Rule | Priority | Direction | Access | Protocol | Ports | Purpose |
|---|------|----------|-----------|--------|----------|-------|---------|
| 1 | AllowRedis | 100 | Inbound | Allow | Tcp | 6379,6380 | Redis access |
| 2 | DenyICMP | 120 | Inbound | Deny | Icmp | * | Block ping |
| 3 | DenyAllInbound | 4096 | Inbound | Deny | * | * | Default deny |
| 4 | AllowVNetOutbound | 100 | Outbound | Allow | * | * | VNet communication |
| 5 | DenyAllOutbound | 4096 | Outbound | Deny | * | * | Default deny |

---

## 📐 Network Architecture Diagram

```
                          ┌─────────────────────────────────────────────────┐
                          │              Azure VNet (10.0.0.0/16)            │
                          │  Location: ${location}                          │
                          │                                                 │
  ┌──────────────┐       │  ┌─────────────────────────────────────────────┐ │
  │  Public IP   │───────┼──▶│  snet-gateway (10.0.1.0/24)               │ │
  │  (Gateway)   │       │  │  Delegations: VirtualNetworkGateway         │ │
  └──────────────┘       │  └─────────────────────────────────────────────┘ │
                         │                                                 │
  ┌──────────────┐       │  ┌─────────────────────────────────────────────┐ │
  │  Public IP   │───────┼──▶│  snet-frontend (10.0.2.0/24)              │ │
  │  (Frontend)  │       │  │  NSG: nsg-frontend (RDP, SSH, HTTP, HTTPS) │ │
  └──────────────┘       │  └─────────────────────────────────────────────┘ │
                         │                                                 │
                         │  ┌─────────────────────────────────────────────┐ │
                         │  │  snet-backend (10.0.3.0/24)                 │ │
                         │  │  NSG: nsg-backend (MySQL, MariaDB)          │ │
                         │  └─────────────────────────────────────────────┘ │
                         │                                                 │
                         │  ┌─────────────────────────────────────────────┐ │
                         │  │  snet-redis (10.0.4.0/24)                   │ │
                         │  │  NSG: nsg-redis (Redis ports)               │ │
                         │  └─────────────────────────────────────────────┘ │
                         │                                                 │
                         │  ┌─────────────────────────────────────────────┐ │
                         │  │  snet-azureservices (10.0.5.0/24)           │ │
                         │  │  Service Endpoints: AzureActiveDirectory     │ │
                         │  └─────────────────────────────────────────────┘ │
                         │                                                 │
                         │  ┌─────────────────────────────────────────────┐ │
                         │  │  snet-database (10.0.6.0/24)                │ │
                         │  │  NSG: nsg-backend | Service Endpoints:      │ │
                         │  │  Storage, SQL                                │ │
                         │  └─────────────────────────────────────────────┘ │
                          └─────────────────────────────────────────────────┘
```

---

## ⚠️ Important Notes

1. **CIDR Conflict Resolution:** The module uses `aztfexport` naming with `azurerm_subnet_template` as fallback. Ensure no CIDR overlap in your VNet.

2. **NSG Association:** Setting `nsg_associated = true` links the NSG to the subnet. The NSG must exist (created separately) before linking.

3. **Service Delegation:** Subnets with delegations (e.g., Gateway, Redis) require specific delegation types. Use the exact service principal names.

4. **Public IP Cost:** Each public IP incurs a small hourly charge (~$3.65/mo per static IP in Standard SKU).

5. **NRP (NetworkRules):** All NSGs are created with `enable_network_rule_set = true` for full NSG feature support.

6. **AzureServices Subnet:** The `snet-azureservices` subnet is used for Azure Service Endpoints. Do not deploy resources here.

7. **Gateway Subnet:** The gateway subnet name MUST be exactly `"GatewaySubnet"` for Azure to recognize it. The module handles this automatically.

---

## 📁 Module Files

| File | Purpose |
|------|---------|
| `main.tf` | VNet, Subnets, NSGs, Public IP, DNS, and Locals resource definitions with detailed comments |
| `variables.tf` | Input variable definitions (subnet schemas, NSG rules, public IP configs) |
| `outputs.tf` | Output definitions (VNet, subnet, NSG, and PIP IDs/names) |
| `README.md` | This documentation file |