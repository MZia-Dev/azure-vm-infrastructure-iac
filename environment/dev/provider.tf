# ──────────────────────────────────────────────────────────
# 🏛️ Terraform Settings Block
# 🎯 Enforces minimum Terraform CLI version and pins the
#    Azure provider version to ensure compatibility.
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
# ☁️ Provider: Azure (azurerm)
# 🎯 Configures the Azure Resource Manager provider for the
#    Dev environment. Uses default authentication (managed
#    identity, CLI login, or environment variables).
# 📌 `features {}` = No special provider features enabled;
#    resources use their default behavior.
# ──────────────────────────────────────────────────────────
provider "azurerm" {
  features {}
}
