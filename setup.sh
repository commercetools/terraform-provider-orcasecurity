#!/bin/bash

# Setup script for using the enhanced Orca Security Terraform provider locally

set -e

echo "🚀 Setting up enhanced Orca Security Terraform Provider..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if we're in the right directory
if [[ ! -f "main.go" ]]; then
    echo -e "${RED}❌ Error: Please run this script from the terraform-provider-orcasecurity root directory${NC}"
    exit 1
fi

# Build the provider
echo -e "${BLUE}📦 Building the provider...${NC}"
go build -o terraform-provider-orcasecurity

if [[ $? -ne 0 ]]; then
    echo -e "${RED}❌ Build failed${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Provider built successfully${NC}"

# Get the current version and architecture
VERSION="1.0.0"
OS_ARCH=$(go env GOOS)_$(go env GOARCH)

# Create the local provider directory structure
PROVIDER_DIR="$HOME/.terraform.d/plugins/commercetools/orcasecurity/$VERSION/$OS_ARCH"
echo -e "${BLUE}📁 Creating provider directory: $PROVIDER_DIR${NC}"
mkdir -p "$PROVIDER_DIR"

# Copy the built provider to the local provider directory
echo -e "${BLUE}📋 Installing provider locally...${NC}"
cp terraform-provider-orcasecurity "$PROVIDER_DIR/"

echo -e "${GREEN}✅ Provider installed locally${NC}"

# Create the example usage directory if it doesn't exist
if [[ ! -d "example-usage" ]]; then
    echo -e "${BLUE}📁 Creating example-usage directory...${NC}"
    mkdir -p example-usage
fi

echo ""
echo -e "${GREEN}🎉 Setup complete! ${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo -e "1. ${BLUE}cd example-usage${NC}"
echo -e "2. ${BLUE}cp terraform.tfvars.example terraform.tfvars${NC}"
echo -e "3. Edit ${BLUE}terraform.tfvars${NC} with your Orca API credentials"
echo -e "4. ${BLUE}terraform init${NC}"
echo -e "5. ${BLUE}terraform plan${NC}"
echo -e "6. ${BLUE}terraform apply${NC}"
echo ""
echo -e "${YELLOW}💡 Tips:${NC}"
echo -e "• Get your API token from: Orca Security Dashboard → Settings → API Tokens"
echo -e "• Use the correct API endpoint for your region (EU/US/Custom)"
echo -e "• Check the main.tf file for example configurations"
echo ""
echo -e "${GREEN}🔗 Your enhanced provider now supports:${NC}"
echo -e "• ✅ Custom Tags (orcasecurity_custom_tags) - replaces your Python business units script"
echo -e "• ✅ Discovery Views with RiskFindings support - replaces your Python discovery views script"
echo -e "• ✅ GitHub team and organization filtering"
echo -e "• ✅ Complex rule structures with AND/OR logic"
echo ""