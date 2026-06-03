# ═══════════════════════════════════════════════════════════
# 🏭 ENVIRONMENT: Production (Prod)
# 📂 Terraform Variables (terraform.tfvars)
# 🎯 PRODUCTION VALUES: Overrides the variable schemas defined
#    in variables.tf. THIS FILE should NEVER be committed to
#    version control for security reasons.
# ════════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 📦 Resource Group Configuration (Prod)
# 🎯 Defines the production resource group.
# 📌 RG Name: rg-landing-zone-prod
# 📌 Region:  centralus (Central US)
# ──────────────────────────────────────────────────────────
resource_groups = {
  prod_rg = {
    name     = "rg-landing-zone-prod"
    location = "centralus"
    tags = {
      environment = "prod"
      managed_by  = "terraform"
    }
  }
}

# ──────────────────────────────────────────────────────────
# 🌐 Virtual Network Configuration (Prod)
# 🎯 Defines the production VNet and subnets.
# 📌 VNet CIDR: 10.2.0.0/16 (4,096 private IPs)
# 📌 Subnets:
#    - snet-app (10.2.1.0/24): Application tier subnet
#    - snet-db   (10.2.2.0/24): Database tier subnet
# ──────────────────────────────────────────────────────────
virtual_networks = {
  prod_vnet = {
    name                = "vnet-landing-zone-prod"
    location            = "centralus"
    resource_group_name = "rg-landing-zone-prod"
    address_space       = ["10.2.0.0/16"]
    subnets = [
      {
        name              = "snet-app"
        prefix            = "10.2.1.0/24"
        service_endpoints = ["Microsoft.Storage", "Microsoft.Sql"]
        delegations       = []
      },
      {
        name              = "snet-db"
        prefix            = "10.2.2.0/24"
        service_endpoints = ["Microsoft.Sql"]
        delegations       = []
      }
    ]
    tags = {
      environment = "prod"
      workload     = "landing-zone"
    }
  }
}

# ──────────────────────────────────────────────────────────
# 💻 Compute / Virtual Machine Configuration (Prod)
# 🎯 Defines the production VM layout:
#    - 2 Frontend VMs (frontend-01, frontend-02) for HA web tier
#    - 2 Backend VMs  (backend-01, backend-02)  for HA app tier
# 📌 VM Size: Standard_E2s_v3 (2 vCPUs, 16 GB RAM)
# 📌 OS:        Ubuntu 22.04 LTS
# 📌 Disk:      Premium_LRS (High-performance SSD)
# ──────────────────────────────────────────────────────────
compute_instances = {
  prod_compute = {
    name                = "compute-prod"
    location            = "centralus"
    resource_group_name = "rg-landing-zone-prod"
    network_module      = "prod_vnet"
    subnet_name         = "snet-app"
    vm_instances = [
      {
        name                         = "frontend-01"
        size                         = "Standard_E2s_v3"
        admin_username               = "azureuser"
        admin_password               = "P@ssword123!"
        admin_ssh_key_path           = null
        os_disk_caching              = "ReadWrite"
        os_disk_storage_account_type = "Premium_LRS"
        image_publisher              = "Canonical"
        image_offer                  = "0001-com-ubuntu-server-jammy"
        image_sku                    = "22_04-lts"
        image_version                = "latest"
        enable_accelerated_networking = false
        enable_public_ip             = false
        private_ip_allocation        = "Dynamic"
      },
      {
        name                         = "frontend-02"
        size                         = "Standard_E2s_v3"
        admin_username               = "azureuser"
        admin_password               = "P@ssword123!"
        admin_ssh_key_path           = null
        os_disk_caching              = "ReadWrite"
        os_disk_storage_account_type = "Premium_LRS"
        image_publisher              = "Canonical"
        image_offer                  = "0001-com-ubuntu-server-jammy"
        image_sku                    = "22_04-lts"
        image_version                = "latest"
        enable_accelerated_networking = false
        enable_public_ip             = false
        private_ip_allocation        = "Dynamic"
      },
      {
        name                         = "backend-01"
        size                         = "Standard_E2s_v3"
        admin_username               = "azureuser"
        admin_password               = "P@ssword123!"
        admin_ssh_key_path           = null
        os_disk_caching              = "ReadWrite"
        os_disk_storage_account_type = "Premium_LRS"
        image_publisher              = "Canonical"
        image_offer                  = "0001-com-ubuntu-server-jammy"
        image_sku                    = "22_04-lts"
        image_version                = "latest"
        enable_accelerated_networking = false
        enable_public_ip             = false
        private_ip_allocation        = "Dynamic"
      },
      {
        name                         = "backend-02"
        size                         = "Standard_E2s_v3"
        admin_username               = "azureuser"
        admin_password               = "P@ssword123!"
        admin_ssh_key_path           = null
        os_disk_caching              = "ReadWrite"
        os_disk_storage_account_type = "Premium_LRS"
        image_publisher              = "Canonical"
        image_offer                  = "0001-com-ubuntu-server-jammy"
        image_sku                    = "22_04-lts"
        image_version                = "latest"
        enable_accelerated_networking = false
        enable_public_ip             = false
        private_ip_allocation        = "Dynamic"
      }
    ]
    tags = {
      environment = "prod"
      role        = "application"
    }
  }
}

# ──────────────────────────────────────────────────────────
# 🔐 Key Vault Configuration (Prod)
# 🎯 Defines Key Vault for secret management.
# ──────────────────────────────────────────────────────────
key_vault_name              = "kv-landing-zone-prod"
key_vault_vm_passwords      = {
  frontend-01 = "P@ssword123!"
  frontend-02 = "P@ssword123!"
  backend-01  = "P@ssword123!"
  backend-02  = "P@ssword123!"
}
key_vault_secret_expiry     = "2027-01-01T00:00:00Z"
allowed_ip_ranges           = []
tenant_id                   = "<YOUR_TENANT_ID>"
object_id                   = "<YOUR_OBJECT_ID>"
