package custom_tags_test

import (
	"fmt"
	"terraform-provider-orcasecurity/orcasecurity"
	"testing"

	"github.com/hashicorp/terraform-plugin-testing/helper/acctest"
	"github.com/hashicorp/terraform-plugin-testing/helper/resource"
)

func TestAccCustomTagResource(t *testing.T) {
	rName := acctest.RandomWithPrefix("tf-acc-test")
	resourceName := "orcasecurity_custom_tags.test"

	resource.Test(t, resource.TestCase{
		ProtoV6ProviderFactories: orcasecurity.TestAccProtoV6ProviderFactories,
		Steps: []resource.TestStep{
			// Create and Read testing
			{
				Config: orcasecurity.TestProviderConfig + testAccCustomTagResourceConfig(rName),
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttr(resourceName, "name", rName),
					resource.TestCheckResourceAttr(resourceName, "rule_type", "json"),
					resource.TestCheckResourceAttr(resourceName, "disabled", "false"),
					resource.TestCheckResourceAttr(resourceName, "dynamic", "false"),
					resource.TestCheckResourceAttrSet(resourceName, "id"),
					resource.TestCheckResourceAttrSet(resourceName, "created_at"),
				),
			},
			// ImportState testing
			{
				ResourceName:      resourceName,
				ImportState:       true,
				ImportStateVerify: true,
			},
			// Update and Read testing
			{
				Config: orcasecurity.TestProviderConfig + testAccCustomTagResourceConfigUpdated(rName),
				Check: resource.ComposeAggregateTestCheckFunc(
					resource.TestCheckResourceAttr(resourceName, "name", rName+"-updated"),
					resource.TestCheckResourceAttr(resourceName, "description", "Updated description"),
					resource.TestCheckResourceAttr(resourceName, "disabled", "true"),
				),
			},
		},
	})
}

func testAccCustomTagResourceConfig(name string) string {
	return fmt.Sprintf(`
resource "orcasecurity_custom_tags" "test" {
  name        = %[1]q
  description = "Test custom tag rule"
  rule_type   = "json"
  disabled    = false
  dynamic     = false
  
  tags = {
    "team" = "test-team"
  }
  
  rule = jsonencode({
    "models" = ["Inventory"]
    "type"   = "object_set"
    "with" = {
      "key"      = "Tags"
      "values"   = ["test-value"]
      "type"     = "str"
      "operator" = "in"
      "at_key"   = "test_tag"
    }
  })
}
`, name)
}

func testAccCustomTagResourceConfigUpdated(name string) string {
	return fmt.Sprintf(`
resource "orcasecurity_custom_tags" "test" {
  name        = "%[1]s-updated"
  description = "Updated description"
  rule_type   = "json"
  disabled    = true
  dynamic     = false
  
  tags = {
    "team" = "updated-team"
    "env"  = "test"
  }
  
  rule = jsonencode({
    "models" = ["Inventory"]
    "type"   = "object_set"
    "with" = {
      "key"      = "Tags"
      "values"   = ["updated-value"]
      "type"     = "str"
      "operator" = "in"
      "at_key"   = "updated_tag"
    }
  })
}
`, name)
}