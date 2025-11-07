# orcasecurity_custom_tags

Provides a Custom Tag rule resource for creating dynamic tags based on asset conditions.

Custom tag rules allow you to automatically tag assets in your environment based on complex criteria such as:
- GitHub team ownership (via CodeOwners)
- GitHub organization ownership 
- Cloud resource tags
- Kubernetes resource labels
- Asset types and properties

This resource is particularly useful for implementing team-based asset tagging for business units, compliance tracking, and access control.

## Example Usage

### Basic Custom Tag Rule

```terraform
resource "orcasecurity_custom_tags" "team_security" {
  name        = "scp-security-team"
  description = "Tag assets owned by the security team"
  rule_type   = "json"
  disabled    = false
  dynamic     = false
  
  tags = {
    "team" = "security-team"
    "env"  = "production"
  }
  
  rule = jsonencode({
    "models" = ["Inventory"]
    "type"   = "object_set"
    "with" = {
      "key"      = "Tags"
      "values"   = ["security-team"]
      "type"     = "str"
      "operator" = "in"
      "at_key"   = "ct_owner"
    }
  })
}
```

### Advanced Team-based Rule (GitHub + Cloud Tags)

```terraform
resource "orcasecurity_custom_tags" "team_platform" {
  name        = "scp-platform-team"
  description = "Complex tagging rule for platform team based on GitHub ownership and cloud tags"
  rule_type   = "json"
  disabled    = false
  dynamic     = false
  
  tags = {
    "team" = "platform-team"
  }
  
  # This rule matches assets that are either:
  # - Owned by @commercetools/platform-team (via GitHub CodeOwners)
  # - Tagged with 'platform' in ct_owner cloud tag
  # - Kubernetes resources with 'platform' label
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
        # OR conditions for different ownership patterns
        {
          "type"     = "operation"
          "operator" = "or"
          "values" = [
            # GitHub CodeOwners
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
                    "values"   = ["@commercetools/platform-team"]
                    "operator" = "in"
                  }
                }
              }
            },
            # Cloud resource tags
            {
              "key"      = "Tags"
              "values"   = ["platform"]
              "type"     = "str"
              "operator" = "in"
              "at_key"   = "ct_owner"
            },
            # Kubernetes resources
            {
              "keys"     = ["K8sPod"]
              "type"     = "object"
              "with" = {
                "key"      = "Labels"
                "type"     = "str"
                "values"   = ["platform"]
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
```

### GitHub Organization Ownership

```terraform
resource "orcasecurity_custom_tags" "frontend_org" {
  name        = "scp-frontend-org"
  description = "Tag assets from FrontasticGmbH organization"
  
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
```

## Argument Reference

* `name` - (Required) The name of the custom tag rule. Must be unique.
* `description` - (Optional) Description of what this custom tag rule does.
* `rule` - (Required) JSON-encoded rule definition that determines when this tag should be applied to assets.
* `tags` - (Optional) Key-value pairs of tags to apply when the rule matches.
* `rule_type` - (Optional) Type of rule. Defaults to "json".
* `disabled` - (Optional) Whether the rule is disabled. Defaults to false.
* `dynamic` - (Optional) Whether the rule is dynamic. Defaults to false.

## Attribute Reference

In addition to all arguments above, the following attributes are exported:

* `id` - The unique identifier of the custom tag rule.
* `created_at` - When the rule was created.
* `updated_at` - When the rule was last updated.

## Import

Custom tag rules can be imported using their ID:

```shell
terraform import orcasecurity_custom_tags.example <rule_id>
```

## Rule Structure Reference

The `rule` field accepts complex JSON structures for asset matching. Common patterns:

### GitHub Team Matching
```json
{
  "keys": ["CodeRepository"],
  "type": "object",
  "model": "CodeRepository",
  "operator": "has",
  "with": {
    "keys": ["CodeOriginData"],
    "type": "object_set",
    "models": ["CodeOrigin"],
    "operator": "has",
    "with": {
      "keys": ["CodeOwners"],
      "type": "object_set",
      "models": ["CodeOwner"],
      "operator": "has",
      "with": {
        "key": "Name",
        "type": "str",
        "values": ["@organization/team-name"],
        "operator": "in"
      }
    }
  }
}
```

### Cloud Resource Tags
```json
{
  "key": "Tags",
  "values": ["tag-value"],
  "type": "str",
  "operator": "in",
  "at_key": "tag-key"
}
```

### Kubernetes Resource Labels
```json
{
  "keys": ["K8sPod"],
  "type": "object",
  "with": {
    "key": "Labels",
    "type": "str",
    "values": ["label-value"],
    "operator": "in",
    "at_key": "label-key"
  },
  "model": "K8sPod",
  "operator": "has"
}
```