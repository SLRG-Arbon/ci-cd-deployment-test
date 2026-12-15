# SLRG Sektion Arbon — Web Service & Cloud Deployment Pipeline

Production containerized web application and automated Azure deployment infrastructure maintained by **SLRG Sektion Arbon** (Schweizerische Lebensrettungs-Gesellschaft — Sektion Arbon).

- **Live Endpoint:** [https://ci-cd-antigravity.slrg-arbon.ch](https://ci-cd-antigravity.slrg-arbon.ch)
- **Organization:** [SLRG Sektion Arbon](https://www.slrg-arbon.ch) (Arbon, Switzerland)
- **Hosting Region:** Azure Switzerland North (`switzerlandnorth`)

---

## Overview

This repository manages the container build, infrastructure-as-code definitions, and continuous delivery workflows for SLRG Sektion Arbon's Azure-hosted web service. All infrastructure is provisioned declaratively via Azure Bicep and deployed automatically through passwordless GitHub Actions workflows.

## Architecture

### Application Runtime
- **Web Server:** Non-root `nginxinc/nginx-unprivileged:1.27-alpine` serving static HTML/CSS assets on port `8080`.
- **Health Monitoring:** Built-in `/health` endpoint used for container readiness checks and post-deployment verification.

### Azure Infrastructure (`infra/main.bicep`)
- **Resource Group:** `rg-ci-cd-antigravity-prod` (`switzerlandnorth`)
- **Container Registry:** Azure Container Registry (Basic tier, private access, admin user disabled)
- **Identity & Access:** User-Assigned Managed Identity scoped with `AcrPull` permissions
- **Compute & Logging:** Azure Container Apps Environment (Consumption plan with scale-to-zero) integrated with Log Analytics
- **Container App & TLS:** `ca-ci-cd-antigravity-prod` exposed over HTTPS with an Azure Managed TLS certificate

## CI/CD Workflows (`.github/workflows/`)

- **Continuous Integration (`ci.yml`):** Triggered on pull requests and pushes to `main`. Builds the production Docker image, runs automated smoke tests against `/` and `/health`, and validates `infra/main.bicep`.
- **Continuous Deployment (`deploy.yml`):** Triggered on merges to `main`. Authenticates to Azure using keyless OpenID Connect (OIDC), pushes the tagged image to Azure Container Registry, rolls out a new Azure Container App revision, and verifies live endpoint availability.

## Governance & Branch Protection (`main`)

- Direct pushes, force pushes, and branch deletions are blocked.
- All changes require a Pull Request with a passing `build-and-test` CI check and at least 1 approving review (repository administrator bypass enabled for emergency maintenance).

## Local Development

Build and run the container locally to verify changes before opening a pull request:

```bash
docker build -t ci-cd-antigravity:local --build-arg BUILD_SHA=local --build-arg BUILD_TIME=dev .
docker run --rm -p 8080:8080 ci-cd-antigravity:local
