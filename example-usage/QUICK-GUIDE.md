# Quick Usage Guide: Environment Variables

Since your `main.tf` is already configured to use environment variables, here's how to use it:

## Step 1: Set Your Environment Variables

```bash
# Set your Orca Security API token (get this from Orca Dashboard → Settings → API Tokens)
export ORCASECURITY_API_TOKEN="your-actual-api-token-here"

# Set your API endpoint (optional, defaults to US region)
export ORCASECURITY_API_ENDPOINT="https://app.eu.orcasecurity.io"  # For EU region
# OR
export ORCASECURITY_API_ENDPOINT="https://app.orcasecurity.io"     # For US region
```

## Step 2: Initialize and Run Terraform

```bash
# Make sure you're in the example-usage directory
cd /Users/ignacioinigo/Dropbox/Mac/Documents/workspace/ct/terraform-provider-orcasecurity/example-usage

# Initialize Terraform (downloads providers, etc.)
terraform init

# See what will be created
terraform plan

# Create the resources
terraform apply
```

## Step 3: Manage Your Resources

```bash
# See what was created
terraform show

# Update resources (edit main.tf, then run)
terraform plan
terraform apply

# Destroy resources when done
terraform destroy
```

## Environment Variables vs terraform.tfvars

Your current `main.tf` is configured to automatically read:
- `ORCASECURITY_API_TOKEN` 
- `ORCASECURITY_API_ENDPOINT`

This is cleaner than using `terraform.tfvars` because:
✅ Credentials stay out of files
✅ Better for CI/CD pipelines  
✅ No risk of committing secrets
✅ Works across different environments

## Current Configuration

Your `main.tf` creates:
1. **Custom tag rule for security team** - Tags assets based on GitHub teams and cloud tags
2. **Discovery view for security team** - Shows source code vulnerabilities for the security team using RiskFindings
3. **Custom tag rule for frontend team** - Tags assets based on GitHub organization
4. **Discovery view for frontend team** - Shows vulnerabilities for the frontend organization

This replaces your Python scripts with proper Terraform state management!