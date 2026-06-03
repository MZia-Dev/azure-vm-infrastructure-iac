# ═══════════════════════════════════════════════════════════
# 📦 MODULE: Compute (03_compute)
# 📂 Variable Definitions (variables.tf)
# 🎯 Defines ALL inputs this module accepts for VM provisioning
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 🔗 Resource Group Name
# 🎯 RG where compute resources (VMs, NICs, PIPs) will be deployed
# 📌 Required - No default value
# ──────────────────────────────────────────────────────────
variable "resource_group_name" {
  description = "Name of the resource group for compute resources."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 🌍 Azure Region/Location
# 🎯 Azure region where compute resources will be provisioned
# 📌 Must match the RG and networking region for consistency
# 📌 Required - No default value
# ──────────────────────────────────────────────────────────
variable "location" {
  description = "Azure region for the compute resources."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 🔗 Subnet ID (ARM)
# 🎯 Subnet ARM ID where VM network interfaces will connect
# 📌 Format: "/subscriptions/{subId}/resourceGroups/{rg}/providers/Microsoft.Network/virtualNetworks/{vnet}/subnets/{subnet}"
# 📌 Required - No default value
# ──────────────────────────────────────────────────────────
variable "subnet_id" {
  description = "Subnet ID where compute instances are deployed."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 🖥️ VM Instances List
# 🎯 Core input: Defines ALL VMs to deploy (supports multi-instance)
# 📌 Each item in the list = one VM with full config
# 📌 Uses list(object(...)) for structured, typed definitions
# ──────────────────────────────────────────────────────────
variable "vm_instances" {
  description = "List of compute instances to create with optional configurations."
  type = list(object({
    # ──📛 VM Name
    # 🎯 Display name of the VM (e.g., "webserver01", "appserver02")
    # ─────────────────────────────────────────────────────────
    name                         = string

    # ──📐 VM SKU/SIZE
    # 🎯 Compute resources for the VM (e.g., "Standard_B2s", "Standard_D2s_v3")
    # ─────────────────────────────────────────────────────────
    size                         = string

    # ──👤 Admin Username
    # 🎯 OS admin account name (e.g., "azureuser", "admin")
    # ─────────────────────────────────────────────────────────
    admin_username               = string

    # ──🔐 Admin Password
    # 🎯 Password for authentication (null = SSH key mode)
    # 📌 If null, disable_password_authentication = true is set
    # ─────────────────────────────────────────────────────────
    admin_password               = optional(string, null)

    # ──💻 SSH Key Path
    # 🎯 Local path to SSH public key (e.g., "~/.ssh/id_rsa.pub")
    # 📌 Used for SSH key authentication when admin_password is null
    # ─────────────────────────────────────────────────────────
    admin_ssh_key_path           = optional(string, null)

    # ──💾 OS Disk Caching
    # 🎯 Disk caching strategy
    # 📌 Options: "None", "ReadOnly", "ReadWrite" (default: "ReadWrite")
    # ─────────────────────────────────────────────────────────
    os_disk_caching              = optional(string, "ReadWrite")

    # ──💿 OS Disk Storage Type
    # 🎯 Storage tier for OS disk
    # 📌 Options: "Standard_LRS", "Premium_LRS", "StandardSSD_LRS" (default: "Standard_LRS")
    # ─────────────────────────────────────────────────────────
    os_disk_storage_account_type = optional(string, "Standard_LRS")

    # ──🖼️ Image Publisher
    # 🎯 OS marketplace publisher (default: "Canonical" = Ubuntu)
    # 📌 Examples: "Canonical", "MicrosoftSQLServer", "RedHat"
    # ─────────────────────────────────────────────────────────
    image_publisher              = optional(string, "Canonical")

    # ──📦 Image Offer
    # 🎯 OS family/marketplace offer (default: "UbuntuServer")
    # 📌 Examples: "UbuntuServer", "0001-com-ubuntu-server-jammy"
    # ─────────────────────────────────────────────────────────
    image_offer                  = optional(string, "UbuntuServer")

    # ──🏷️ Image SKU
    # 🎯 Specific OS version SKU (default: "22_04-lts")
    # 📌 Examples: "22_04-lts", "18_04-lts", "2019-Datacenter"
    # ─────────────────────────────────────────────────────────
    image_sku                    = optional(string, "22_04-lts")

    # ──📌 Image Version
    # 🎯 OS image version (default: "latest")
    # 📌 Examples: "latest", "18.04-LTS", "16.04.252"
    # ─────────────────────────────────────────────────────────
    image_version                = optional(string, "latest")

    # ──⚡ Accelerated Networking
    # 🎯 SR-IOV for lower latency (default: false)
    # 📌 Enables direct DPDK passthrough for network performance
    # ─────────────────────────────────────────────────────────
    enable_accelerated_networking = optional(bool, false)

    # ──🌐 Public IP
    # 🎯 Assign public IP to this VM (default: false)
    # 📌 Creates a static public IP resource per VM
    # ─────────────────────────────────────────────────────────
    enable_public_ip             = optional(bool, false)

    # ──📏 Private IP Allocation
    # 🎯 DHCP vs Static IP assignment (default: "Dynamic")
    # 📌 Options: "Dynamic" (DHCP) or "Static"
    # ─────────────────────────────────────────────────────────
    private_ip_allocation        = optional(string, "Dynamic")
  }))
}

# ────────────────────────────🏷️ Resource Tags
# 🎯 Key-value pairs for resource organization, cost tracking, and governance
# 📌 Inherited from calling environment (dev/prod)
# 📌 Empty map {} by default
# ────────────────────────────🏷️ Resource Tags
variable "tags" {
  description = "Tags to apply on compute resources."
  type        = map(string)
  default     = {}
}

# ────────────────────────────🔧 VM Extensions Toggle
# 🎯 Enables Azure VM extensions (e.g., Custom Script, Monitoring, DCR)
# 📌 Default: false - extensions not deployed
# 📌 Set to true to enable extension resources in main.tf
# ────────────────────────────🔧 VM Extensions Toggle
variable "enable_vm_extensions" {
  description = "Enable VM extensions for additional configuration."
  type        = bool
  default     = false
}
