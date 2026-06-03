# ═══════════════════════════════════════════════════════════
# 📦 MODULE: Resource Group (01_resource_group)
# 📂 Variable Definitions (variables.tf)
# 🎯 Defines ALL inputs this module accepts from the caller.
# ═══════════════════════════════════════════════════════════

# ──────────────────────────────────────────────────────────
# 📛 Resource Group Name
# 🎯 The display/name of the Azure Resource Group.
# 📌 Example: "rg-landing-zone-dev" or "rg-landing-zone-prod"
# ──────────────────────────────────────────────────────────
variable "name" {
  description = "Name of the Azure Resource Group."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 🌍 Azure Region / Location
# 🎯 The Azure geographic region where this RG will be created.
# 📌 Example: "East US", "West Europe", "centralus"
# ──────────────────────────────────────────────────────────
variable "location" {
  description = "Azure region for the resource group."
  type        = string
}

# ──────────────────────────────────────────────────────────
# 🏷️ Resource Group Tags
# 🎯 Metadata key-value pairs for organization, cost tracking, etc.
# 📌 Default: Empty map (no tags)
# ──────────────────────────────────────────────────────────
variable "tags" {
  description = "Tags to apply on the resource group."
  type        = map(string)
  default     = {}
}

# ──────────────────────────────────────────────────────────
# 🔧 Optional: Managed By Metadata
# 🎯 Identifies the management entity (e.g., CI/CD pipeline ID).
# 📌 Default: null (not set)
# ──────────────────────────────────────────────────────────
variable "managed_by" {
  description = "Optional entity that manages this resource group."
  type        = string
  default     = null
}

# ──────────────────────────────────────────────────────────
# 🔧 Optional: Custom Properties
# 🎯 Additional arbitrary key-value pairs for custom metadata.
# 📌 Default: Empty map (no custom properties)
# ──────────────────────────────────────────────────────────
variable "custom_properties" {
  description = "Optional custom metadata for resource group."
  type        = map(string)
  default     = {}
}
