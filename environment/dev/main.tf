# ═══════════════════════════════════════════════════════════
# 🏗️ ENVIRONMENT: Development (Dev)
# 📂 Terraform Main Configuration File
# 🎯 Purpose: Orchestrate all infrastructure modules for the Dev environment
# ═══════════════════════════════════════════════════════════

# ────────────────────────────────────────────────────────────
# 📦 Module: Resource Groups
# 🎯 Creates Azure Resource Groups to logically organize
#    all Dev environment resources. Uses `for_each` to
#    iterate over `var.resource_groups` from terraform.tfvars.
# ────────────────────────────────────────────────────────────
module "resource_groups" {
  for_each = var.resource_groups
  source   = "../../modules/01_resource_group"

  name     = each.value.name
  location = each.value.location
  tags     = each.value.tags
}

# ────────────────────────────────────────────────────────────
# 🌐 Module: Virtual Networks
# 🎯 Deploys Azure Virtual Networks (VNet) with configurable
#    subnets for the Dev environment. References the resource
#    group name from the previously created module output.
# ────────────────────────────────────────────────────────────
module "virtual_networks" {
  for_each = var.virtual_networks
  source   = "../../modules/02_networking"

  resource_group_name  = each.value.resource_group_name
  location             = each.value.location
  virtual_network_name = each.value.name
  address_space        = each.value.address_space
  subnets              = each.value.subnets
  tags                 = each.value.tags
}

# ────────────────────────────────────────────────────────────
# 💻 Module: Compute (Virtual Machines)
# 🎯 Deploys Azure Virtual Machines inside the created
#    subnets for the Dev environment. References subnet IDs
#    dynamically from the virtual_networks module outputs.
# 📌 Subnet ID Path:
#    virtual_networks[<vnet_key>].subnet_ids[<subnet_name>]
# ────────────────────────────────────────────────────────────
module "compute" {
  for_each = var.compute_instances
  source   = "../../modules/03_compute"

  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  subnet_id           = module.virtual_networks[each.value.network_module].subnet_ids[each.value.subnet_name]
  vm_instances        = each.value.vm_instances
  tags                = each.value.tags
}

# ────────────────────────────────────────────────────────────
# 🔐 Module: Key Vault (04_key_vault)
# 🎯 Creates Azure Key Vault to store secrets, keys, and certificates.
#    Secrets are generated from vm_passwords map values.
# ────────────────────────────────────────────────────────────
module "key_vault" {
  source = "../../modules/04_key_vault"

  key_vault_name         = var.key_vault.key_vault_name
  resource_group_name    = var.key_vault.resource_group_name
  location               = var.key_vault.location
  tenant_id              = var.key_vault.tenant_id
  object_id              = var.key_vault.object_id
  sku_name               = var.key_vault.sku_name
  allowed_ip_ranges      = var.key_vault.allowed_ip_ranges
  vm_passwords           = var.key_vault.vm_passwords
  secret_expiration_date = var.key_vault.secret_expiration_date
}
