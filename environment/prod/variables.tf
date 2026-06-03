# ═══════════════════════════════════════════════════════════
# 🏭 ENVIRONMENT: Production (Prod)
# 📂 Terraform Variable Definitions (variables.tf)
# 🎯 Defines the SCHEMA for all configurable inputs.
#    Values are set in terraform.tfvars.
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 📦 Variable: Resource Groups (Schema)
# 🎯 Schema for Azure Resource Groups.
# 📌 Each RG needs: name, location, tags
# ──────────────────────────────────────────────────────────
variable "resource_groups" {
  description = "Map of resource groups to create in this environment."
  type = map(object({
    name     = string
    location = string
    tags     = map(string)
  }))
}

# ──────────────────────────────────────────────────────────
# 🌐 Variable: Virtual Networks (Schema)
# 🎯 Schema for Azure Virtual Networks + subnets.
# 📌 Each VNet needs: name, location, RG name, address_space, subnets[], tags
# 📌 Each subnet needs: name, prefix, optional service_endpoints, optional delegations
# ──────────────────────────────────────────────────────────
variable "virtual_networks" {
  description = "Map of virtual networks to create in this environment."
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

# ──────────────────────────────────────────────────────────
# 💻 Variable: Compute Instances (Schema)
# 🎯 Schema for Azure Virtual Machine groups.
# 📌 Each compute group needs: name, location, RG name, network_module, subnet_name, vm_instances[], tags
# 📌 Each VM needs: name, size, admin creds, disk config, image config, networking options
# ──────────────────────────────────────────────────────────
variable "compute_instances" {
  description = "Map of compute groups to create in this environment."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    network_module      = string
    subnet_name         = string
    vm_instances = list(object({
      name                         = string
      size                         = string
      admin_username               = string
      admin_password               = optional(string, null)
      admin_ssh_key_path           = optional(string, null)
      os_disk_caching              = optional(string, "ReadWrite")
      os_disk_storage_account_type = optional(string, "Standard_LRS")
      image_publisher              = optional(string, "Canonical")
      image_offer                  = optional(string, "UbuntuServer")
      image_sku                    = optional(string, "22_04-lts")
      image_version                = optional(string, "latest")
      enable_accelerated_networking = optional(bool, false)
      enable_public_ip             = optional(bool, false)
      private_ip_allocation        = optional(string, "Dynamic")
    }))
    tags = map(string)
  }))
}

# ──────────────────────────────────────────────────────────
# 🔐 Variable: Key Vault
# 🎯 Configuration for Azure Key Vault to store VM secrets.
# ──────────────────────────────────────────────────────────
variable "key_vault_name" {
  description = "Name of the Azure Key Vault."
  type        = string
}

variable "key_vault_vm_passwords" {
  description = "Map of VM names to passwords for Key Vault secrets."
  type        = map(string)
}

variable "key_vault_secret_expiry" {
  description = "Expiration date for Key Vault secrets in UTC format."
  type        = string
}

variable "allowed_ip_ranges" {
  description = "List of IP addresses allowed to access Key Vault."
  type        = list(string)
  default     = []
}

variable "tenant_id" {
  description = "Azure tenant ID for Key Vault and resource creation."
  type        = string
}

variable "object_id" {
  description = "Object ID of the principal for Key Vault access policy."
  type        = string
}
