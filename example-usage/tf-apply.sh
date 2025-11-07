#!/bin/bash

# Clean terraform apply script for the enhanced Orca Security provider

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Applying Orca Security Terraform Configuration${NC}"
echo ""

# Check if environment variables are set
if [[ -z "$ORCASECURITY_API_TOKEN" ]]; then
    echo -e "${RED}❌ ORCASECURITY_API_TOKEN is not set${NC}"
    echo ""
    echo "Please set your API token first:"
    echo -e "${BLUE}export ORCASECURITY_API_TOKEN='your-api-token-here'${NC}"
    echo ""
    exit 1
fi

if [[ -z "$ORCASECURITY_API_ENDPOINT" ]]; then
    echo -e "${YELLOW}⚠️  ORCASECURITY_API_ENDPOINT not set, using EU region default${NC}"
    export ORCASECURITY_API_ENDPOINT="https://app.eu.orcasecurity.io"
fi

# Set up development override
export TF_CLI_CONFIG_FILE=~/.terraform.d/terraformrc

echo -e "${GREEN}✅ Environment configured${NC}"
echo -e "   API Token: ${BLUE}${ORCASECURITY_API_TOKEN:0:10}...${NC}"
echo -e "   API Endpoint: ${BLUE}$ORCASECURITY_API_ENDPOINT${NC}"
echo -e "   Using local provider: ${BLUE}~/.terraform.d/plugins/commercetools/orcasecurity/1.0.0/darwin_arm64${NC}"
echo ""

# Show plan first
echo -e "${BLUE}📋 Showing Terraform plan...${NC}"
terraform plan
echo ""

# Ask for confirmation
read -p "$(echo -e ${YELLOW}'Do you want to apply these changes? (y/N): '${NC})" -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo -e "${BLUE}🚀 Applying configuration...${NC}"
    terraform apply -auto-approve
    
    echo ""
    echo -e "${GREEN}🎉 Successfully applied Orca Security configuration!${NC}"
    echo ""
    echo -e "${BLUE}📊 Created resources:${NC}"
    terraform output
    
    echo ""
    echo -e "${BLUE}💡 To make changes later:${NC}"
    echo -e "1. Edit main.tf"
    echo -e "2. Run: ${BLUE}./tf-apply.sh${NC}"
    echo ""
    echo -e "${BLUE}💡 To destroy resources:${NC}"
    echo -e "Run: ${BLUE}TF_CLI_CONFIG_FILE=~/.terraform.d/terraformrc terraform destroy${NC}"
    
else
    echo ""
    echo -e "${YELLOW}⏹  Apply cancelled by user${NC}"
    exit 0
fi