# ═══════════════════════════════════════════════════════════
# 🏭 ENVIRONMENT: Production (Prod)
# 📂 Terraform Provider Configuration (provider.tf)
# 🎯 Defines Terraform and Azure Provider settings for Prod.
#    This file configures the infrastructure toolchain.
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 🛠️ Terraform Core Requirements
# 🎯 Specifies minimum Terraform version and Azure provider
#    requirements. Ensures compatibility across all team
#    members and CI/CD pipelines.
# ──────────────────────────────────────────────────────────
terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# ──────────────────────────────────────────────────────────
# ☁️ Azure Resource Manager Provider
# 🎯 Configures the Azure cloud provider for Terraform.
# 📌 prevent_deletion_if_resources = false: Allows RG deletion
#    even if orphaned resources exist (use with caution in Prod).
# ──────────────────────────────────────────────────────────
provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}
