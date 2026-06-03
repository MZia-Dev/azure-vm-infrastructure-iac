# ═══════════════════════════════════════════════════════════
# 📦 MODULE: Networking (02_networking)
# 📂 Variable Definitions (variables.tf)
# 🎯 Defines ALL inputs this module accepts from callers (dev/prod).
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 🔗 Resource Group Name
# 🎯 The RG where all networking resources will be created
# 📌 Required: No default, caller MUST provide this value
# ──────────────────────────────────────────────────────────
variable "resource_group_name" {
  description = "Name of the resource group in which to create network resources."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 🌍 Azure Location/Region
# 🎯 The Azure region for all networking resources
# 📌 Must match the RG location for resource co-location
# ──────────────────────────────────────────────────────────
variable "location" {
  description = "Azure region for the network resources."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 🌐 Virtual Network Name
# 🎯 Display name for the VNet (e.g., "vnet-landing-zone-dev")
# 📌 Required: No default, caller MUST provide this value
# ──────────────────────────────────────────────────────────
variable "virtual_network_name" {
  description = "Name of the Azure virtual network."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 📏 VNet Address Space (CIDR)
# 🎯 IP ranges for the virtual network (e.g., ["10.0.0.0/16"])
# 📌 Must be non-overlapping with other VNets/subnets
# ──────────────────────────────────────────────────────────
variable "address_space" {
  description = "Address space for the virtual network."
  type        = list(string)
}

# ──────────────────────────────────────────────────────────
# 📂 Subnet Definitions
# 🎯 List of subnets to create inside the VNet
# 📌 Each subnet has: name, CIDR prefix, optional service endpoints, optional delegations
# 📌 Required: No default, caller MUST provide at least one subnet
# ──────────────────────────────────────────────────────────
variable "subnets" {
  description = "List of subnets to create inside the virtual network."
  type = list(object({
    # 📛 Subnet display name
    name              = string
    # 📏 CIDR prefix for this subnet (e.g., "10.0.1.0/24")
    prefix            = string
    # 🔌 Azure service endpoints (e.g., "Microsoft.Storage")
    service_endpoints = optional(list(string), [])
    # 🔧 Service delegations (e.g., "Microsoft.Web/networkServices")
    delegations       = optional(list(string), [])
  }))
}

# ──────────────────────────────────────────────────────────
# 🏷️ Resource Tags
# 🎯 Metadata for cost tracking, ownership, environment info
# 📌 Optional: Defaults to empty map if not provided
# ──────────────────────────────────────────────────────────
variable "tags" {
  description = "Tags to apply on the network resources."
  type        = map(string)
  default     = {}
}

# ──────────────────────────────────────────────────────────
# 🛡️ DDoS Protection Toggle
# 🎯 Enables Azure DDoS Protection on the VNet
# 📌 Optional: Defaults to false (disable)
# 📌 Set to true for production security hardening
# ──────────────────────────────────────────────────────────
variable "ddos_protection_enabled" {
  description = "Enable DDoS Protection Plan for the virtual network."
  type        = bool
  default     = false
}

# ──────────────────────────────────────────────────────────
# ⏱️ Flow Logs Timeout
# 🎯 Idle timeout in minutes for Azure Network Watcher flow logs
# 📌 Optional: Defaults to 10 minutes
# ──────────────────────────────────────────────────────────
variable "flow_timeout_in_minutes" {
  description = "The idle timeout for flow logs in minutes."
  type        = number
  default     = 10
}
