#!/bin/bash

# Production Release Script for Enhanced Orca Security Provider

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Production Release Guide for Enhanced Provider${NC}"
echo ""

echo -e "${YELLOW}Current options for production distribution:${NC}"
echo ""

echo -e "${GREEN}Option 1: GitHub Releases (Recommended)${NC}"
echo -e "1. Fork the original commercetools/terraform-provider-orcasecurity"
echo -e "2. Create a new branch with your enhancements"
echo -e "3. Tag a release: ${BLUE}git tag v1.1.0-enhanced${NC}"
echo -e "4. Push: ${BLUE}git push origin v1.1.0-enhanced${NC}"
echo -e "5. GitHub Actions will automatically build and release"
echo ""
echo -e "Then teams can use:"
echo -e "${BLUE}terraform {${NC}"
echo -e "${BLUE}  required_providers {${NC}"
echo -e "${BLUE}    orcasecurity = {${NC}"
echo -e "${BLUE}      source  = \"your-github-org/terraform-provider-orcasecurity\"${NC}"
echo -e "${BLUE}      version = \"~> 1.1.0\"${NC}"
echo -e "${BLUE}    }${NC}"
echo -e "${BLUE}  }${NC}"
echo -e "${BLUE}}${NC}"
echo ""

echo -e "${GREEN}Option 2: Terraform Cloud Private Registry${NC}"
echo -e "1. Build provider with: ${BLUE}go build -o terraform-provider-orcasecurity${NC}"
echo -e "2. Create GPG key and sign the provider"
echo -e "3. Upload to your organization's Terraform Cloud private registry"
echo -e "4. Use with namespace: ${BLUE}your-org/orcasecurity${NC}"
echo ""

echo -e "${GREEN}Option 3: Internal Git Repository${NC}"
echo -e "1. Create internal fork in your company's GitLab/GitHub"
echo -e "2. Set up CI/CD to build releases"
echo -e "3. Teams clone and build locally, or use internal registry"
echo ""

echo -e "${YELLOW}Quick Start - Create Your Own Release:${NC}"
echo ""
echo -e "1. Create a fork/branch:"
echo -e "   ${BLUE}git checkout -b enhanced-riskfindings${NC}"
echo -e "   ${BLUE}git add .${NC}"
echo -e "   ${BLUE}git commit -m 'Add RiskFindings support to discovery views'${NC}"
echo ""
echo -e "2. Tag for release:"
echo -e "   ${BLUE}git tag v1.1.0-enhanced${NC}"
echo -e "   ${BLUE}git push origin enhanced-riskfindings${NC}"
echo -e "   ${BLUE}git push origin v1.1.0-enhanced${NC}"
echo ""
echo -e "3. GitHub will automatically build releases for all platforms"
echo ""

echo -e "${GREEN}✨ Your enhanced provider will then be available as:${NC}"
echo -e "• Binary downloads from GitHub Releases"
echo -e "• Terraform registry via GitHub"
echo -e "• Docker images (if configured)"
echo ""

echo -e "${YELLOW}💡 Benefits of proper distribution:${NC}"
echo -e "• ✅ No development overrides needed"
echo -e "• ✅ Versioned releases"
echo -e "• ✅ Multi-platform binaries"
echo -e "• ✅ Terraform registry integration"
echo -e "• ✅ Team collaboration"
echo -e "• ✅ CI/CD integration"
echo ""

echo -e "${BLUE}🎯 The repository already has:${NC}"
echo -e "• ✅ GoReleaser configuration"
echo -e "• ✅ GitHub Actions workflow"
echo -e "• ✅ GPG signing setup"
echo -e "• ✅ Multi-platform builds"
echo ""

echo -e "${GREEN}Ready to release! Just tag and push! 🚀${NC}"