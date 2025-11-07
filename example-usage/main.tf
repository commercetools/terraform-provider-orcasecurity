# Example Terraform configuration using the enhanced Orca Security provider
# This version uses environment variables instead of terraform.tfvars

terraform {
  required_providers {
    orcasecurity = {
      source = "commercetools/orcasecurity"
      # For local development, comment out the version to use the local provider
      # version = "~> 1.0"
    }
  }
}

# Configure the Orca Security Provider
# This will automatically use environment variables:
# - ORCASECURITY_API_TOKEN
# - ORCASECURITY_API_ENDPOINT (optional, defaults to https://app.orcasecurity.io)
provider "orcasecurity" {
  # No need to specify api_token and api_endpoint when using env vars
  # The provider automatically reads:
  # - ORCASECURITY_API_TOKEN
  # - ORCASECURITY_API_ENDPOINT
}

# Example 1: Custom Tag Rule for Security Team
# Equivalent to your Python script's generate_custom_tag_rule function
resource "orcasecurity_custom_tags" "security_team" {
  name        = "scp-security-team"
  description = "Custom tag rule for security team based on GitHub teams @commercetools/security-team and Cloud Resource Tags 'security, security-platform' and Kubernetes Resources Labels 'security, security-platform' (excluding CloudAccounts)"
  rule_type   = "json"
  disabled    = false
  dynamic     = false
  
  tags = {
    "team" = "security-team"
  }
  
  # This matches the structure from your Python script
  rule = jsonencode({
    "models" = ["Inventory"]
    "type"   = "object_set"
    "with" = {
      "type"     = "operation"
      "operator" = "and"
      "values" = [
        # Exclude CloudAccounts
        {
          "key"      = "Type"
          "type"     = "str"
          "values"   = ["CloudAccount"]
          "operator" = "not_in"
        },
        # OR condition for various ownership patterns
        {
          "type"     = "operation"
          "operator" = "or"
          "values" = [
            # GitHub team CodeOwners condition
            {
              "keys"     = ["CodeRepository"]
              "type"     = "object"
              "model"    = "CodeRepository"
              "operator" = "has"
              "with" = {
                "keys"     = ["CodeOriginData"]
                "type"     = "object_set"
                "models"   = ["CodeOrigin"]
                "operator" = "has"
                "with" = {
                  "keys"     = ["CodeOwners"]
                  "type"     = "object_set"
                  "models"   = ["CodeOwner"]
                  "operator" = "has"
                  "with" = {
                    "key"      = "Name"
                    "type"     = "str"
                    "values"   = ["@commercetools/security-team"]
                    "operator" = "in"
                  }
                }
              }
            },
            # Cloud resource tags condition
            {
              "key"      = "Tags"
              "values"   = ["security", "security-platform"]
              "type"     = "str"
              "operator" = "in"
              "at_key"   = "ct_owner"
            },
            # K8s Namespace labels
            {
              "keys"     = ["K8sNamespace"]
              "type"     = "object"
              "with" = {
                "key"      = "Labels"
                "type"     = "str"
                "values"   = ["security", "security-platform"]
                "operator" = "in"
                "at_key"   = "ct_owner"
              }
              "model"    = "K8sNamespace"
              "operator" = "has"
            },
            # K8s Pod labels  
            {
              "keys"     = ["K8sPod"]
              "type"     = "object"
              "with" = {
                "key"      = "Labels"
                "type"     = "str"
                "values"   = ["security", "security-platform"]
                "operator" = "in"
                "at_key"   = "ct_owner"
              }
              "model"    = "K8sPod"
              "operator" = "has"
            }
          ]
        }
      ]
    }
  })
}

# Example 2: Discovery View for Security Team Source Code Vulnerabilities
# Equivalent to your Python script's create_team_query function
resource "orcasecurity_discovery_view" "security_team_source_code_vulns" {
  name = "[team-security] Source Code Vulnerabilities"

  organization_level = true
  view_type          = "discovery"
  extra_params       = {}
  
  filter_data = {
    query = jsonencode({
      "type" = "object_set"
      "with" = {
        "type"     = "operation"
        "values" = [
          {
            "key"      = "Status"
            "type"     = "str"
            "values"   = ["open", "in_progress"]
            "operator" = "in"
          },
          {
            "key"      = "Category"
            "type"     = "str"
            "values"   = ["Source code vulnerabilities"]
            "operator" = "in"
          },
          {
            "operator" = "or"
            "type"     = "operation"
            "values" = [
              # GitHub team condition using RiskFindings (this was the missing piece!)
              {
                "key"      = "RiskFindings"
                "values"   = ["security-team"]
                "type"     = "json"
                "operator" = "containing"
                "at_key"   = ["code_owners", 0]
              }
            ]
          }
        ]
        "operator" = "and"
      }
      "models" = ["Alert"]
    })
  }
}

# Example 3: Frontend Team via GitHub Organization
resource "orcasecurity_custom_tags" "frontend_team" {
  name        = "scp-frontend-team"
  description = "Custom tag rule for frontend team based on GitHub Organization FrontasticGmbH"
  
  tags = {
    "team" = "frontend-team"
    "org"  = "FrontasticGmbH"
  }
  
  rule = jsonencode({
    "models" = ["Inventory"]
    "type"   = "object_set"
    "with" = {
      "type"     = "operation"
      "operator" = "and"
      "values" = [
        {
          "key"      = "Type"
          "type"     = "str"
          "values"   = ["CloudAccount"]
          "operator" = "not_in"
        },
        {
          "key"      = "Url"
          "values"   = ["github.com/FrontasticGmbH"]
          "type"     = "str"
          "operator" = "containing"
        }
      ]
    }
  })
}

# Example 4: Discovery View for GitHub Organization
resource "orcasecurity_discovery_view" "frontend_org_vulns" {
  name = "[team-frontend] Source Code Vulnerabilities"

  organization_level = true
  view_type          = "discovery"
  extra_params       = {}
  
  filter_data = {
    query = jsonencode({
      "type" = "object_set"
      "with" = {
        "type"     = "operation"
        "values" = [
          {
            "key"      = "Status"
            "type"     = "str"
            "values"   = ["open", "in_progress"]
            "operator" = "in"
          },
          {
            "key"      = "Category"
            "type"     = "str"
            "values"   = ["Source code vulnerabilities"]
            "operator" = "in"
          },
          {
            "operator" = "or"
            "type"     = "operation"
            "values" = [
              # GitHub organization condition using RiskFindings
              {
                "key"      = "RiskFindings"
                "values"   = ["github.com/FrontasticGmbH"]
                "type"     = "json"
                "operator" = "containing"
                "at_key"   = ["repository", "url"]
              }
            ]
          }
        ]
        "operator" = "and"
      }
      "models" = ["Alert"]
    })
  }
}

# Output the created resource IDs
output "security_team_custom_tag_id" {
  description = "ID of the security team custom tag rule"
  value       = orcasecurity_custom_tags.security_team.id
}

output "security_team_discovery_view_id" {
  description = "ID of the security team discovery view"
  value       = orcasecurity_discovery_view.security_team_source_code_vulns.id
}

output "frontend_team_custom_tag_id" {
  description = "ID of the frontend team custom tag rule"
  value       = orcasecurity_custom_tags.frontend_team.id
}

output "frontend_team_discovery_view_id" {
  description = "ID of the frontend team discovery view"
  value       = orcasecurity_discovery_view.frontend_org_vulns.id
}