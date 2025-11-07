# Release and Distribution Guide

## 🏢 Publishing Your Enhanced Provider

### Option 1: GitHub Releases (Recommended)

1. **Create a release workflow** in your fork:

```yaml
# .github/workflows/release.yml
name: release
on:
  push:
    tags:
      - 'v*'

permissions:
  contents: write

jobs:
  goreleaser:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - uses: actions/setup-go@v5
        with:
          go-version-file: 'go.mod'
      - uses: goreleaser/goreleaser-action@v5
        with:
          distribution: goreleaser
          version: latest
          args: release --clean
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

2. **Configure goreleaser**:

```yaml
# .goreleaser.yaml
version: 1

before:
  hooks:
    - go mod tidy

builds:
  - env:
      - CGO_ENABLED=0
    mod_timestamp: '{{ .CommitTimestamp }}'
    flags:
      - -trimpath
    ldflags:
      - '-s -w -X main.version={{.Version}} -X main.commit={{.Commit}}'
    goos:
      - freebsd
      - windows
      - linux
      - darwin
    goarch:
      - amd64
      - '386'
      - arm
      - arm64
    ignore:
      - goos: darwin
        goarch: '386'
    binary: '{{ .ProjectName }}_v{{ .Version }}'

archives:
  - format: zip
    name_template: '{{ .ProjectName }}_{{ .Version }}_{{ .Os }}_{{ .Arch }}'

checksum:
  extra_files:
    - glob: 'terraform-registry-manifest.json'
      name_template: '{{ .ProjectName }}_{{ .Version }}_manifest.json'
  name_template: '{{ .ProjectName }}_{{ .Version }}_SHA256SUMS'
  algorithm: sha256

signs:
  - artifacts: checksum
    args:
      - "--batch"
      - "--local-user"
      - "{{ .Env.GPG_FINGERPRINT }}" # set this environment variable for your signing key
      - "--output"
      - "${signature}"
      - "--detach-sign"
      - "${artifact}"

release:
  extra_files:
    - glob: 'terraform-registry-manifest.json'
      name_template: '{{ .ProjectName }}_{{ .Version }}_manifest.json'
```

3. **Update terraform-registry-manifest.json**:

```json
{
  "version": 1,
  "metadata": {
    "protocol_versions": ["6.0"]
  }
}
```

### Option 2: Terraform Cloud/Enterprise Private Registry

Upload to your organization's private registry:

1. Build and sign the provider
2. Upload to Terraform Cloud private registry
3. Use in configurations:

```hcl
terraform {
  required_providers {
    orcasecurity = {
      source  = "your-org/orcasecurity"
      version = "~> 1.1.0"
    }
  }
}
```

### Option 3: Internal Distribution

For internal teams, distribute via:
- Internal artifact repository (Nexus, Artifactory)
- Internal GitHub/GitLab releases
- Container registry with provider binaries

## 🏗️ Production Configuration

Replace development overrides with proper provider configuration:

```hcl
# main.tf
terraform {
  required_providers {
    orcasecurity = {
      source  = "your-github-org/orcasecurity" 
      version = "~> 1.1.0"  # Your enhanced version
    }
  }
}

provider "orcasecurity" {
  api_token    = var.orcasecurity_api_token     # Or from env vars
  api_endpoint = var.orcasecurity_api_endpoint
}
```

## 🔄 Migration Steps

1. **Tag a release** with your enhancements:
   ```bash
   git tag v1.1.0-enhanced
   git push origin v1.1.0-enhanced
   ```

2. **Set up GitHub Actions** for automated releases

3. **Update team configurations** to use the new source

4. **Remove development overrides** from terraformrc

## 📦 Versioning Strategy

- `v1.0.x` - Original provider versions
- `v1.1.x` - Your enhanced versions with RiskFindings
- `v1.2.x` - Future enhancements

This ensures teams can choose enhanced vs original versions.