# 🔐 Module 04: Key Vault (Secure Secret Management)

> **Purpose:** 🗝️ Provisions Azure Key Vault with RBAC-based access policies and dynamic secret management using programmatic loops for enterprise-grade credential storage.

---

## 📋 Overview

This module creates and manages **Azure Key Vault** infrastructure at scale. It handles all the secret management infrastructure needed for secure credential storage across environments:

- ✅ **Azure Key Vault** (`azurerm_key_vault`) - Enterprise-grade secrets management
- ✅ **RBAC Authorization** - Role-Based Access Control for modern Azure security
- ✅ **Soft Delete Protection** - 90-day recovery window for accidental deletions
- ✅ **Network ACLs** - Optional IP-based network restrictions
- ✅ **Dynamic Secret Generation** - `for_each` loop creates secrets for each VM instance
- ✅ **Service Principal Access** - Automated access policy via Key Vault Contributor role
- ✅ **SKU Selection** - Standard (software-backed) or Premium (HSM-backed) tiers

---

## 🏗️ Resources Created

| # | Resource Type | Resource Name | Count | Purpose |
|---|--------------|---------------|-------|---------|
| 1 | `azurerm_key_vault` | `key_vault` | 1 | Main Key Vault instance with soft-delete and RBAC |
| 2 | `azurerm_key_vault_secret` | `vm_secrets[{name}]` | Per VM | Individual secrets for each VM admin password |
| 3 | `azurerm_role_assignment` | `key_vault_contributor` | 1 | Grants Key Vault Contributor role to deployment principal |
| 4 | `azurerm_client_config` | `current` | 1 (data) | Retrieves current deployment principal identity |

---

## 🔧 Core Engineering Purpose

This module enables **secure, programmatic secret management** for multi-environment infrastructure. Instead of managing credentials manually or storing them in plain text, secrets are:

1. **Dynamically generated** via the compute module's scaled VM loops
2. **Programmatically stored** using `for_each` across all VM instances
3. **Isolated per environment** with dedicated Key Vault instances
4. **Access-controlled** via Azure RBAC roles (Key Vault Contributor)

```hcl
# Example: Secrets are created dynamically per VM instance
vm_passwords = {
  "webserver01-admin-password" = "generated-password-1"
  "webserver02-admin-password" = "generated-password-2"
  "apiserver01-admin-password" = "generated-password-3"
}
```

**Key Features:**
- 🔄 **`for_each` Pattern:** Each VM password becomes an independent Key Vault secret
- 🔐 **RBAC Authorization:** Modern Azure access control (replaces legacy access policies)
- 🛡️ **Soft Delete:** 90-day recovery window for accidentally deleted secrets
- 🌐 **Network ACLs:** Optional IP range restrictions for enhanced security
- 💎 **SKU Flexibility:** Choose Standard (software) or Premium (HSM) backing

---

## 📥 Localized Inputs (Variables)

### Required Variables

| Variable | Type | Description | Example Value |
|-----|-----|-------------|------------|
| `key_vault_name` | `string` | Globally unique name for the Azure Key Vault (DNS entry) | `"kv-dev-infra-001"` |
| `resource_group_name` | `string` | Resource Group where Key Vault is deployed | `"rg-landing-zone-dev"` |
| `location` | `string` | Azure region for Key Vault provisioning | `"eastus2"` |
| `tenant_id` | `string` | Azure Active Directory tenant ID | `"xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"` |
| `object_id` | `string` | Object ID of the service principal/user for access | `"yyyyyyyy-yyyy-yyyy-yyyy-yyyyyyyyyyyy"` |
| `vm_passwords` | `map(string)` | Map of VM admin passwords to store as secrets | `{"vm1-pass": "abc123", ...}` |

### Optional Variables

| Variable | Type | Default | Description |
|-----|-----|---------|-------------|
| `sku_name` | `string` | `"standard"` | Key Vault pricing tier (`"standard"` or `"premium"`) |
| `allowed_ip_ranges` | `list(string)` | `[]` | IPv4 CIDR ranges allowed to access the Key Vault |
| `secret_expiration_date` | `string` | `"2030-12-31T23:59:59Z"` | ISO 8601 expiration date for all stored secrets |

---

## 📤 Exported Outputs

This module does **not** define explicit outputs in `outputs.tf`. All secret values are managed internally within the Key Vault and accessed via Azure SDK/CLI.

To retrieve secrets programmatically:

```bash
# List all secrets in the vault
az keyvault secret list --vault-name "<key-vault-name>" --output table

# Get a specific secret
az keyvault secret get --vault-name "<key-vault-name>" --name "<secret-name>"

# Retrieve secret value
az keyvault secret get-value --vault-name "<key-vault-name>" --name "<secret-name>"
```

---

## 🚀 Usage Example

```hcl
module "key_vault" {
  source = "../../modules/04_key_vault"

  key_vault_name      = "kv-${var.environment}-${var.prefix}-001"
  resource_group_name = module.resource_group.name
  location            = var.location
  tenant_id           = data.azurerm_client_config.current.tenant_id
  object_id           = data.azurerm_client_config.current.object_id
  vm_passwords        = module.compute.vm_passwords_map

  sku_name            = "standard"
  allowed_ip_ranges   = []
  secret_expiration_date = "2030-12-31T23:59:59Z"

  tags = {
    Environment = var.environment
    Module      = "key_vault"
    Team        = "platform"
  }
}
```

---

## 📊 SKU Comparison

| Tier | SKU | Key Storage | Use Case | Cost |
|------|-----|-------------|----------|------|
| Standard | `"standard"` | Software-backed | Development, Testing | Low |
| Premium | `"premium"` | HSM-backed (FIPS 140-2) | Production, Compliance | Higher |

---

## 🔐 Security Features

| Feature | Value | Description |
|---------|-------|-------------|
| Soft Delete | `90 days` | Recovery window for deleted vaults/secrets |
| RBAC Authorization | `enabled` | Modern Azure role-based access control |
| Network ACLs | `configurable` | Optional IP-based filtering |
| Purge Protection | Implicit | Works with soft delete for enterprise safety |
| HSM Backing | `optional` | Premium SKU provides FIPS 140-2 Level 2 |

---

## ⚠️ Important Notes

1. **Globally Unique Name:** `key_vault_name` must be unique across **all Azure tenants** globally (creates DNS entry: `<name>.vaultcore.azure.net`)
2. **RBAC Requires Time:** After deployment, it may take 1-2 minutes for RBAC role assignments to propagate
3. **Secret Values:** Never commit actual password values in plain text. Use Terraform Cloud variables, Azure DevOps secrets, or a secret manager
4. **Network ACLs:** Setting `default_action = "Allow"` with empty `ip_rules` allows all Azure services. For tighter control, specify explicit IP ranges
5. **Tenant ID:** The `tenant_id` must match the Azure AD tenant where the Key Vault will reside

---

## 📁 Module Files

| File | Purpose |
|------|---------|
| `main.tf` | Key Vault, secrets, and role assignment resource definitions with detailed comments |
| `variables.tf` | Input variable definitions (schemas, types, defaults) |
| `README.md` | This documentation file |