# ──────────────────────────────────────────────────────────
# 📦 Variable: Resource Groups
# 🎯 Defines the structure for all Azure Resource Groups
#    in this environment. Each RG is keyed by a unique name
#    in terraform.tfvars.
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
# 🌐 Variable: Virtual Networks
# 🎯 Defines the structure for all Azure VNet resources in
#    this environment. Each VNet includes subnet configs
#    with optional service endpoints and delegations.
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
# 💻 Variable: Compute Instances
# 🎯 Defines the structure for all Azure Virtual Machine
#    groups in this environment. Each compute group contains
#    a list of VM instances with their configurations.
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
