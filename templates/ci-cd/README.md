# CI/CD Configurations

This directory contains CI/CD pipeline templates for different platforms.
Copy the appropriate file to your project root and adjust as needed.

## Available Templates

| File | Platform | Use Case |
|------|----------|----------|
| `github-actions.yml` | GitHub Actions | GitHub-hosted repositories |
| `gitlab-ci.yml` | GitLab CI/CD | GitLab-hosted repositories |

## What These Pipelines Do

1. **Package Integrity Check** — Validates all files match their hashes in `PACKAGE_HASHES.json`
2. **Bilingual Sync Check** — Ensures all `.zh-CN.md` files have EN counterparts and structure matches
3. **Link Validity Check** — Validates internal Markdown links are not broken
4. **Takeover Readiness Check** — Runs a full takeover readiness assessment
5. **Takeover Pack Generation** — Generates the takeover pack as a CI artifact

## Quick Start

### GitHub Actions
```bash
cp templates/ci-cd/github-actions.yml .github/workflows/sop-checks.yml
```

### GitLab CI
```bash
cp templates/ci-cd/gitlab-ci.yml .gitlab-ci.yml
```
