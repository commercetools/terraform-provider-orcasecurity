#!/bin/bash

# Quick start script for using the enhanced Orca Security Terraform provider with environment variables

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Quick Start with Environment Variables${NC}"
echo ""

# Check if environment variables are set
if [[ -z "$ORCASECURITY_API_TOKEN" ]]; then
    echo -e "${YELLOW}⚠️  ORCASECURITY_API_TOKEN is not set${NC}"
    echo ""
    echo "Please set your Orca Security API token:"
    echo -e "${BLUE}export ORCASECURITY_API_TOKEN='your-api-token-here'${NC}"
    echo ""
    echo "Get your token from: Orca Security Dashboard → Settings → API Tokens"
    echo ""
    exit 1
fi

if [[ -z "$ORCASECURITY_API_ENDPOINT" ]]; then
    echo -e "${YELLOW}⚠️  ORCASECURITY_API_ENDPOINT is not set, using default (EU region)${NC}"
    export ORCASECURITY_API_ENDPOINT="https://app.eu.orcasecurity.io"
    echo -e "Using: ${BLUE}$ORCASECURITY_API_ENDPOINT${NC}"
    echo ""
    echo "💡 To use a different region, set:"
    echo "   US: export ORCASECURITY_API_ENDPOINT='https://app.orcasecurity.io'"
    echo "   EU: export ORCASECURITY_API_ENDPOINT='https://app.eu.orcasecurity.io'"
    echo "   Custom: export ORCASECURITY_API_ENDPOINT='https://your-domain.com'"
    echo ""
fi

echo -e "${GREEN}✅ Environment variables configured:${NC}"
echo -e "   API Token: ${BLUE}${ORCASECURITY_API_TOKEN:0:10}...${NC}"
echo -e "   API Endpoint: ${BLUE}$ORCASECURITY_API_ENDPOINT${NC}"
echo ""

# Check if we're in the example-usage directory, if not navigate to it
if [[ ! -f "main.tf" ]]; then
    if [[ -d "example-usage" ]]; then
        echo -e "${BLUE}📁 Navigating to example-usage directory...${NC}"
        cd example-usage
    else
        echo -e "${RED}❌ Cannot find example-usage directory${NC}"
        exit 1
    fi
fi

# Check if main.tf already uses environment variables
if grep -q "No need to specify api_token and api_endpoint when using env vars" main.tf 2>/dev/null; then
    echo -e "${GREEN}✅ main.tf is already configured for environment variables${NC}"
else
    # Check if we have the environment variables template
    if [[ -f "../main-env-vars.tf" ]]; then
        echo -e "${BLUE}📋 Configuring for environment variables...${NC}"
        cp ../main-env-vars.tf main.tf
    elif [[ -f "main-env-vars.tf" ]]; then
        echo -e "${BLUE}📋 Configuring for environment variables...${NC}"
        cp main-env-vars.tf main.tf
    else
        echo -e "${YELLOW}⚠️  main.tf seems to use terraform.tfvars format, but continuing anyway...${NC}"
    fi
fi

# Initialize Terraform
echo -e "${BLUE}🔧 Setting up Terraform for local development...${NC}"

# Set up development override configuration if not exists
if [[ ! -f ~/.terraform.d/terraformrc ]]; then
    echo -e "${BLUE}📋 Creating development override configuration...${NC}"
    mkdir -p ~/.terraform.d
    cat > ~/.terraform.d/terraformrc << 'EOF'
provider_installation {
  dev_overrides {
    "commercetools/orcasecurity" = "/Users/ignacioinigo/.terraform.d/plugins/commercetools/orcasecurity/1.0.0/darwin_arm64"
  }

  # For all other providers, use the registry
  direct {}
}
EOF
fi

# Set Terraform to use our configuration
export TF_CLI_CONFIG_FILE=~/.terraform.d/terraformrc

echo -e "${GREEN}✅ Development override configured${NC}"
echo ""

# Clean any existing terraform state that might cause issues
echo -e "${BLUE}🔧 Preparing clean Terraform environment...${NC}"
if [[ -d ".terraform" ]]; then
    echo -e "${YELLOW}   Removing existing .terraform directory...${NC}"
    rm -rf .terraform
fi

# For dev overrides, Terraform will handle provider resolution automatically
# We just need to make sure the terraformrc is loaded
echo -e "${GREEN}✅ Ready to use local development provider${NC}"
echo ""

# Show the plan (this will automatically set up the working directory)
echo -e "${BLUE}📋 Showing Terraform plan...${NC}"
terraform plan

echo ""
echo -e "${YELLOW}💡 Next steps:${NC}"
echo -e "1. Review the plan above"
echo -e "2. If it looks good, run: ${BLUE}TF_CLI_CONFIG_FILE=~/.terraform.d/terraformrc terraform apply${NC}"
echo -e "3. To destroy resources later: ${BLUE}TF_CLI_CONFIG_FILE=~/.terraform.d/terraformrc terraform destroy${NC}"
echo ""
echo -e "${GREEN}🎉 Ready to deploy your Orca Security configuration!${NC}"
echo ""
echo -e "${BLUE}📝 What will be created:${NC}"
echo -e "• Custom tag rule for security team (GitHub teams + cloud tags + K8s labels)"
echo -e "• Custom tag rule for frontend team (GitHub organization)"  
echo -e "• Discovery view for security team source code vulnerabilities (with RiskFindings)"
echo -e "• Discovery view for frontend team source code vulnerabilities (with RiskFindings)"