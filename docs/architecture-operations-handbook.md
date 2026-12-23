# Enterprise DevSecOps on Azure — Architecture & Operations Handbook

**Version:** 1.0 | **Baseline:** 23 December 2026 | **Scope:** implemented Dev lab | **Audience:** Lead DevOps / Lead DevSecOps engineers

> **Source-of-truth rule:** This handbook describes the **deployed/intended Dev architecture from committed code** and the operator's latest observed evidence. A repo file proves *configured behavior*, not that every future run will succeed. Items explicitly marked **planned**, **paused**, **historical**, or **needs validation** must not be represented as completed. AKS was stopped to save cost after the last successful workload checks. This is a personal engineering lab, **not** evidence of production ownership at an employer.

**Companion documents**
- [Implementation Guide](devsecops-guide.md): historical implementation, commands, validation and change log; new implementation steps belong here.
- [Interview Guide](devsecops-interview-guide.md): question/answer explanations, scenarios, trade-offs and interview narratives.
- [Environment Strategy ADR](adr/001-environment-strategy.md) and [Security Exceptions](security/terraform-security-exceptions.md).

## 0. How to navigate this handbook

| Need | Read |
|---|---|
| Explain the project in 2 minutes | §1 and §2 |
| Draw all Azure components and trust boundaries | §2–§4 |
| Trace Terraform deployment | §5 |
| Trace GitHub change to live AKS Pod | §6–§7 |
| Understand HTTPS, Service and database paths | §8 |
| Explain security controls and gaps | §9 |
| Operate safely / troubleshoot / rollback | §10 |
| Explain why designs were chosen | §11 Architecture Decisions |
| Find source files and proof | §12 Evidence Catalogue |
| Know next Lead-level exercises | §13 |

## 1. Executive overview

**Business scenario:** Build a small, realistically delivered ReleaseGuard web application so an engineering lead can demonstrate source-control governance, reliable CI/CD, Infrastructure as Code, container supply chain, Kubernetes deployments, identities, approvals and incident handling. **The purpose is DevSecOps, not a large application.**

**Three distinct workflows**
1. **Provisioning:** GitHub Terraform → Azure DevOps manual plan → WIF → Azure Storage state → environment approval → apply saved plan → Azure resources.
2. **Software delivery:** GitHub PR/merge → backend or frontend CI tests and Docker build → Trivy vulnerability report → ACR on main → independent manual and approved AKS CD via Helm.
3. **Runtime traffic:** client HTTPS → reserved public IP on AKS-managed Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → ClusterIP frontend or backend → PostgreSQL via ClusterIP and managed-disk PVC.

**Current boundaries:** Dev in Central India only; Prod is a design placeholder. One non-HA AKS system node. The Azure Monitor Workspace, DCR/DCRA and Container Insights add-on were removed via Terraform PR [#59](https://github.com/ambhoj10/enterprise-devsecops-azure-aks/pull/59), then checked absent. Prometheus, Grafana and Alertmanager are **not installed**; monitoring implementation is **paused**. Trivy scans report findings but currently do not fail builds for vulnerabilities.

## 2. High-Level Design (HLD)

### HLD-A — Provisioning, delivery and data plane

\`\`\`mermaid
flowchart TB
  Dev["Developer"] --> GitHub["GitHub: source / IaC / pipelines / charts"]
  GitHub --> CI["Azure DevOps: CI on PR/main"]
  GitHub --> IaC["Azure DevOps: manual Terraform plan/apply"]
  GitHub --> CD["Azure DevOps: manual platform/app CD"]
  CI -->|"WIF / image push from main"| ACR["ACR: versioned backend/frontend images"]
  IaC -->|"WIF / saved plan / approval"| Azure["Azure Dev Resource Group"]
  IaC <--> State["Azure Storage: bootstrap and Dev Terraform state"]
  CD -->|"WIF / AKS Run Command / approval"| AKS["AKS cluster"]
  ACR -->|"kubelet AcrPull"| AKS
  Azure --> VNet["VNet + subnet + NSG"]
  Azure --> KV["Key Vault + identities"]
  Azure --> AKS
  Client["User browser"] -->|"HTTPS"| PIP["Reserved public IP + AKS Standard LB"]
  PIP --> Istio["Managed Istio Gateway :443"]
  Istio -->|"HTTPRoute /"| FE["Frontend ClusterIP :8080 — Nginx / React"]
  Istio -->|"HTTPRoute /api, rewrite prefix"| API["Backend ClusterIP :8000 — FastAPI"]
  API -->|"TCP 5432"| PG["PostgreSQL StatefulSet / PVC 5Gi"]
\`\`\`

**Explanation:** The Azure management plane (Terraform/CI/CD) and runtime request/data plane are separate. GitHub does not directly provision infrastructure. The Terraform pipeline is different from the Helm application deployment pipelines. Application services do not each need a public Load Balancer.

### HLD-B — Trust boundaries

\`\`\`mermaid
flowchart LR
  Internet["Untrusted Internet"] -->|"443 only"| GW["Public ingress: LB + Istio TLS"]
  GW -->|"Gateway API"| NS["releaseguard namespace"]
  ADO["Azure DevOps OIDC identity"] -->|"Azure RBAC"| Azure["Azure management APIs"]
  Azure -->|"AKS Run Command"| Cluster["AKS control/operations"]
  Kubelet["AKS kubelet identity"] -->|"AcrPull"| Registry["ACR"]
  SA["Gateway TLS Kubernetes ServiceAccount"] -->|"Federated identity"| KV["Azure Key Vault"]
  Sealed["Encrypted SealedSecret in Git"] --> Controller["Sealed Secrets Controller"] --> Secret["Kubernetes Secret"]
  Secret --> PG["PostgreSQL / Backend Pods"]
\`\`\`

Secrets and release authority cross different trust boundaries: CI's Azure service principal is **not** the kubelet identity; Kubernetes TLS Workload Identity is **not** the database's Sealed Secret.

## 3. Low-Level Design — Azure resource catalogue

### 3.1 Bootstrap and state

| Component | Actual Dev design | Source |
|---|---|---|
| Bootstrap RG | \`rg-devsecops-tfstate-ci\` | \`terraform/bootstrap/main.tf\` |
| Storage account | \`stdevsecopstfstate1234\`; Standard ZRS | \`terraform/bootstrap/main.tf\` |
| Backend authentication | Microsoft Entra / Azure AD, not storage access keys | \`terraform/bootstrap/backend.tf\` |
| Bootstrap state | container \`bootstrap\`, key \`bootstrap.tfstate\` | \`terraform/bootstrap/backend.tf\` |
| Dev state | container \`dev\`, key \`dev.tfstate\` | \`terraform/environments/dev/backend.tf\` |
| State protection | blob versioning, delete retention, CanNotDelete resource lock, \`prevent_destroy\` on storage | \`terraform/bootstrap/main.tf\` |
| Budget | subscription budget and 50/75/90/100% alert thresholds; **not** a spend cap | \`terraform/bootstrap/main.tf\` |

A future Prod state container is part of the design; no Prod AKS or workload is deployed. State network endpoint is currently public with RBAC/authentication controls; treat network hardening as an outstanding exception.

### 3.2 Dev resource group, network, AKS and registry

| Resource | Configuration | Authoritative path |
|---|---|---|
| Dev RG | \`rg-devsecops-dev-ci\`, Central India | \`terraform/environments/dev/main.tf\` |
| VNet | \`vnet-devsecops-dev-ci\`, \`10.10.0.0/16\` | \`terraform/modules/networking/main.tf\` |
| AKS subnet | \`snet-aks-dev-ci\`, \`10.10.1.0/24\` | same |
| NSG | \`nsg-aks-dev-ci\`; public HTTPS inbound rule on port 443 | same |
| AKS | \`aks-devsecops-dev-ci\`, Kubernetes 1.36.6, SKU Free | \`terraform/modules/aks/main.tf\` |
| Node pool | \`system\`, 1 × \`Standard_D4s_v3\`, 64 GiB OS disk, no node public IP, no autoscale | same |
| AKS pod/network | Azure CNI Overlay, Cilium, Pod \`10.100.0.0/16\`, Service \`10.200.0.0/16\`, DNS \`10.200.0.10\` | same |
| AKS API | Public but restricted to approved IPv4 CIDRs; **not** a private cluster | same + Dev \`main.tf\` |
| Container registry | \`acrdevsecopsdevci.azurecr.io\`, Basic, admin user disabled; public endpoint with RBAC | \`terraform/modules/acr/main.tf\` |
| Key Vault | \`kv-devsecops-dev-ci\`, Standard, RBAC-enabled; deny-by-default IP firewall | \`terraform/modules/keyvault/main.tf\` |
| Ingress public IP | \`pip-releaseguard-dev-ingress\`, static Standard IP, DNS label \`releaseguard-devsecops\` | \`terraform/environments/dev/public-ingress.tf\` |

**Operational nuance:** \`AKS_AUTHORIZED_IP_RANGES\` from Azure DevOps variable group \`vg-terraform-dev-common\` becomes \`TF_VAR_aks_authorized_ip_ranges\` in \`pipelines/terraform.yml\`. It controls **AKS API access** through \`module.aks\`. The separate literal \`allowed_ip_ranges\` in \`module.keyvault\` controls **Key Vault firewall access**, not the AKS API. Local plans may differ if local variables are not identical to the CI variable group.

### 3.3 Identities and roles

| Identity / control | Reason and scope | Code |
|---|---|---|
| Azure DevOps WIF \`sc-azure-dev-wif\` | Azure CLI/Terraform and deployment authentication via token federation; no persistent service-principal secret in YAML | \`pipelines/terraform.yml\`, CD YAML |
| Bootstrap WIF \`sc-azure-bootstrap-wif\` | Bootstrap plan identity, separate from Dev service connection | \`pipelines/bootstrap.yml\` |
| AKS control-plane UAMI \`id-aks-devsecops-dev-ci\` | Subnet-scoped Network Contributor; public IP attachment RBAC also granted | \`aks-identity.tf\`, \`public-ingress.tf\` |
| AKS kubelet identity | Scoped \`AcrPull\` on Dev ACR | \`acr-rbac.tf\` |
| Platform CD principal | \`Azure Kubernetes Service RBAC Cluster Admin\` at AKS scope; **broad Dev permission to review** | \`aks-platform-rbac.tf\` |
| Gateway TLS UAMI \`id-releaseguard-dev-gateway-tls\` | Federated with \`releaseguard/releaseguard-gateway-tls\` ServiceAccount; Key Vault Secrets User | \`aks-gateway-tls-identity.tf\`, \`aks-gateway-keyvault-rbac.tf\` |
| AKS users | Entra authentication and Azure RBAC, local accounts disabled | \`terraform/modules/aks/main.tf\` |

**AzureRM/AzAPI split:** AzureRM owns the AKS cluster resource; AzAPI configures preview Application Routing / Istio Gateway API. \`ignore_changes = [web_app_routing]\` prevents AzureRM from reverting separately managed routing configuration. Read \`aks-gateway-api.tf\` before modifying it.

## 4. Low-Level Design — Kubernetes and traffic

### 4.1 Namespace, workload and Service matrix

| Component | Kubernetes workload | Runtime image / deployment values | Connectivity |
|---|---|---|---|
| Frontend | Deployment \`releaseguard-ui-frontend\`, 1 replica | Vite-built React assets served by Nginx; ACR \`releaseguard-frontend\`; committed Dev default image tag \`89\` | \`ClusterIP :8080\`, health \`/nginx-health\` |
| Backend | Deployment \`releaseguard-api-backend\`, 1 replica | Python FastAPI and SQLAlchemy; ACR \`releaseguard-backend\`; committed Dev default image tag \`79\` | \`ClusterIP :8000\`, \`/health\` and \`/ready\` |
| Database | StatefulSet \`releaseguard-postgresql\`, 1 replica | \`postgres:16\`, database \`releaseguard\` | \`ClusterIP :5432\`, 5Gi \`managed-csi\` PVC |
| Sealed Secrets | Controller in \`kube-system\` | \`sealed-secrets/sealed-secrets\` chart pinned to \`2.22.0\` | Reconciles encrypted SealedSecret into Secret \`releaseguard-postgresql-auth\` |
| Gateway | AKS-managed Istio gateway Pods | \`GatewayClass approuting-istio\` | Public HTTPS :443, then ClusterIP targets |

**These image tags are values-file defaults, not proof of the images currently running.** The CD pipelines override image tags using a numeric CI build ID. The active revision must be inspected from the cluster or deployment history after starting AKS.

**Backend Pod security:** runs as non-root UID/GID 10001, seccomp RuntimeDefault, allowPrivilegeEscalation false, drops all capabilities. Backend resource requests 100m/128Mi, limits 500m/512Mi. Frontend requests 50m/64Mi, limits 250m/256Mi. PostgreSQL requests 100m/256Mi, limits 500m/1Gi. Validate actual policy coverage before claiming complete hardening.

**Probes:** backend \`/health\` only checks process responsiveness; \`/ready\` executes a database query and returns HTTP 503 when DB unavailable. Frontend Nginx \`/nginx-health\` reports its HTTP availability. PostgreSQL probes use \`pg_isready\`; a running Pod alone is not full application readiness.

### 4.2 Public ingress LLD

\`\`\`mermaid
sequenceDiagram
  participant Browser
  participant LB as AKS Standard Load Balancer
  participant Istio as Public Istio Gateway
  participant Route as HTTPRoute
  participant FE as Frontend Service :8080
  participant API as Backend Service :8000
  participant DB as PostgreSQL :5432
  Browser->>LB: HTTPS 443, aksapp.io hostname
  LB->>Istio: Forward to gateway
  Istio->>Istio: Terminate TLS from releaseguard-default-domain-tls
  Istio->>Route: Match hostname and path
  alt /api prefix
    Route->>API: Rewrite /api prefix to /
    API->>DB: SQL connection / query
    DB-->>API: Response
    API-->>Browser: HTTP response
  else /
    Route->>FE: Forward to frontend
    FE-->>Browser: Static SPA assets
  end
\`\`\`

Actual manifests: \`kubernetes/gateway/releaseguard-public-dev.yaml\` (Gateway), \`releaseguard-public-route-dev.yaml\` (HTTPRoute), \`releaseguard-default-domain-certificate.yaml\` (AKS-managed TLS request), \`releaseguard-tls-serviceaccount.yaml\` (federated ServiceAccount). The TLS hostname is fixed in the checked-in manifests; avoid assuming that changing the static public IP DNS label automatically changes that hostname.

The historical \`kubernetes/gateway/releaseguard-dev.yaml\` contains a former private Gateway. The platform pipeline has \`cleanup-private-gateway\` action for removing that former Gateway. **Do not describe a two-load-balancer public request chain.**

### 4.3 Application data and secret lifecycle

1. SealedSecret ciphertext is stored in Git under \`helm/postgresql/sealed-secrets/postgresql-aks-dev.yaml\`; the controller produces Kubernetes Secret \`releaseguard-postgresql-auth\`.
2. PostgreSQL StatefulSet reads its password via \`secretKeyRef\` and writes data to a dedicated PVC using \`managed-csi\`.
3. FastAPI reads its database configuration and password through its Deployment environment variables; its Service is private.
4. The Key Vault CSI add-on is enabled on AKS, and a separate gateway TLS identity exists. **Do not claim PostgreSQL credentials are currently fetched from Key Vault**; the manifest uses Sealed Secrets.
5. Backups, restoration testing, sealed-secret recovery and key lifecycle controls need further evidence.

## 5. Exact infrastructure CI/CD workflow

**Source:** [Terraform Dev pipeline](../pipelines/terraform.yml); [Bootstrap pipeline](../pipelines/bootstrap.yml).

\`\`\`mermaid
flowchart TD
  A["Terraform PR merged to main"] --> B["Manual Azure DevOps pipeline: action=plan/apply"]
  B --> C["Install pinned Terraform and Trivy"]
  C --> D["terraform fmt check + Trivy IaC report"]
  D --> E["WIF token + variable group"]
  E --> F["terraform init + validate + plan"]
  F --> G{"action=apply?"}
  G -->|No| H["Plan only: no Azure changes"]
  G -->|Yes| I["Save plan + publish artifact"]
  I --> J{"terraform-dev-apply environment approval"}
  J -->|Rejected| K["No apply"]
  J -->|Approved| L["Apply same saved plan"]
  L --> M["Terraform outputs / resource checks"]
\`\`\`

**Details:** Manual execution from \`main\`, hosted \`ubuntu-24.04\`, Terraform \`1.16.1\`; WIF \`sc-azure-dev-wif\`; variable group \`vg-terraform-dev-common\`; \`ARM_USE_OIDC=true\`, \`ARM_USE_AZUREAD=true\`. Azure DevOps saves plan artifact \`dev-tfplan\` and applies that artifact after approval. Trivy IaC uses \`--exit-code 0\`, so it reports rather than blocks. Approval confirms authorization; it is not proof that a plan is safe—inspect resource replacements, unexpected IP changes, destroy actions and secrets.

**Bootstrap distinction:** \`pipelines/bootstrap.yml\` is plan-only. Initial state foundation creation was performed in the earlier bootstrap phase; do not claim the current bootstrap pipeline applies resources automatically.

**Example verified change:** In PR #59, removing the monitoring module and \`oms_agent\` was followed by a Terraform pipeline apply; then CLI reported Container Insights disabled, workspace/DCR/DCRA absent and \`ama-logs\` Pods removed. This is evidence of successful infrastructure lifecycle management.

## 6. Exact software CI workflows

| Step | Backend CI \`releaseguard-backend-ci.yml\` | Frontend CI \`releaseguard-frontend-ci.yml\` |
|---|---|---|
| Source | GitHub changes to backend / pipeline | GitHub changes to frontend / pipeline |
| Build agent | Ubuntu 24.04 | Ubuntu 24.04 |
| Runtime | Python 3.13 | Node.js 26.x |
| Quality | Ruff, Pytest + published JUnit results | \`npm ci\`, \`npm run lint\`, \`npm run build\` |
| Container build | Backend Dockerfile; tag = Azure DevOps \`Build.BuildId\` | Frontend Dockerfile; same tag convention |
| Image security | Trivy image \`--scanners vuln --severity HIGH,CRITICAL --exit-code 0\` | Same reporting-only behavior |
| Publish | Only successful \`main\` non-PR builds push to ACR | Same |
| Artifact | \`acrdevsecopsdevci.azurecr.io/releaseguard-backend:<BuildId>\` | \`acrdevsecopsdevci.azurecr.io/releaseguard-frontend:<BuildId>\` |

The GitHub PR validation setup must also be checked in actual GitHub branch protection/Azure DevOps integration; YAML alone does not prove a required branch check is configured. The backend trigger pattern differs from frontend (\`app/backend/*\` versus \`app/frontend/**\`), which is a candidate for auditing nested-file change detection.

**Not yet implemented as enforceable gates:** demonstrated SAST, SCA dependency policies, dedicated secret scanning, SBOM quality gates, blocking image vulnerabilities, provenance signing and automatic remediation. Do not infer these from a README technology list.

## 7. Exact platform and application CD workflows

### 7.1 Platform CD
\`pipelines/aks-platform-cd.yml\` (manual on main, \`validate\` by default; \`deploy\` or \`cleanup-private-gateway\` explicitly selected).
- Validate pinned Sealed Secrets chart, AKS access, TLS ServiceAccount, managed default-domain certificate, public Gateway and HTTPRoute.
- After approval in \`aks-dev-platform\`, install/upgrade Sealed Secrets chart \`2.22.0\` in \`kube-system\`; apply ServiceAccount, certificate, public Gateway and route via **AKS Run Command**.
- Separate controlled cleanup stage removes a retired private Gateway. The repository retains its historical manifest.

### 7.2 Backend + PostgreSQL CD
\`pipelines/aks-app-cd.yml\` (manual \`validate\` or \`deploy\` from main, \`imageTag\` numeric).
- Helm lint + template PostgreSQL and backend; verify SealedSecret structure; check ACR image tag exists.
- After \`aks-dev-app\` environment approval, package Helm charts and execute \`az aks command invoke\`.
- Reconcile encrypted Secret, wait for Kubernetes Secret, \`helm upgrade --install releaseguard\` (PostgreSQL), then \`helm upgrade --install releaseguard-api\` (backend).
- Wait for StatefulSet/Deployment rollouts; print Pods, Services and PVC.
- **Existing script handles error exit and waits; an explicit automatic rollback policy is not established.**

### 7.3 Frontend CD
\`pipelines/aks-frontend-cd.yml\`: manual validate/deploy, \`imageTag\` numeric, verifies the ACR image, Helm lints and templates, uses approval environment \`aks-dev-app\`, then deploys frontend Helm release \`releaseguard-ui\`, waits for frontend rollout.

### 7.4 Why Run Command?
Microsoft-hosted agents connect to the Azure control-plane API with WIF, then invoke Kubernetes-side deployment through Azure's AKS Run Command. That avoids relying on the hosted agent's changing outbound IP as a directly authorized Kubernetes API client. It also introduces a privileged operational path that must be governed, approved and audited.

### 7.5 Release provenance and future enhancement
To trace a version, correlate **Git commit → CI Build ID → image tag in ACR → CD parameter → Helm release history → Pod image ID**. Tags are selected numerically, but deployment by verified immutable **digest** and signature attestation remains an improvement, not an implemented guarantee.

## 8. Runtime walkthrough: one user request

1. The browser resolves the configured managed \`aksapp.io\` application hostname.
2. HTTPS traffic reaches the **reserved static IP** associated with the AKS-managed Standard Load Balancer.
3. The managed Istio Gateway listens on 443 and terminates TLS with Secret \`releaseguard-default-domain-tls\`.
4. HTTPRoute matches the hostname, then path. \`/api\` is rewritten to \`/\` and forwarded to \`releaseguard-api-backend:8000\`; \`/\` is forwarded to \`releaseguard-ui-frontend:8080\`.
5. Frontend Nginx serves bundled React/Vite static content. Backend FastAPI serves its API; database-dependent readiness uses SQLAlchemy to run \`SELECT 1\` against PostgreSQL.
6. The backend accesses PostgreSQL through its ClusterIP Service at port 5432; data persists on the 5Gi PVC across normal Pod restarts.
7. The Gateway, frontend, backend and PostgreSQL run inside AKS; the database does not have a public endpoint.

**Boundary:** No claim of end-user authentication, a WAF, advanced API authorization or a full business domain feature until those are present and validated.

## 9. DevSecOps security model and remaining gaps

| Security concern | Implemented / present | Important boundary or gap |
|---|---|---|
| Source code | GitHub version history and PR workflow | Verify protected branch settings in GitHub; do not assume YAML enforces them |
| CI quality | Backend Ruff/Pytest; frontend lint/build | Demonstrate negative tests and required PR checks |
| Image vulnerabilities | Trivy HIGH/CRITICAL report in backend and frontend CI | \`--exit-code 0\` means **not a release blocker** |
| IaC misconfiguration | Trivy report in Terraform pipelines | Reporting mode, not enforcement |
| Azure service credentials | WIF service connections | Review exact Azure RBAC grants |
| AKS identity | Entra + Azure RBAC, local accounts disabled, OIDC | Platform CD has cluster-admin scope today |
| Registry | ACR admin disabled; kubelet \`AcrPull\` | ACR public endpoint is a Dev trade-off |
| Pod security | Non-root and restricted container settings in app charts | Validate policy enforcement and least privilege |
| Application secrets | Sealed Secrets ciphertext and Kubernetes Secret | Recovery/rotation and encryption key backup need testing |
| TLS | Managed certificate and Istio HTTPS Gateway | Confirm renewal state and expiry on live cluster |
| Network | Restricted Kubernetes API, NSG HTTPS, Cilium networking | Audit NetworkPolicy enforcement and Prod segmentation |
| Audit/observability | Local Pod/events and on-demand CLI | No persistent centralized monitoring currently; explicitly paused |
| Availability | One AKS worker node, one replica per app | No HA; backup and DR not validated |

**Risk rule:** Security hardening is the final comprehensive project phase, but targeted blocking security-gate exercises occur earlier because they are central to hands-on DevSecOps capability.

## 10. Operations and failure-response playbook

### 10.1 Cost mode / cluster lifecycle
AKS was explicitly **stopped** after successful verification. No monitoring setup should be deployed or AKS restarted simply to study the repository.

\`\`\`bash
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci \
  --query '{Name:name,Power:powerState.code,Provisioning:provisioningState}' -o table
\`\`\`

Start/stop only when a validation exercise requires it:
\`\`\`bash
az aks start -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci
az aks stop -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci
\`\`\`
Stopped AKS reduces node compute charges but not necessarily disk, static public IP, Load Balancer, ACR, state storage or other resource costs.

### 10.2 Read-only operational baseline (after an approved start)
\`\`\`bash
kubectl get nodes -o wide
kubectl top nodes
kubectl get pods -A
kubectl get deploy,statefulset,svc,pvc -n releaseguard
kubectl get gateway,httproute -n releaseguard
kubectl get events -n releaseguard --sort-by=.lastTimestamp
\`\`\`
Check status, workload readiness and endpoint response. Do not mistake a committed manifest or a Ready node for successful end-to-end business functionality.

### 10.3 Failure scenarios (run only in an isolated, deliberately approved Dev exercise)

| Symptom | Safe diagnosis | Typical root cause to test | Recovery check |
|---|---|---|---|
| \`ImagePullBackOff\` | \`kubectl describe pod\`, image URI/tag, ACR authorization | Missing tag or kubelet \`AcrPull\` | Correct image reference/permission, Pod Ready |
| \`CrashLoopBackOff\` | \`kubectl logs --previous\`, events, config and Secret reference | Process crash/missing env/dependency | Healthy restart count and liveness |
| Running but NotReady | Readiness endpoint, DB Service/DNS, \`kubectl describe\` | PostgreSQL unavailable | \`/ready\` succeeds and endpoints populated |
| Deployment stalled | \`kubectl rollout status\`, resources, scheduling, probes | Wrong tag/invalid rollout | Fixed rollout or documented rollback |
| DB Pending/PVC | \`kubectl describe pvc,pod\`, StorageClass | Provisioning / attach / capacity | PVC Bound and \`pg_isready\` success |
| Gateway 404/502 | Gateway + HTTPRoute status, hostname and route matches | Hostname mismatch, wrong path/backend or no Ready endpoints | Public HTTPS \`/\` and \`/api/health\` succeed |
| Terraform unwanted replacement | Inspect plan resource addresses and changes | Provider input drift or changed CIDRs | Reject approval and correct inputs |
| WIF / RBAC forbidden | Pipeline logs, federated subject/audience, role assignments | Identity trust or insufficient scoped role | Authorized dry-run succeeds |

**Rollback procedure is a *manual, not-yet-demonstrated runbook***: identify the last healthy Helm revision with \`helm history <release> -n releaseguard\`, select a known-good revision, use \`helm rollback <release> <revision> -n releaseguard --wait\` only after approval, validate rollout and smoke tests, and record incident timeline. The existing deployment pipelines are not claimed to auto-rollback. Prefer orchestrating controlled remediation through an approved CD workflow; avoid undocumented local mutations.

### 10.4 Incident record template
- **Incident ID / date / impact:** affected endpoint, user impact, duration (measured, not invented).
- **Detection:** failed pipeline, events, readiness, error response.
- **Evidence:** sanitized run ID, commit SHA, image tag/digest, relevant logs.
- **Hypotheses and investigation:** what was tested, commands, results.
- **Root cause:** verified cause, not speculation.
- **Mitigation and recovery:** exact approved remediation or rollback.
- **Prevention:** gate, alert, test, runbook or role change; owner and follow-up.
- **Outcome:** before/after health checks, unresolved risks and trade-offs.

## 11. Architecture decisions and trade-offs (ADR register)

These concise records supplement [ADR-001](adr/001-environment-strategy.md); they are not retroactive claims of design-board approval.

| ADR | Decision | Why | Trade-off / revisit condition |
|---|---|---|---|
| ADR-001 | Dev-first, Prod-aware network/state design | Validate patterns at lower cost | Prod not deployed; no Prod HA evidence |
| ADR-002 | GitHub source + Azure DevOps delivery | PRs with Azure WIF, deployment approvals and YAML | Two systems to govern |
| ADR-003 | Terraform reusable modules and separate remote states | Repeatability, locking, auditable plan | Bootstrap/state RBAC and recovery require care |
| ADR-004 | Microsoft-hosted agents + WIF | No persistent Azure client secret / agent maintenance | Hosted-agent network changes and AKS access constraints |
| ADR-005 | Restricted public AKS API + AKS Run Command CD | Keep Dev manageable while limiting direct API ingress | Run Command is privileged; Prod should evaluate private cluster/agents |
| ADR-006 | Azure CNI Overlay + Cilium | Pod address management and policy-capable dataplane | Policy effectiveness needs tests |
| ADR-007 | Public Standard LB + managed Istio Gateway API | Central HTTPS with path routing to private Services | Preview features; managed add-on lifecycle and certificate dependencies |
| ADR-008 | Independent backend/frontend CD and PostgreSQL Helm release | Smaller changes and clear release ownership | More coordination for shared changes |
| ADR-009 | Sealed Secrets for PostgreSQL; separate gateway TLS identity | Encrypted manifest in Git, identity-based Azure access | Controller key lifecycle and recovery need testing |
| ADR-010 | Single-node Free-tier Dev, stop when idle | Limit experimental compute cost | No HA, persistent resource charges |
| ADR-011 | Remove Azure Monitor; pause Prometheus/Grafana | Avoid unnecessary complexity and resource cost for current interview goal | Centralized historical logs/metrics unavailable |
| ADR-012 | Reporting-mode Trivy until gate thresholds are validated | Learn findings before introducing disruptive gates | HIGH/CRITICAL vulnerabilities do not presently block; must be improved |

## 12. Evidence catalogue — links and verification status

### 12.1 Source-code evidence (repository paths)
| Claim | Authoritative code / file |
|---|---|
| Terraform bootstrap/state | [bootstrap/main.tf](../terraform/bootstrap/main.tf), [bootstrap/backend.tf](../terraform/bootstrap/backend.tf), [Dev/backend.tf](../terraform/environments/dev/backend.tf) |
| Dev network and AKS | [Dev/main.tf](../terraform/environments/dev/main.tf), [networking module](../terraform/modules/networking/main.tf), [AKS module](../terraform/modules/aks/main.tf) |
| Gateway / TLS / IP | [Gateway AzAPI config](../terraform/environments/dev/aks-gateway-api.tf), [public IP](../terraform/environments/dev/public-ingress.tf), [public Gateway](../kubernetes/gateway/releaseguard-public-dev.yaml), [HTTPRoute](../kubernetes/gateway/releaseguard-public-route-dev.yaml) |
| Azure identities | [AKS identity](../terraform/environments/dev/aks-identity.tf), [ACR RBAC](../terraform/environments/dev/acr-rbac.tf), [Gateway TLS identity](../terraform/environments/dev/aks-gateway-tls-identity.tf), [platform RBAC](../terraform/environments/dev/aks-platform-rbac.tf) |
| Terraform governance | [Terraform pipeline](../pipelines/terraform.yml), [bootstrap pipeline](../pipelines/bootstrap.yml) |
| Backend / frontend CI | [backend CI](../pipelines/releaseguard-backend-ci.yml), [frontend CI](../pipelines/releaseguard-frontend-ci.yml) |
| Platform and application CD | [platform CD](../pipelines/aks-platform-cd.yml), [backend and DB CD](../pipelines/aks-app-cd.yml), [frontend CD](../pipelines/aks-frontend-cd.yml) |
| Runtime configuration | [backend Helm chart](../helm/releaseguard-backend/), [frontend Helm chart](../helm/releaseguard-frontend/), [PostgreSQL Helm chart](../helm/postgresql/) |
| Application readiness | [FastAPI source](../app/backend/app/main.py), [frontend Nginx](../app/frontend/nginx.conf) |
| Monitoring removal | [PR #59](https://github.com/ambhoj10/enterprise-devsecops-azure-aks/pull/59) |
| Lead preparation decision | [PR #60](https://github.com/ambhoj10/enterprise-devsecops-azure-aks/pull/60) |

### 12.2 Operational verification supplied by project operator
**23 December 2026, before AKS stop:** one node Ready, Kubernetes \`v1.36.6\`; \`kubectl top nodes\` showed CPU 432m (11%) / memory 2261Mi (19%). Runtime listing included two Istio control-plane Pods, two public gateway Pods, running backend/frontend, PostgreSQL and Sealed Secrets controller. Monitoring checks returned \`addonProfiles.omsagent.enabled=false\`, empty workspace/DCR/DCRA listings and \`Azure Monitor agent pods removed\`. Terraform cleanup pipeline apply reported success. Operator later confirmed AKS stopped.

**Proof quality:** these are chat-supplied observations, not independently persisted run logs. Before presenting to an interviewer, capture **sanitized** run IDs and screenshots/command logs in a dedicated evidence section or approved artifact store. Never commit secrets, auth tokens, kubeconfigs or sensitive Terraform saved-plan binaries.

### 12.3 Evidence register for future exercises
| Evidence ID | Scenario | Required artifacts | Status |
|---|---|---|---|
| E-01 | WIF Terraform plan/apply | Azure DevOps run ID, reviewed plan summary, approval, resource check | Pipeline used; linked run ID pending |
| E-02 | Backend CI to ACR | Commit, test results, Trivy report, image tag/digest | Workflow implemented; consolidated trace pending |
| E-03 | Frontend CI to ACR | Commit, lint/build, Trivy, image tag/digest | Workflow implemented; consolidated trace pending |
| E-04 | AKS app delivery | CD run, approval, Helm history, Pods, HTTPS smoke | Prior runtime success; linked run ID pending |
| E-05 | Security gate negative test | Deliberately failing and passing runs; exception/remediation | Pending |
| E-06 | Rollback | Induced failure, revision history, approved rollback and health checks | Pending |
| E-07 | AKS incident | Evidence, root cause, recovery and prevention | Pending |
| E-08 | Governance | RBAC matrix, WIF trust map, approved release process | Partly implemented; review pending |

## 13. Practical Lead DevSecOps learning roadmap

**Do not add tools just to increase the tool count.** Complete these in order, updating the Implementation Guide with operational facts and the Interview Guide with Q&A.

1. **Architecture walkthrough:** trace one subnet, one role assignment, one pipeline, one Helm resource and one HTTP request from code to runtime. Explain why every component exists and what fails if removed.
2. **CI/CD security audit:** determine whether each check reports or blocks; verify GitHub branch protection and trigger filters; inspect pipeline privileges and artifact provenance.
3. **Enforce a tested security gate:** choose an achievable policy, intentionally fail CI, remediate, demonstrate passing CI and record exceptions.
4. **Trace a release:** commit → build-ID-tagged ACR image → approved CD → Helm revision → readiness → HTTPS.
5. **Controlled incident and recovery:** one rollback and one AKS operational failure, with sanitized timelines.
6. **Leadership:** template reuse, least-privilege recommendations, change approvals, security policy exceptions, DORA measurement design, cost/HA/DR trade-offs.
7. **Final security-hardening phase:** validate identified gaps, re-check acceptance criteria. Monitoring remains paused until explicitly resumed.

**Local Git convention:** feature branch → PR → merge remote → \`git switch main\` → \`git pull --ff-only origin main\`. **Terraform infrastructure:** no local \`apply\`, no ad-hoc portal provisioning; Azure DevOps WIF + approved pipeline only. AKS remains stopped for cost savings unless a scheduled exercise explicitly requires it.

## 14. Maintenance and document ownership

- **Handbook (this file):** HLD, LLD, runtime flows, component inventory, ADRs, incident catalogue, evidence index. Keep current and explicit about status.
- **Implementation Guide:** practical objectives, commands, observed results, tests, troubleshooting and current milestones; historical phases remain historical.
- **Interview Guide:** questions, concise responses, scenario explanations and trade-offs—never mixed into step-by-step implementation messages.
- **README:** landing page linking all three guides; don't mistake the aspirational tool list for deployed infrastructure.

Update version/date and cross-document links with each material architecture change. If evidence conflicts with committed source, label it as an unresolved difference rather than silently treating it as proven.
