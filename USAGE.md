# Enhanced Orca Security Terraform Provider - Usage Guide

This guide shows you how to use the enhanced Terraform provider that replaces your Python scripts for managing Orca Security custom tags and discovery views.

## Quick Start

### 1. Install the Provider Locally

```bash
# From the provider root directory
./setup.sh
```

### 2. Set up Your Configuration

```bash
cd example-usage
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your credentials:
```hcl
orca_api_token    = "your-actual-api-token"
orca_api_endpoint = "https://app.eu.orcasecurity.io"  # or your region
```

### 3. Initialize and Apply

```bash
terraform init
terraform plan
terraform apply
```

## What's New vs Your Python Scripts

### ✅ Custom Tags Resource (`orcasecurity_custom_tags`)
**Replaces:** `orca_business_units_creator.py`

**Benefits:**
- Terraform state management (drift detection)
- Proper lifecycle management
- Idempotent operations
- Version control friendly
- Rollback capabilities

**Example:**
```hcl
resource "orcasecurity_custom_tags" "security_team" {
  name = "scp-security-team"
  tags = { "team" = "security-team" }
  rule = jsonencode({
    # Same complex rules as your Python script
    # GitHub teams, cloud tags, K8s labels, etc.
  })
}
```

### ✅ Enhanced Discovery Views (`orcasecurity_discovery_view`)
**Replaces:** `orca_discovery_views_creator.py`

**New Features:**
- **RiskFindings support** (this was missing!)
- GitHub team filtering: `"at_key": ["code_owners", 0]`
- GitHub org filtering: `"at_key": ["repository", "url"]`
- Proper validation and error handling

**Example:**
```hcl
resource "orcasecurity_discovery_view" "team_vulns" {
  name = "[team-security] Source Code Vulnerabilities"
  filter_data = {
    query = jsonencode({
      # Now supports RiskFindings!
      "RiskFindings": {
        "values": ["security-team"],
        "at_key": ["code_owners", 0]
      }
    })
  }
}
```

## Migration from Python Scripts

### Before (Python):
```python
# orca_business_units_creator.py
def generate_custom_tag_rule(team, team_name):
    rule = {
        "name": f"scp-{team_name}",
        "rule": complex_rule_structure,
        "tags": {"team": team_name}
    }
    create_custom_tag_rule(rule)

# orca_discovery_views_creator.py  
def create_team_query(team_config):
    query = {
        "RiskFindings": {
            "values": [team],
            "at_key": ["code_owners", 0]
        }
    }
    create_discovery_view(name, query)
```

### After (Terraform):
```hcl
# Custom tag rule
resource "orcasecurity_custom_tags" "team" {
  name = "scp-${var.team_name}"
  tags = { "team" = var.team_name }
  rule = jsonencode({
    # Same complex rule structure from Python
  })
}

# Discovery view with RiskFindings
resource "orcasecurity_discovery_view" "team_vulns" {
  name = "[team-${var.team_name}] Source Code Vulnerabilities"
  filter_data = {
    query = jsonencode({
      # RiskFindings now works!
      "RiskFindings": {
        "values": [var.team_name],
        "at_key": ["code_owners", 0]
      }
    })
  }
}
```

## Advanced Patterns

### 1. Multi-Team Configuration

```hcl
# Define teams as variables
locals {
  teams = {
    "security" = {
      github_teams = ["security-team"]
      tags = ["security", "security-platform"]
    }
    "platform" = {
      github_teams = ["platform-team", "devops-team"]
      github_orgs  = ["platform-org"]
      tags = ["platform"]
    }
  }
}

# Create resources for each team
resource "orcasecurity_custom_tags" "teams" {
  for_each = local.teams
  
  name = "scp-${each.key}"
  tags = { "team" = each.key }
  rule = jsonencode({
    # Complex rule using each.value.github_teams, each.value.tags, etc.
  })
}

resource "orcasecurity_discovery_view" "team_vulns" {
  for_each = local.teams
  
  name = "[team-${each.key}] Source Code Vulnerabilities"
  # ... RiskFindings configuration
}
```

### 2. Module-based Organization

```hcl
# modules/team-resources/main.tf
module "security_team" {
  source = "./modules/team-resources"
  
  team_name    = "security"
  github_teams = ["security-team"]
  cloud_tags   = ["security", "security-platform"]
  github_orgs  = []
}

module "frontend_team" {
  source = "./modules/team-resources"
  
  team_name    = "frontend"
  github_teams = []
  cloud_tags   = ["frontend", "ui"]
  github_orgs  = ["FrontasticGmbH"]
}
```

## Key Advantages

### 🎯 **State Management**
- Terraform tracks current state
- Detects configuration drift
- Automatic updates and cleanup

### 🔄 **Idempotent Operations**
- Safe to run multiple times
- Only changes what's necessary
- No duplicate resource creation

### 📝 **Version Control**
- Configuration as code
- Track changes over time
- Code review process
- Rollback capabilities

### 🚀 **CI/CD Integration**
- Automated deployments
- Consistent environments
- Policy as code validation

### 🛡️ **RiskFindings Support**
- GitHub team filtering now works
- GitHub organization filtering
- Proper validation and error handling

## Troubleshooting

### Common Issues:

1. **Provider not found**
   ```bash
   # Re-run setup
   ./setup.sh
   terraform init
   ```

2. **API authentication errors**
   ```bash
   # Check your terraform.tfvars
   # Ensure API token is correct
   # Verify API endpoint matches your region
   ```

3. **RiskFindings queries not working**
   ```bash
   # Ensure you're using "Alert" model for RiskFindings
   # Check at_key structure: ["code_owners", 0] or ["repository", "url"]
   ```

Now you can manage your Orca Security configuration with all the benefits of Terraform while maintaining the same functionality as your Python scripts!