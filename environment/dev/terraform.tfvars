# ═══════════════════════════════════════════════════════════
# 🌍 ENVIRONMENT: Development (Dev)
# 📂 Terraform Variable Values (terraform.tfvars)
# 🎯 Contains concrete configuration values for the Dev
#    environment. This file is the PRIMARY source of truth
#    for resource names, sizes, and network topology.
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 📦 Resource Group Configuration
# 🎯 Defines the single Azure Resource Group for Dev.
# 📌 RG stores all Dev resources under "rg-landing-zone-dev"
#    in the "centralus" region with "dev" environment tag.
# ──────────────────────────────────────────────────────────
resource_groups = {
  dev_rg = {
    name     = "rg-landing-zone-dev"
    location = "centralus"
    tags = {
      environment = "dev"
      managed_by  = "terraform"
    }
  }
}

# ──────────────────────────────────────────────────────────
# 🌐 Virtual Network Configuration
# 🎯 Defines the Dev VNet ("vnet-landing-zone-dev") with:
#    - Address Space: 10.1.0.0/16 (65,536 IP addresses)
#    - Subnet "snet-app": 10.1.1.0/24 (256 IPs) for app tier
#    - Subnet "snet-db": 10.1.2.0/24 (256 IPs) for data tier
# ──────────────────────────────────────────────────────────
virtual_networks = {
  dev_vnet = {
    name                = "vnet-landing-zone-dev"
    location            = "centralus"
    resource_group_name = "rg-landing-zone-dev"
    address_space       = ["10.1.0.0/16"]
    subnets = [
      {
        name              = "snet-app"
        prefix            = "10.1.1.0/24"
        service_endpoints = ["Microsoft.Storage", "Microsoft.Sql"]
        delegations       = []
      },
      {
        name              = "snet-db"
        prefix            = "10.1.2.0/24"
        service_endpoints = ["Microsoft.Sql"]
        delegations       = []
      }
    ]
    tags = {
      environment = "dev"
      workload     = "landing-zone"
    }
  }
}

# ──────────────────────────────────────────────────────────
# 💻 Compute Instance Configuration
# 🎯 Defines compute instances for Dev environment:
#    - 1 Frontend VM (public-facing web tier)
#    - 1 Backend VM (internal app/data tier)
# 📌 VM Size: Standard_E2s_v3 (2 vCPU, 8 GiB RAM)
# 📌 Image: Canonical Ubuntu Server 22.04 LTS
# ──────────────────────────────────────────────────────────
compute_instances = {
  dev_compute = {
    name                = "compute-dev"
    location            = "centralus"
    resource_group_name = "rg-landing-zone-dev"
    network_module      = "dev_vnet"
    subnet_name         = "snet-app"
    vm_instances = [
      {
        name                          = "frontend-01"
        size                          = "Standard_E2s_v3"
        admin_username                = "azureuser"
        admin_password                = "P@ssword123!"
        admin_ssh_key_path            = null
        os_disk_caching               = "ReadWrite"
        os_disk_storage_account_type  = "Standard_LRS"
        image_publisher               = "Canonical"
        image_offer                   = "0001-com-ubuntu-server-jammy"
        image_sku                     = "22_04-lts"
        image_version                 = "latest"
        enable_accelerated_networking = false
        enable_public_ip              = true
        private_ip_allocation         = "Dynamic"
      },
      {
        name                          = "backend-01"
        size                          = "Standard_E2s_v3"
        admin_username                = "azureuser"
        admin_password                = "P@ssword123!"
        admin_ssh_key_path            = null
        os_disk_caching               = "ReadWrite"
        os_disk_storage_account_type  = "Standard_LRS"
        image_publisher               = "Canonical"
        image_offer                   = "0001-com-ubuntu-server-jammy"
        image_sku                     = "22_04-lts"
        image_version                 = "latest"
        enable_accelerated_networking = false
        enable_public_ip              = false
        private_ip_allocation         = "Dynamic"
      }
    ]
    tags = {
      environment = "dev"
      role        = "application"
    }
  }
}

# ──────────────────────────────────────────────────────────
# 🔐 Key Vault Configuration
# 🎯 Defines the Key Vault for storing VM passwords and secrets.
#    Secrets are auto-generated from the passwords in vm_passwords.
# ──────────────────────────────────────────────────────────
key_vault = {
  key_vault_name         = "kv-dev-landing-zone"
  resource_group_name    = "rg-landing-zone-dev"
  location               = "centralus"
  tenant_id              = "20f70650-545g-42e4-b7a8-227a8c2f5d23"  # ← Replace with your Azure Tenant ID
  object_id              = "00000000-0000-0000-0000-000000000000"  # ← Replace with your SP Object ID
  sku_name               = "standard"
  allowed_ip_ranges      = []
  vm_passwords = {
    "frontend-01-admin-password" = "P@ssword123!"
    "backend-01-admin-password"  = "P@ssword123!"
  }
  secret_expiration_date = "2030-12-31T23:59:59Z"
}
