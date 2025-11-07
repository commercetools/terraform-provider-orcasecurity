package api_client

import (
	"fmt"
)

// CustomTag represents a custom tag rule in Orca
type CustomTag struct {
	ID          string                 `json:"id,omitempty"`
	Name        string                 `json:"name"`
	Description string                 `json:"description"`
	Tags        map[string]string      `json:"tags,omitempty"`
	Rule        map[string]interface{} `json:"rule"`
	RuleType    string                 `json:"rule_type"`
	Disabled    bool                   `json:"disabled"`
	Dynamic     bool                   `json:"dynamic"`
	CreatedAt   string                 `json:"created_at,omitempty"`
	UpdatedAt   string                 `json:"updated_at,omitempty"`
}

type customTagAPIResponseType struct {
	Data CustomTag `json:"data"`
}

type customTagListAPIResponseType struct {
	Data []CustomTag `json:"data"`
}

// DoesCustomTagExist checks if a custom tag exists by ID
func (client *APIClient) DoesCustomTagExist(id string) (bool, error) {
	resp, _ := client.Head(fmt.Sprintf("/api/custom_tags/%s", id))
	return resp.StatusCode() == 200, nil
}

// GetCustomTag retrieves a custom tag by ID
func (client *APIClient) GetCustomTag(id string) (*CustomTag, error) {
	resp, err := client.Get(fmt.Sprintf("/api/custom_tags/%s", id))
	if err != nil {
		return nil, err
	}

	// Check if the response is 404 (not found)
	if resp.StatusCode() == 404 {
		return nil, nil
	}

	response := customTagAPIResponseType{}
	if err = resp.ReadJSON(&response); err != nil {
		return nil, err
	}

	customTag := response.Data
	return &customTag, nil
}

// CreateCustomTag creates a new custom tag rule
func (client *APIClient) CreateCustomTag(data CustomTag) (*CustomTag, error) {
	resp, err := client.Post("/api/custom_tags", data)
	if err != nil {
		return nil, err
	}

	response := customTagAPIResponseType{}
	if err = resp.ReadJSON(&response); err != nil {
		return nil, err
	}

	customTag := response.Data
	return &customTag, nil
}

// UpdateCustomTag updates an existing custom tag rule
func (client *APIClient) UpdateCustomTag(id string, data CustomTag) (*CustomTag, error) {
	resp, err := client.Put(fmt.Sprintf("/api/custom_tags/%s", id), data)
	if err != nil {
		return nil, err
	}

	response := customTagAPIResponseType{}
	if err = resp.ReadJSON(&response); err != nil {
		return nil, err
	}

	customTag := response.Data
	return &customTag, nil
}

// DeleteCustomTag deletes a custom tag rule
func (client *APIClient) DeleteCustomTag(id string) error {
	resp, err := client.Delete(fmt.Sprintf("/api/custom_tags/%s", id))
	if err != nil {
		return err
	}

	if resp.StatusCode() >= 400 {
		return fmt.Errorf("failed to delete custom tag: %d", resp.StatusCode())
	}

	return nil
}

// ListCustomTags retrieves all custom tag rules
func (client *APIClient) ListCustomTags() ([]CustomTag, error) {
	resp, err := client.Get("/api/custom_tags")
	if err != nil {
		return nil, err
	}

	response := customTagListAPIResponseType{}
	if err = resp.ReadJSON(&response); err != nil {
		return nil, err
	}

	return response.Data, nil
}