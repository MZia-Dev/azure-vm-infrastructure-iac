# ═══════════════════════════════════════════════════════════
# 📦 MODULE: Compute (03_compute)
# 🎯 Creates Linux Virtual Machines (VMs), Network Interfaces
#    (NICs), and optional Public IP addresses. Supports both
#    password and SSH key authentication methods.
# ═══════════════════════════════════════════════════════════

# ─────────────────────────────────────────────────────────
# 🔄 Local Value: Instance Map
# 🎯 Transforms the `vm_instances` list into a map keyed by
#    the instance name for efficient `for_each` iteration.
# 📌 Format: { "vm1" : {...}, "vm2" : {...} }
# ────────────────────────────────────────────────
locals {
  instances = { for item in var.vm_instances : item.name => item }
}

# ──────────────────────────────────────────────────────────────
# 🌐 Azure Network Interface (NIC) - Per VM
# 🎯 Creates one NIC per VM instance for network connectivity.
# 📌 Each NIC connects to the specified subnet with optional
#    public IP association and accelerated networking support.
# ──────────────────────────────────────────────────────────────
resource "azurerm_network_interface" "vm" {
  for_each            = local.instances

  name                = "nic-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name
  accelerated_networking_enabled = each.value.enable_accelerated_networking

  dynamic "ip_configuration" {
    for_each = [1]
    content {
      name                          = "internal"
      subnet_id                     = var.subnet_id
      private_ip_address_allocation = each.value.private_ip_allocation
      public_ip_address_id          = each.value.enable_public_ip ? azurerm_public_ip.vm[each.key].id : null
    }
  }

  tags = var.tags
}

# ──────────────────────────────────────────────────────────────
# 🌍 Azure Public IP Address - Conditional Per VM
# 🎯 Creates a Static Public IP ONLY for VMs that have
#    `enable_public_ip = true`.
# 📌 Uses a filtered map to only create for qualifying instances.
# ──────────────────────────────────────────────────────────────
resource "azurerm_public_ip" "vm" {
  for_each            = { for k, v in local.instances : k => v if v.enable_public_ip }

  name                = "pip-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  tags                = var.tags
}

# ──────────────────────────────────────────────────────────────
# 🖥️ Azure Linux Virtual Machine - Per VM
# 🎯 Creates the compute instance with OS disk, image reference,
#    and authentication (password or SSH key).
# 📌 Conditionally disables password auth if SSH key is used.
# ──────────────────────────────────────────────────────────────
resource "azurerm_linux_virtual_machine" "vm" {
  for_each            = local.instances

  name                = each.key
  location            = var.location
  resource_group_name = var.resource_group_name
  network_interface_ids = [azurerm_network_interface.vm[each.key].id]
  size                = each.value.size

  admin_username = each.value.admin_username
  admin_password = each.value.admin_password

  disable_password_authentication = each.value.admin_password == null ? true : false

  dynamic "os_disk" {
    for_each = [1]
    content {
      caching              = each.value.os_disk_caching
      storage_account_type = each.value.os_disk_storage_account_type
    }
  }

  dynamic "source_image_reference" {
    for_each = [1]
    content {
      publisher = each.value.image_publisher
      offer     = each.value.image_offer
      sku       = each.value.image_sku
      version   = each.value.image_version
    }
  }

  tags = var.tags
}
