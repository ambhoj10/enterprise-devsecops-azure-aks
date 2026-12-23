# Enterprise DevSecOps Platform on Azure

A hands-on, evidence-driven Azure DevSecOps reference project designed to prepare for **Lead DevOps / Lead DevSecOps Engineer** responsibilities. The goal is to demonstrate infrastructure automation, delivery, security boundaries, application operations, governance and incident/recovery exercises—not to maximize tool count.

## Start here

1. **[Architecture & Operations Handbook](docs/architecture-operations-handbook.md)** — complete HLD, LLD, Azure resource catalogue, pipeline flows, Kubernetes request flow, identity/security boundaries, ADRs, runbooks and evidence index.
2. **[DevSecOps Implementation Guide](docs/devsecops-guide.md)** — step-by-step implementation history, validation, current roadmap and recorded decisions.
3. **[DevSecOps Interview Guide](docs/devsecops-interview-guide.md)** — Lead-level interview Q&A, truthful project narrative, troubleshooting and trade-offs.
4. [Environment Strategy ADR](docs/adr/001-environment-strategy.md) and [Terraform Security Exceptions](docs/security/terraform-security-exceptions.md).

## Current Dev platform

| Area | Actual implementation |
|---|---|
| Source | GitHub feature branches, pull requests and \`main\` |
| CI/CD | Azure DevOps YAML, WIF service connections, hosted agents, approval environments |
| IaC | Terraform with Azure Blob remote state and reusable modules |
| Azure | Dev VNet, restricted-public AKS, ACR, Key Vault, identities, static public ingress IP |
| Workloads | Python FastAPI backend; Node.js/Vite React frontend served by Nginx; PostgreSQL 16 |
| Orchestration | AKS, Helm, Kubernetes Deployments, StatefulSet, Services, PVC and Sealed Secrets |
| Ingress | AKS-managed Istio Gateway API, public HTTPS and path-based HTTPRoute |
| Validation | Ruff/Pytest, frontend lint/build, Trivy vulnerability reports and Terraform IaC reports |
| Monitoring | **Paused**. Azure Monitor/Container Insights was removed via approved Terraform; Prometheus/Grafana not deployed |
| Security enforcement | Scanning exists but Trivy currently reports rather than blocks; gate work is planned |

**Status as of 23 December 2026:** Dev infrastructure and application were deployed and verified in prior runs; AKS is now stopped to reduce costs. Prod is not deployed. Security-gate enforcement, rollback drills, comprehensive hardening and operational evidence consolidation are next. Do not describe this lab as a production-certified platform.

## Repository layout

- \`app/backend/\` — FastAPI, tests and Dockerfile.
- \`app/frontend/\` — React/Vite, Nginx and Dockerfile.
- \`terraform/bootstrap/\` — remote-state foundation and Azure budget.
- \`terraform/environments/dev/\` — Dev resource composition, RBAC and gateway setup.
- \`terraform/modules/\` — networking, AKS, ACR and Key Vault.
- \`pipelines/\` — Terraform, CI, platform CD and application CD.
- \`helm/\` — backend, frontend, database and Sealed Secrets configuration.
- \`kubernetes/gateway/\` — Gateway API / TLS resources.
- \`docs/\` — implementation, interview, architecture, ADR and exception records.

**Implementation policy:** GitHub PR → merge → local \`main\` sync; Terraform changes only through approved Azure DevOps WIF workflows; no unnecessary manual infrastructure changes. Monitoring stays on hold unless explicitly reprioritized.
