# ═══════════════════════════════════════════════════════════
# 🏭 ENVIRONMENT: Production (Prod)
# 📂 Terraform Main Configuration File (main.tf)
# 🎯 Entry point for provisioning production infrastructure.
#    Orchestrates three custom Terraform modules:
#    1️⃣ Resource Group  → 2️⃣ Networking  → 3️⃣ Compute
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 📦 Module: Resource Groups (01_resource_group)
# 🎯 Creates Azure Resource Groups for Prod resources.
# 🔄 Iterates over `var.resource_groups` map to create one
#    RG per entry using `for_each` meta-argument.
# ──────────────────────────────────────────────────────────
module "resource_groups" {
  for_each = var.resource_groups
  source   = "../../modules/01_resource_group"

  name     = each.value.name
  location = each.value.location
  tags     = each.value.tags
}

# ──────────────────────────────────────────────────────────
# 🌐 Module: Virtual Networks (02_networking)
# 🎯 Creates Azure Virtual Networks, subnets, and peering.
# 🔄 Iterates over `var.virtual_networks` map. Each VNet
#    is deployed into its assigned Resource Group.
# ──────────────────────────────────────────────────────────
module "virtual_networks" {
  for_each = var.virtual_networks
  source   = "../../modules/02_networking"

  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  virtual_network_name = each.value.name
  address_space        = each.value.address_space
  subnets              = each.value.subnets
  tags                 = each.value.tags
}

# ──────────────────────────────────────────────────────────
# 💻 Module: Compute Instances (03_compute)
# 🎯 Creates Azure Virtual Machines in the specified subnet.
# 🔄 Iterates over `var.compute_instances` map. Uses
#    interpolated subnet_id from the networking module to
#    place VMs in the correct network segment.
# ──────────────────────────────────────────────────────────
module "compute" {
  for_each = var.compute_instances
  source   = "../../modules/03_compute"

  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  subnet_id           = module.virtual_networks[each.value.network_module].subnet_ids[each.value.subnet_name]
  vm_instances        = each.value.vm_instances
  tags                = each.value.tags
}

# ──────────────────────────────────────────────────────────
# 🔐 Module: Key Vault (04_key_vault)
# 🎯 Creates Azure Key Vault for secret management.
# 🔄 Created in the admin RG to store VM admin passwords.
# ──────────────────────────────────────────────────────────
module "key_vault" {
  source = "../../modules/04_key_vault"

  key_vault_name    = var.key_vault_name
  resource_group_name = module.resource_groups["admin"].name
  location          = module.resource_groups["admin"].location
  tenant_id         = var.tenant_id
  object_id         = var.object_id
  sku_name          = "standard"

  vm_passwords     = var.key_vault_vm_passwords
  secret_expiration_date = var.key_vault_secret_expiry
  allowed_ip_ranges = var.allowed_ip_ranges
}
