package custom_tags

import (
	"context"
	"encoding/json"
	"fmt"
	"terraform-provider-orcasecurity/orcasecurity/api_client"

	"github.com/hashicorp/terraform-plugin-framework-validators/stringvalidator"
	"github.com/hashicorp/terraform-plugin-framework/path"
	"github.com/hashicorp/terraform-plugin-framework/resource"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/planmodifier"
	"github.com/hashicorp/terraform-plugin-framework/resource/schema/stringplanmodifier"
	"github.com/hashicorp/terraform-plugin-framework/schema/validator"
	"github.com/hashicorp/terraform-plugin-framework/types"
	"github.com/hashicorp/terraform-plugin-log/tflog"
)

var (
	_ resource.Resource                = &customTagResource{}
	_ resource.ResourceWithConfigure   = &customTagResource{}
	_ resource.ResourceWithImportState = &customTagResource{}
)

type customTagResource struct {
	apiClient *api_client.APIClient
}

type customTagResourceModel struct {
	ID          types.String `tfsdk:"id"`
	Name        types.String `tfsdk:"name"`
	Description types.String `tfsdk:"description"`
	Tags        types.Map    `tfsdk:"tags"`
	Rule        types.String `tfsdk:"rule"`
	RuleType    types.String `tfsdk:"rule_type"`
	Disabled    types.Bool   `tfsdk:"disabled"`
	Dynamic     types.Bool   `tfsdk:"dynamic"`
	CreatedAt   types.String `tfsdk:"created_at"`
	UpdatedAt   types.String `tfsdk:"updated_at"`
}

func NewCustomTagResource() resource.Resource {
	return &customTagResource{}
}

func (r *customTagResource) Metadata(_ context.Context, req resource.MetadataRequest, resp *resource.MetadataResponse) {
	resp.TypeName = req.ProviderTypeName + "_custom_tags"
}

func (r *customTagResource) Configure(_ context.Context, req resource.ConfigureRequest, resp *resource.ConfigureResponse) {
	if req.ProviderData == nil {
		return
	}
	r.apiClient = req.ProviderData.(*api_client.APIClient)
}

func (r *customTagResource) ImportState(ctx context.Context, req resource.ImportStateRequest, resp *resource.ImportStateResponse) {
	resource.ImportStatePassthroughID(ctx, path.Root("id"), req, resp)
}

func (r *customTagResource) Schema(ctx context.Context, req resource.SchemaRequest, resp *resource.SchemaResponse) {
	resp.Schema = schema.Schema{
		Description: "Provides a Custom Tag rule resource for creating dynamic tags based on asset conditions.",
		Attributes: map[string]schema.Attribute{
			"id": schema.StringAttribute{
				Computed: true,
				PlanModifiers: []planmodifier.String{
					stringplanmodifier.UseStateForUnknown(),
				},
				Description: "Custom tag rule ID.",
			},
			"name": schema.StringAttribute{
				Description: "Custom tag rule name.",
				Required:    true,
				Validators: []validator.String{
					stringvalidator.LengthAtLeast(1),
				},
			},
			"description": schema.StringAttribute{
				Description: "Description of the custom tag rule.",
				Optional:    true,
			},
			"tags": schema.MapAttribute{
				Description: "Key-value pairs of tags to apply when the rule matches.",
				ElementType: types.StringType,
				Optional:    true,
			},
			"rule": schema.StringAttribute{
				Description: "JSON-formatted rule definition that determines when this tag should be applied.",
				Required:    true,
				Validators: []validator.String{
					stringvalidator.LengthAtLeast(1),
				},
			},
			"rule_type": schema.StringAttribute{
				Description: "Type of rule, typically 'json'.",
				Optional:    true,
				Computed:    true,
				PlanModifiers: []planmodifier.String{
					stringplanmodifier.UseStateForUnknown(),
				},
			},
			"disabled": schema.BoolAttribute{
				Description: "Whether the custom tag rule is disabled.",
				Optional:    true,
			},
			"dynamic": schema.BoolAttribute{
				Description: "Whether the custom tag rule is dynamic.",
				Optional:    true,
			},
			"created_at": schema.StringAttribute{
				Description: "When the custom tag rule was created.",
				Computed:    true,
			},
			"updated_at": schema.StringAttribute{
				Description: "When the custom tag rule was last updated.",
				Computed:    true,
			},
		},
	}
}

func (r *customTagResource) Create(ctx context.Context, req resource.CreateRequest, resp *resource.CreateResponse) {
	var plan customTagResourceModel
	diags := req.Plan.Get(ctx, &plan)
	resp.Diagnostics.Append(diags...)
	if resp.Diagnostics.HasError() {
		return
	}

	// Convert the plan to API format
	customTag, err := r.convertPlanToCustomTag(ctx, plan)
	if err != nil {
		resp.Diagnostics.AddError(
			"Error Converting Plan",
			"Could not convert plan to custom tag: "+err.Error(),
		)
		return
	}

	tflog.Debug(ctx, "Creating custom tag", map[string]interface{}{
		"name": customTag.Name,
	})

	customTag, err = r.apiClient.CreateCustomTag(*customTag)
	if err != nil {
		resp.Diagnostics.AddError(
			"Error Creating Custom Tag",
			"Could not create custom tag: "+err.Error(),
		)
		return
	}

	// Convert the response back to the model
	state, err := r.convertCustomTagToState(ctx, customTag)
	if err != nil {
		resp.Diagnostics.AddError(
			"Error Converting Response",
			"Could not convert custom tag response to state: "+err.Error(),
		)
		return
	}

	diags = resp.State.Set(ctx, &state)
	resp.Diagnostics.Append(diags...)
}

func (r *customTagResource) Read(ctx context.Context, req resource.ReadRequest, resp *resource.ReadResponse) {
	var state customTagResourceModel
	diags := req.State.Get(ctx, &state)
	resp.Diagnostics.Append(diags...)
	if resp.Diagnostics.HasError() {
		return
	}

	id := state.ID.ValueString()
	customTag, err := r.apiClient.GetCustomTag(id)
	if err != nil {
		resp.Diagnostics.AddError(
			"Error Reading Custom Tag",
			"Could not read custom tag ID "+id+": "+err.Error(),
		)
		return
	}

	// If the custom tag is not found, remove from state
	if customTag == nil {
		resp.State.RemoveResource(ctx)
		return
	}

	// Convert the response to the state
	newState, err := r.convertCustomTagToState(ctx, customTag)
	if err != nil {
		resp.Diagnostics.AddError(
			"Error Converting Response",
			"Could not convert custom tag response to state: "+err.Error(),
		)
		return
	}

	diags = resp.State.Set(ctx, &newState)
	resp.Diagnostics.Append(diags...)
}

func (r *customTagResource) Update(ctx context.Context, req resource.UpdateRequest, resp *resource.UpdateResponse) {
	var plan customTagResourceModel
	var state customTagResourceModel

	diags := req.Plan.Get(ctx, &plan)
	resp.Diagnostics.Append(diags...)

	diags = req.State.Get(ctx, &state)
	resp.Diagnostics.Append(diags...)

	if resp.Diagnostics.HasError() {
		return
	}

	id := state.ID.ValueString()

	// Convert the plan to API format
	customTag, err := r.convertPlanToCustomTag(ctx, plan)
	if err != nil {
		resp.Diagnostics.AddError(
			"Error Converting Plan",
			"Could not convert plan to custom tag: "+err.Error(),
		)
		return
	}

	tflog.Debug(ctx, "Updating custom tag", map[string]interface{}{
		"id":   id,
		"name": customTag.Name,
	})

	customTag, err = r.apiClient.UpdateCustomTag(id, *customTag)
	if err != nil {
		resp.Diagnostics.AddError(
			"Error Updating Custom Tag",
			"Could not update custom tag ID "+id+": "+err.Error(),
		)
		return
	}

	// Convert the response back to the state
	newState, err := r.convertCustomTagToState(ctx, customTag)
	if err != nil {
		resp.Diagnostics.AddError(
			"Error Converting Response",
			"Could not convert custom tag response to state: "+err.Error(),
		)
		return
	}

	diags = resp.State.Set(ctx, &newState)
	resp.Diagnostics.Append(diags...)
}

func (r *customTagResource) Delete(ctx context.Context, req resource.DeleteRequest, resp *resource.DeleteResponse) {
	var state customTagResourceModel
	diags := req.State.Get(ctx, &state)
	resp.Diagnostics.Append(diags...)
	if resp.Diagnostics.HasError() {
		return
	}

	id := state.ID.ValueString()

	tflog.Debug(ctx, "Deleting custom tag", map[string]interface{}{
		"id": id,
	})

	err := r.apiClient.DeleteCustomTag(id)
	if err != nil {
		resp.Diagnostics.AddError(
			"Error Deleting Custom Tag",
			"Could not delete custom tag ID "+id+": "+err.Error(),
		)
		return
	}
}

// Helper functions to convert between API and Terraform models

func (r *customTagResource) convertPlanToCustomTag(ctx context.Context, plan customTagResourceModel) (*api_client.CustomTag, error) {
	// Parse the JSON rule string
	var ruleData map[string]interface{}
	if !plan.Rule.IsNull() && !plan.Rule.IsUnknown() {
		ruleStr := plan.Rule.ValueString()
		if err := json.Unmarshal([]byte(ruleStr), &ruleData); err != nil {
			return nil, fmt.Errorf("invalid JSON in rule field: %v", err)
		}
	}

	// Convert tags map
	var tagsMap map[string]string
	if !plan.Tags.IsNull() && !plan.Tags.IsUnknown() {
		tagsMap = make(map[string]string)
		plan.Tags.ElementsAs(ctx, &tagsMap, false)
	}

	// Set default rule_type if not provided
	ruleType := "json"
	if !plan.RuleType.IsNull() && !plan.RuleType.IsUnknown() {
		ruleType = plan.RuleType.ValueString()
	}

	customTag := &api_client.CustomTag{
		Name:        plan.Name.ValueString(),
		Description: plan.Description.ValueString(),
		Tags:        tagsMap,
		Rule:        ruleData,
		RuleType:    ruleType,
		Disabled:    plan.Disabled.ValueBool(),
		Dynamic:     plan.Dynamic.ValueBool(),
	}

	return customTag, nil
}

func (r *customTagResource) convertCustomTagToState(ctx context.Context, customTag *api_client.CustomTag) (customTagResourceModel, error) {
	tflog.Debug(ctx, "Converting custom tag to state", map[string]interface{}{
		"id":          customTag.ID,
		"name":        customTag.Name,
		"description": customTag.Description,
		"rule_type":   customTag.RuleType,
		"disabled":    customTag.Disabled,
		"dynamic":     customTag.Dynamic,
		"created_at":  customTag.CreatedAt,
		"updated_at":  customTag.UpdatedAt,
		"rule":        customTag.Rule,
		"tags":        customTag.Tags,
	})

	state := customTagResourceModel{
		ID:          types.StringValue(customTag.ID),
		Name:        types.StringValue(customTag.Name),
		Description: types.StringValue(customTag.Description),
		RuleType:    types.StringValue(customTag.RuleType),
		Disabled:    types.BoolValue(customTag.Disabled),
		Dynamic:     types.BoolValue(customTag.Dynamic),
		CreatedAt:   types.StringValue(customTag.CreatedAt),
		UpdatedAt:   types.StringValue(customTag.UpdatedAt),
	}

	// Convert rule to JSON string
	if customTag.Rule != nil {
		ruleBytes, err := json.Marshal(customTag.Rule)
		if err != nil {
			return state, fmt.Errorf("error marshaling rule to JSON: %v", err)
		}
		state.Rule = types.StringValue(string(ruleBytes))
	} else {
		state.Rule = types.StringNull()
	}

	// Convert tags map
	if len(customTag.Tags) > 0 {
		tagsMap, diags := types.MapValueFrom(ctx, types.StringType, customTag.Tags)
		if diags.HasError() {
			return state, fmt.Errorf("error converting tags map: %v", diags.Errors())
		}
		state.Tags = tagsMap
	} else {
		state.Tags = types.MapNull(types.StringType)
	}

	return state, nil
}