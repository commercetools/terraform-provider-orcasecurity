# Custom Tags Resource Example

# This example shows how to create a custom tag rule that mimics the functionality 
# from your Python script (orca_business_units_creator.py).
#
# This rule tags assets based on GitHub team ownership and cloud resource tags,
# similar to the generate_custom_tag_rule function in your script.

resource "orcasecurity_custom_tags" "team_security" {
  name        = "scp-security-team"
  description = "Custom tag rule for security team based on GitHub teams @commercetools/security-team and Cloud Resource Tags 'security, security-platform' and Kubernetes Resources Labels 'security, security-platform' (excluding CloudAccounts)"
  rule_type   = "json"
  disabled    = false
  dynamic     = false
  
  tags = {
    "team" = "security-team"
  }
  
  # This rule structure matches what your Python script generates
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
        # OR condition for GitHub teams, orgs, cloud tags, and K8s resources
        {
          "type"     = "operation"
          "operator" = "or"
          "values" = [
            # CodeOwner condition for GitHub teams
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
            # Kubernetes namespace labels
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
            # Kubernetes pods labels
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

# Example for a team with GitHub organization ownership
resource "orcasecurity_custom_tags" "frontend_team" {
  name        = "scp-frontend-team"
  description = "Custom tag rule for frontend team based on GitHub Organization FrontasticGmbH and Cloud Resource Tags 'frontend, ui' (excluding CloudAccounts)"
  rule_type   = "json"
  disabled    = false
  dynamic     = false
  
  tags = {
    "team" = "frontend-team"
  }
  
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
        # OR condition for GitHub orgs and cloud tags
        {
          "type"     = "operation"
          "operator" = "or"
          "values" = [
            # GitHub organization condition
            {
              "key"      = "Url"
              "values"   = ["github.com/FrontasticGmbH"]
              "type"     = "str"
              "operator" = "containing"
            },
            # Cloud resource tags condition
            {
              "key"      = "Tags"
              "values"   = ["frontend", "ui"]
              "type"     = "str"
              "operator" = "in"
              "at_key"   = "ct_owner"
            }
          ]
        }
      ]
    }
  })
}

# Simple example with just cloud resource tags
resource "orcasecurity_custom_tags" "simple_team" {
  name        = "scp-simple-team"
  description = "Simple custom tag rule based only on cloud resource tags"
  rule_type   = "json"
  disabled    = false
  dynamic     = false
  
  tags = {
    "team" = "simple-team"
    "env"  = "production"
  }
  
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
        # Cloud resource tags condition
        {
          "key"      = "Tags"
          "values"   = ["simple-team"]
          "type"     = "str"
          "operator" = "in"
          "at_key"   = "ct_owner"
        }
      ]
    }
  })
}