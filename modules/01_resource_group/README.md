# 📦 Module 01: Azure Resource Group

## 🎯 Module Purpose

This module creates **Azure Resource Groups** that act as logical containers for all infrastructure resources within each environment. Resource Groups provide a way to organize, manage permissions, and track costs for related resources.

### 🔑 Key Features
- **🏷️ Tagging Support**: Automatically applies environment-specific tags
- **🔄 Multi-Environment**: Reused across `dev` and `prod` environments
- **📊 Map-Based**: Accepts multiple resource groups via a map variable
- **✅ Idempotent**: Safe to run multiple times

### 📂 Module Files

| File | Purpose |
|------|---------|
| `main.tf` | Core resource definitions using `azurerm_resource_group` |
| `variables.tf` | Input variable schemas (RG map + location) |
| `outputs.tf` | Exported identifiers (ID, name, location, tags) |

### 📥 Inputs

| Variable | Type | Description | Default |
|----------|------|-------------|---------|
| `resource_groups` | `map(object(...))` | Map of resource groups to create | *(required)* |
| `location` | `string` | Azure region for resources | `"eastus"` |

### 📤 Outputs

| Output | Type | Description |
|--------|------|-------------|
| `id` | `map(string)` | Azure Resource Manager IDs |
| `name` | `map(string)` | Resource group names |
| `location` | `map(string)` | Azure regions |
| `tags` | `map(map(string))` | Applied tags |