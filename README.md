# SLRG Arbon — CI/CD Deployment Test

Containerized "Hello World" web application hosted on **Azure Container Apps** (Switzerland North) with automatic GitHub Actions CI/CD and HTTPS via `https://ci-cd-antigravity.slrg-arbon.ch`.

## Architecture

- **Web App**: Static HTML/CSS served by non-root `nginxinc/nginx-unprivileged:1.27-alpine` on port `8080` (with `/health` endpoint).
- **Azure Infrastructure** (`infra/main.bicep`):
  - Resource Group: `rg-ci-cd-antigravity-prod` (`switzerlandnorth`)
  - Azure Container Registry (Basic, private, admin user disabled)
  - User-Assigned Managed Identity with `AcrPull`
  - Azure Container Apps Environment (Consumption, scale-to-zero) + Log Analytics
  - Azure Container App (`ca-ci-cd-antigravity-prod`) with free Azure Managed TLS certificate
- **CI/CD** (`.github/workflows/`):
  - `ci.yml`: Runs on Pull Requests and pushes to `main` — builds the Docker image, smoke tests `/health` and `/`, and validates `infra/main.bicep`.
  - `deploy.yml`: Runs on pushes/merges to `main` — logs into Azure via keyless OIDC, pushes the image to ACR, updates the Azure Container App revision, and verifies the live endpoint.
- **Branch Protection (`main`)**:
  - Direct pushes, force pushes, and deletions blocked.
  - Pull Request required with passing `build-and-test` CI check and 1 approving review (Repository Admin bypass enabled).

## Local Development

```powershell
docker build -t ci-cd-antigravity:local --build-arg BUILD_SHA=local --build-arg BUILD_TIME=dev .
docker run --rm -p 8080:8080 ci-cd-antigravity:local
```

Then open http://localhost:8080 (or check http://localhost:8080/health).
