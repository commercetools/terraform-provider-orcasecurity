# Enhanced Orca Security Terraform Provider

This directory contains examples for using the enhanced Orca Security Terraform provider with **RiskFindings support**.

## 🚀 Quick Start

### 1. Set Environment Variables
```bash
export ORCASECURITY_API_TOKEN='your-api-token-here'
export ORCASECURITY_API_ENDPOINT='https://app.eu.orcasecurity.io'  # or .io for US
```

### 2. Run the Setup Script
```bash
./quick-start.sh
```

### 3. Apply Configuration
```bash
./tf-apply.sh
```

## 📁 Files

- **`main.tf`** - Main Terraform configuration with discovery views and custom tags
- **`quick-start.sh`** - Setup script that configures everything for you
- **`tf-apply.sh`** - Clean apply script with confirmation
- **`QUICK-GUIDE.md`** - Detailed setup guide

## ✨ What Gets Created

### Discovery Views (✅ Working with RiskFindings!)
- **Security Team View**: Filters source code vulnerabilities by `code_owners` containing "security-team"
- **Frontend Team View**: Filters vulnerabilities by repository URL containing "github.com/FrontasticGmbH"

### Custom Tags (⚠️ Implementation Issue)
- Security team tags based on GitHub teams, cloud tags, and K8s labels  
- Frontend team tags based on GitHub organization

## 🔧 Manual Commands

If you prefer to run commands manually:

```bash
# Setup environment
export TF_CLI_CONFIG_FILE=~/.terraform.d/terraformrc
export ORCASECURITY_API_TOKEN='your-token'

# Plan
terraform plan

# Apply
terraform apply

# Destroy
terraform destroy
```

## 🎯 Key Enhancement: RiskFindings Support

The original provider issue was: **"does not support RiskFindings"**

✅ **FIXED!** The discovery view resource now properly supports RiskFindings JSON queries:

```hcl
# This now works!
filter_data = {
  query = jsonencode({
    # ... complex query with RiskFindings fields
    values = [{
      at_key   = ["code_owners", 0]
      key      = "RiskFindings"  # ← This field now works!
      operator = "containing"
      type     = "json"
      values   = ["security-team"]
    }]
  })
}
```

## 🏗️ Development

The provider is built locally and uses Terraform's development overrides:

```hcl
# ~/.terraform.d/terraformrc
provider_installation {
  dev_overrides {
    "commercetools/orcasecurity" = "/path/to/local/provider"
  }
  direct {}
}
```

This allows you to use the enhanced provider without publishing to the registry.