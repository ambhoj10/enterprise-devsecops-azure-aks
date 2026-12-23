# DevSecOps Guide
## End-to-End Enterprise Implementation

**Architecture reference:** [Enterprise DevSecOps Architecture & Operations Handbook](architecture-operations-handbook.md) — HLD, component-level LLD, pipeline and request flows, ADRs, operations and evidence register. This Implementation Guide retains hands-on steps and historical implementation records.

**Version:** 0.5 | **Current focus (23 December 2026):** Lead DevSecOps Engineer hands-on readiness; Dev infrastructure, CI and AKS application delivery implemented; monitoring explicitly paused; security gates, recovery exercises and hardening remain to be verified.

## How to use this guide

This is the **implementation and operations reference**: describe objectives, exact repository paths, commands, validation evidence, risks and next checkpoints. Keep interview questions and scripted answers in `docs/devsecops-interview-guide.md`, not in new implementation steps. The older phase narratives below are historical snapshots; where they say a milestone was pending, use the current-status section and committed pipelines as the latest record. Never present planned work as accomplished.


## Current project baseline and Lead DevSecOps direction (23 December 2026)

**Purpose:** Use this personal Dev lab to demonstrate authentic end-to-end design, delivery, security governance, incident handling and technical leadership for Lead DevSecOps Engineer interviews. Prioritize tested behaviors and captured evidence over installing additional services. This is not a claim of enterprise production ownership.

**Repository and verified configuration:** `ambhoj10/enterprise-devsecops-azure-aks`; `terraform/environments/dev`, `terraform/modules/aks`, `pipelines/terraform.yml`, `pipelines/releaseguard-backend-ci.yml`, `pipelines/releaseguard-frontend-ci.yml`, `pipelines/aks-app-cd.yml`, `pipelines/aks-frontend-cd.yml`, and `pipelines/aks-platform-cd.yml`.

- **Provisioning:** reusable Terraform modules; Dev resources in `rg-devsecops-dev-ci`; state in Azure Storage; manually invoked Azure DevOps Terraform pipeline with saved-plan artifact and `terraform-dev-apply` approval. Service connection `sc-azure-dev-wif` uses Workload Identity Federation. `vg-terraform-dev-common` supplies `AKS_AUTHORIZED_IP_RANGES` and `AKS_PLATFORM_CD_PRINCIPAL_OBJECT_ID`; **do not mistake the separate Key Vault firewall IP in Dev `main.tf` for AKS API access**.
- **Platform:** `aks-devsecops-dev-ci` in `centralindia`, restricted public AKS API, Azure CNI Overlay + Cilium, Entra/Azure RBAC, workload identity, ACR, Key Vault for existing gateway TLS, and Sealed Secrets for PostgreSQL application credentials. The public ingress design is Internet → Azure Standard Load Balancer with reserved public IP → Azure-managed Istio Gateway → Gateway API HTTPRoute (`/` frontend, `/api` backend) → ClusterIP Services and Pods. Do not add an internal load balancer to this public path.
- **Applications:** Python FastAPI backend; Node.js/Vite frontend (built assets served as static web content); PostgreSQL StatefulSet with persistent storage. Backend and frontend CI pipelines build versioned container images; separate application CD pipelines validate and deploy from ACR using Helm and AKS Run Command. Do not describe a Node.js backend.
- **Recent live evidence supplied by operator:** single AKS node Ready on Kubernetes v1.36.6; CPU 432m (11%) and memory 2261Mi (19%) at inspection; ReleaseGuard backend, frontend, PostgreSQL, ingress gateway and Sealed Secrets controller Pods Running. Preserve exact dated evidence and re-check at the time of any demonstration.
- **Monitoring decision:** Azure Monitor/Container Insights were deployed, investigated and **removed through Terraform PR #59 and an approved apply**. Subsequent live checks returned `omsagent.enabled=false`, no DCR/DCRA or Log Analytics Workspace rows, and no `ama-logs` Pods. Self-hosted Prometheus/Grafana/Alertmanager is an option **on hold**, not installed. Do not create monitoring resources while this hold applies.
- **Security gate reality:** the backend and frontend pipelines run quality/build steps and Trivy scans. The currently committed image scans use `--severity HIGH,CRITICAL --exit-code 0`, so vulnerabilities are **reported, not blocking**. Do not claim implemented SAST, SCA, secret scanning, SBOM enforcement, signed images, or remediation automation without evidence.

### Lead DevSecOps hands-on delivery plan

| Sequence | Practical work | Done means / proof to capture |
|---|---|---|
| 1 | Audit existing backend/frontend CI, IaC pipeline and application CD end to end | Per-stage inventory: trigger, identity, trust boundary, scan mode, artifact/image ID, approval, deployment and rollback gap; commit references and run IDs |
| 2 | Improve CI/CD security gates incrementally | Demonstrate allowed and intentionally blocked test builds for SAST/SCA/secret/container checks; clear thresholds, justified exceptions and remediation evidence; avoid claiming a tool is present before its integration |
| 3 | Exercise release and rollback | PR → CI → ACR immutable build tag → approval → Helm rollout → smoke test → deliberately failing deployment → verified rollback; capture release history and timestamps |
| 4 | Diagnose controlled AKS failures | Reproduce and recover from ImagePullBackOff, CrashLoopBackOff, readiness failure, storage issue or gateway routing failure in Dev; record symptoms, commands, root cause and recovery without disrupting unrelated workloads |
| 5 | Demonstrate lead/platform ownership | Review least-privilege RBAC, WIF and approval boundaries; design reusable pipeline conventions, change governance, security exception process, cost controls and operational runbooks |
| 6 | Final comprehensive security hardening and end-to-end validation | Validate security controls and remaining risks; assess Prod architecture as a design unless actually deployed; monitoring remains paused until explicitly resumed |

### Working conventions and evidence format

Use **one change at a time** in a feature branch → PR → merge to remote `main` → `git switch main && git pull --ff-only origin main` before the next task. Use `vi` for local editing. No manual Azure infrastructure changes or local `terraform apply`; use the existing approved Azure DevOps Terraform pipeline, preserving its variable-group inputs and reviewing its plan before approval. Application and platform deployments follow their existing Azure DevOps CD pipelines. Preserve the existing architecture instead of adding complexity without a demonstrated need.

For each exercise, record: **scenario / business impact → baseline → implementation or fault injection → pipeline or command evidence → observed outcome → remediation / rollback → preventive control → known limitation**. Store only sanitized evidence: no tokens, credentials, kubeconfig, private keys, full connection strings or sensitive Terraform plan artifacts in Git. Make interview-specific explanation and Q&A updates only in the companion Interview Guide.

## 1. Purpose and architecture

Build and exercise a reproducible Azure DevSecOps lab using GitHub, Azure DevOps YAML pipelines, Terraform, AKS, ACR, Key Vault, Docker, Helm, Ruff, Pytest and Trivy. The deployed sample uses a FastAPI backend, Node.js/Vite frontend and PostgreSQL. Some security tools remain future integration candidates. Azure Monitor was removed; Prometheus/Grafana are paused. This is a learning environment, not a production-certified landing zone.

Design Dev and Prod together, deploy Dev first. Use reusable Terraform modules, separate state, federated pipeline identities and build-once/deploy-many image digests. Keep the monthly subscription budget at INR 2,000 for the lab; budget alerts are not spending caps. AKS may exceed this budget if left running.

| Network | Dev | Prod (planned) |
|---|---|---|
| VNet | 10.10.0.0/16 | 10.20.0.0/16 |
| AKS subnet | 10.10.1.0/24 | 10.20.1.0/24 |
| Pod CIDR | 10.100.0.0/16 | 10.101.0.0/16 |
| Service CIDR | 10.200.0.0/16 | 10.201.0.0/16 |
| DNS service IP | 10.200.0.10 | 10.201.0.10 |
| API access | Restricted public, solution pending | Private |

Reserve 10.0.0.0/16 for a future hub. Dev AKS now uses Azure CNI Overlay with Cilium, Entra RBAC, no public node IPs, workload identity and network policies. Private endpoints, WAF, HA and DR are production design tasks. Do not expose the AKS API to all IPs as a workaround for hosted-agent access.

## 2. Prerequisites

Use a personal Azure subscription, GitHub account and macOS terminal. Install missing tools with Homebrew (adapt for other operating systems):

```bash
brew install git azure-cli terraform kubectl helm python trivy
brew install --cask docker
```

Verify installed versions; start Docker Desktop before testing its engine.

```bash
git --version
az version
terraform version
docker version
kubectl version --client
helm version
python3 --version
trivy --version
```

The original lab used Azure CLI 2.90.0, Terraform 1.16.1, Docker 29.4.3, kubectl 1.36.1, Helm 4.2.0 and Python 3.13.9. These are recorded lab versions, not mandatory minimums. Check AKS/client compatibility before deployment.

## 3. Phase 1 — GitHub repository

### Objective and design decisions

Establish Git as the single source of truth for infrastructure, application code, pipelines and documentation.

| Decision | Why |
|---|---|
| GitHub for source control | Version history, collaboration and traceability |
| Azure DevOps YAML for pipelines (planned) | Reviewable, repeatable automation independent of the source-control platform |
| Separate bootstrap, modules and environments | Independent lifecycles and reusable infrastructure |
| Example tfvars in Git | Document inputs without exposing personal configuration |
| Public portfolio repository | Share learning; enterprise repositories are normally private unless deliberately open |
| Provider lock file in Git | Consistent provider selections and checksums |

### Implementation

Create an empty GitHub repository named `enterprise-devsecops-azure-aks`. Public visibility was chosen for the portfolio lab; never commit credentials or state. Authenticate Git using your approved GitHub method.

```bash
mkdir -p ~/Devsecops-projects/enterprise-devsecops-azure-aks
cd ~/Devsecops-projects/enterprise-devsecops-azure-aks
git init -b main
mkdir -p app/{backend,frontend} terraform/{bootstrap,modules,environments/{dev,prod}} helm pipelines monitoring docs/security
```

Create `.gitignore`:

```gitignore
.terraform/
*.tfstate
*.tfstate.*
*.tfvars
*.tfvars.json
!*.example.tfvars
*.tfplan
crash*.log
override.tf
override.tf.json
*_override.tf
*_override.tf.json
.env
.env.*
!.env.example
*.pem
*.key
*.pfx
*.p12
secrets.yaml
secrets.yml
kubeconfig
kubeconfig.yaml
__pycache__/
*.py[cod]
.venv/
venv/
.pytest_cache/
.ruff_cache/
node_modules/
dist/
build/
.vscode/
.idea/
.DS_Store
*.log
coverage/
.coverage
reports/
```

Create a README describing the project and stack. Git does not track empty directories; add `.gitkeep` where a placeholder is needed. Track `.terraform.lock.hcl`.

```bash
git add .gitignore README.md
# Add any intentional .gitkeep files separately.
git commit -m "chore: initialize enterprise DevSecOps project structure"
git remote add origin https://github.com/YOUR_USERNAME/enterprise-devsecops-azure-aks.git
git push -u origin main
```

Use `vi filename` to edit files: `i` to insert, Esc then `:wq` to save. To replace a file, Esc, `:%d`, Enter, then `i` and paste.

### Validation

```bash
git status
git remote -v
git log -1 --oneline
```

Expected: clean working tree, correct GitHub remote and initial commit on main. Original initial commit: `8f1fbed`. Git ignores prevent accidental addition of matching untracked files; they do not remove secrets already tracked or guarantee secret detection.

### Interview explanation (30 seconds)

> I established GitHub as the single source of truth and organized the repository by infrastructure, application, pipelines and documentation. I separated shared bootstrap infrastructure from environment deployments and reusable modules. I version-controlled configuration and provider lock files while excluding state, plans and personal variables. Azure DevOps YAML pipelines and protected pull-request workflows are the next automation and governance steps.

| Architect follow-up | Short answer |
|---|---|
| Why GitHub with Azure DevOps? | GitHub manages source; Azure DevOps orchestrates delivery. They integrate without duplicating source repositories. |
| Why separate modules and environments? | Modules encapsulate reusable resources; environment roots define configuration and state boundaries. |
| Why track the lock file? | It records provider selections and checksums for reproducibility. It does not lock Terraform module versions. |
| How do you prevent secret leakage? | Exclude sensitive files, review staged changes and enable secret scanning/push protection where available. Those controls are not a substitute for secure secret storage. |
| What changes for enterprise production? | Private repositories where appropriate, protected branches, required PR reviews, restricted pipeline permissions and audited approvals. These are planned, not validated yet. |

## 4. Phase 2 — Terraform bootstrap

### Objective and architecture

Create the shared foundation once, then use it for automated Terraform deployments without storing Azure access keys or client secrets.

```text
Local Terraform + Azure CLI/MFA (initial bootstrap)
    -> Azure Resource Manager (create resources)
    -> Entra RBAC (authorize state access)
    -> Azure Blob Storage (migrate local state)
         bootstrap/bootstrap.tfstate  [active]
         dev/dev.tfstate              [planned]
         prod/prod.tfstate            [planned]

Azure DevOps + WIF (next phase)
    -> Azure Resource Manager + authorized state container
```

| Decision | Why / trade-off |
|---|---|
| Separate bootstrap root | Shared state infrastructure has a different lifecycle from workloads. |
| Azure Blob remote state | Central state, blob lease locking and version recovery. |
| Separate containers | Container-scoped data access; shared account still creates a common failure boundary. |
| Entra ID and RBAC | No shared storage keys; permissions are scoped to the required container. |
| ZRS | Zone resilience without cross-region replication; not regional disaster recovery. |
| Versioning, soft delete and deletion protection | Reduce accidental loss; management locks do not protect blob data-plane deletion. |
| Public storage endpoint | Lab exception for hosted agents; authenticated access is not network isolation. |
| Subscription budget | Alerts at INR 1,000/1,500/1,800/2,000; not a hard spending cap. |



### 4.1 Authenticate and choose subscription

```bash
az login --use-device-code
az account set --subscription "Azure subscription 1"
az account show --query '{Name:name,State:state,Default:isDefault}' -o table
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
az ad signed-in-user show --query id -o tsv
```

Use your own subscription name. Complete MFA. If cached authentication fails, use `az logout`, `az account clear`, then `az login --tenant YOUR_TENANT_ID --use-device-code`. The subscription ID selects the target; the Entra user object ID identifies the RBAC principal. Neither authenticates on its own. The bootstrap operator needs permissions to create resources, budget, locks and role assignments. Verify billing currency in Cost Management before choosing the budget amount.

### 4.2 Create the Terraform configuration

```bash
cd ~/Devsecops-projects/enterprise-devsecops-azure-aks/terraform/bootstrap
```

Create `providers.tf`:

```hcl
terraform {
  required_version = ">= 1.10.0, < 2.0.0"
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
provider "azurerm" {
  features {}
  storage_use_azuread = true
}
```

Create `variables.tf`:

```hcl
variable "project_name" {
  type = string
  default = "devsecops"
}
variable "location" {
  type = string
  default = "centralindia"
}
variable "resource_group_name" {
  type = string
  default = "rg-devsecops-tfstate-ci"
}
variable "storage_account_name" {
  type = string
  validation {
    condition = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Use 3 to 24 lowercase letters or numbers."
  }
}
variable "state_containers" {
  type = set(string)
  default = ["bootstrap", "dev", "prod"]
}
variable "monthly_budget" {
  type = number
  validation {
    condition = var.monthly_budget > 0
    error_message = "Budget must be positive."
  }
}
variable "budget_alert_emails" {
  type = list(string)
  sensitive = true
  validation {
    condition = length(var.budget_alert_emails) > 0
    error_message = "Provide at least one email."
  }
}
variable "tags" {
  type = map(string)
  default = {
    Project = "Enterprise-DevSecOps"
    Environment = "Shared"
    ManagedBy = "Terraform"
    Purpose = "Platform-Foundation"
  }
}
variable "budget_start_date" {
  type = string
}
variable "bootstrap_admin_object_id" {
  type = string
}
```

Create `main.tf`:

```hcl
data "azurerm_subscription" "current" {}
resource "azurerm_consumption_budget_subscription" "monthly" {
  name = "budget-devsecops-monthly"
  subscription_id = data.azurerm_subscription.current.id
  amount = var.monthly_budget
  time_grain = "Monthly"
  time_period {
    start_date = var.budget_start_date
  }
  dynamic "notification" {
    for_each = toset([50, 75, 90, 100])
    content {
      enabled = true
      threshold = notification.value
      operator = "GreaterThanOrEqualTo"
      threshold_type = "Actual"
      contact_emails = var.budget_alert_emails
    }
  }
}
resource "azurerm_resource_group" "tfstate" {
  name = var.resource_group_name
  location = var.location
  tags = var.tags
}
resource "azurerm_storage_account" "tfstate" {
  name = var.storage_account_name
  resource_group_name = azurerm_resource_group.tfstate.name
  location = azurerm_resource_group.tfstate.location
  account_kind = "StorageV2"
  account_tier = "Standard"
  account_replication_type = "ZRS"
  https_traffic_only_enabled = true
  min_tls_version = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled = false
  default_to_oauth_authentication = true
  public_network_access_enabled = true
  infrastructure_encryption_enabled = true
  network_rules {
    default_action = "Allow"
    bypass = ["None"]
  }
  blob_properties {
    versioning_enabled = true
    delete_retention_policy { days = 14 }
    container_delete_retention_policy { days = 14 }
  }
  lifecycle { prevent_destroy = true }
  tags = var.tags
}
resource "azurerm_storage_container" "tfstate" {
  for_each = var.state_containers
  name = each.value
  storage_account_id = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}
resource "azurerm_role_assignment" "bootstrap_state_access" {
  scope = azurerm_storage_container.tfstate["bootstrap"].id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id = var.bootstrap_admin_object_id
}
resource "azurerm_management_lock" "tfstate" {
  name = "lock-terraform-state-storage"
  scope = azurerm_storage_account.tfstate.id
  lock_level = "CanNotDelete"
  notes = "Protects critical Terraform state infrastructure from accidental deletion."
  depends_on = [azurerm_storage_container.tfstate, azurerm_role_assignment.bootstrap_state_access]
}
```

Create `outputs.tf`:

```hcl
output "resource_group_name" { value = azurerm_resource_group.tfstate.name }
output "storage_account_name" { value = azurerm_storage_account.tfstate.name }
output "storage_account_id" { value = azurerm_storage_account.tfstate.id }
output "state_container_names" {
  value = { for name, container in azurerm_storage_container.tfstate : name => container.name }
}
output "state_container_ids" {
  value = { for name, container in azurerm_storage_container.tfstate : name => container.id }
}
output "storage_blob_endpoint" { value = azurerm_storage_account.tfstate.primary_blob_endpoint }
output "monthly_budget_amount" { value = var.monthly_budget }
output "budget_name" { value = azurerm_consumption_budget_subscription.monthly.name }
```

Create `terraform.example.tfvars` (tracked template):

```hcl
project_name = "devsecops"
location = "centralindia"
resource_group_name = "rg-devsecops-tfstate-ci"
storage_account_name = "replacewithuniquename123"
state_containers = ["bootstrap", "dev", "prod"]
monthly_budget = 2000
budget_alert_emails = ["your-email@example.com"]
budget_start_date = "2026-12-01T00:00:00Z"
bootstrap_admin_object_id = "00000000-0000-0000-0000-000000000000"
tags = {
  Project = "Enterprise-DevSecOps"
  Environment = "Shared"
  ManagedBy = "Terraform"
  Purpose = "Platform-Foundation"
}
```

```bash
cp terraform.example.tfvars terraform.tfvars
chmod 600 terraform.tfvars
vi terraform.tfvars
```

Replace storage name with a globally unique name, email and object ID with actual values, and budget date with the first day of the applicable month in UTC. Adjust amount for billing currency. Do not commit the actual file. Verify ZRS support in your region. The initial bootstrap must use local state: do not create backend.tf yet.

### 4.3 Validate and scan

```bash
terraform fmt
terraform init
terraform validate
terraform providers
trivy config --tf-vars terraform.tfvars --skip-dirs .terraform .
```

Checkov was evaluated then removed to simplify tooling. Trivy and SonarQube are the chosen scanners. The initial scan reported six findings; infrastructure encryption was added and the next scan reported five. Exact remaining IDs were not independently revalidated. The documented findings are AZU-0012 (public network), AZU-0010 (trusted services bypass), AZU-0057 (logging), AZU-0060 (CMK), AZU-0058 (geo redundancy). Record exceptions in `docs/security/terraform-security-exceptions.md`. Public storage networking is a lab-only exception for hosted agents, not production approval. Entra authentication and private containers do not make the endpoint private. Do not blanket-ignore findings; future CI must explicitly gate failures and govern exceptions. Trivy's default exit status is not a security gate.

### 4.4 Plan and apply

```bash
terraform plan -out=bootstrap.tfplan
terraform apply bootstrap.tfplan
terraform state list
```

Review the plan before apply. Original lab: eight resources added (budget, RG, storage, three containers, RBAC, lock). Budget alerts at 50/75/90/100 percent. State contains sensitive values even when output is masked. Keep plans private. A CanNotDelete lock protects management-plane deletion, not blob data-plane deletion; it can also complicate role assignment removal.

### 4.5 Troubleshooting recorded during implementation

- Duplicate tags in tfvars: replace duplicate assignments with one map.
- Deprecated container `resource_manager_id`: use `id` with the provider version used in this lab; revalidate and replan.
- Lock creation failed with `HTTP response was nil; connection may have been reset`. Seven resources were already in state. Inspect state and Azure lock list, then create a fresh plan. The retry created only the lock. Do not blindly rerun stale plans or recreate successful resources.
- RBAC may take time to propagate. Check data-plane access before migrating state.

### 4.6 Verify Azure resources

```bash
SA="YOUR_ACTUAL_STORAGE_ACCOUNT"
RG="rg-devsecops-tfstate-ci"
az storage account show -n "$SA" -g "$RG" --query '{Name:name,Location:location,SKU:sku.name,Status:provisioningState,SharedKeyAccess:allowSharedKeyAccess,PublicBlobAccess:allowBlobPublicAccess,InfrastructureEncryption:encryption.requireInfrastructureEncryption,MinimumTLS:minimumTlsVersion}' -o table
az lock list --resource-group "$RG" --resource-name "$SA" --resource-type Microsoft.Storage/storageAccounts -o table
az storage blob list --account-name "$SA" --container-name bootstrap --auth-mode login -o json
```

Expected: Standard_ZRS, Succeeded, shared key false, public blob access false, infrastructure encryption true, TLS1_2, lock present, successful authenticated blob listing. Before migration the container should be empty. Check budget and three containers in Azure portal.

### 4.7 Migrate to remote state

```bash
cp terraform.tfstate terraform.tfstate.pre-migration.backup
chmod 600 terraform.tfstate.pre-migration.backup
```

Create `backend.tf` only after storage and RBAC are verified:

```hcl
terraform {
  backend "azurerm" {
    resource_group_name = "rg-devsecops-tfstate-ci"
    storage_account_name = "YOUR_ACTUAL_STORAGE_ACCOUNT"
    container_name = "bootstrap"
    key = "bootstrap.tfstate"
    use_azuread_auth = true
  }
}
```

Replace the storage name. Run:

```bash
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
terraform init -migrate-state
```

Confirm migration when prompted. Verify:

```bash
az storage blob list --account-name "$SA" --container-name bootstrap --auth-mode login --query '[].{Name:name,Size:properties.contentLength,LastModified:properties.lastModified}' -o table
terraform state list
terraform plan -lock-timeout=60s
```

Expected: nonempty bootstrap.tfstate blob, eight managed resources plus subscription data source, no changes. Protect the local backup and remove it according to your retention policy after validation. Never delete the remote state as cleanup. Dev and Prod containers are reserved; their pipelines will require separate RBAC grants.

### 4.8 Commit bootstrap

```bash
cd ~/Devsecops-projects/enterprise-devsecops-azure-aks
git check-ignore -v terraform/bootstrap/terraform.tfvars terraform/bootstrap/terraform.tfstate terraform/bootstrap/terraform.tfstate.pre-migration.backup terraform/bootstrap/bootstrap.tfplan terraform/bootstrap/.terraform/
git status --short --untracked-files=all
git add docs/security/terraform-security-exceptions.md terraform/bootstrap/.terraform.lock.hcl terraform/bootstrap/backend.tf terraform/bootstrap/main.tf terraform/bootstrap/outputs.tf terraform/bootstrap/providers.tf terraform/bootstrap/terraform.example.tfvars terraform/bootstrap/variables.tf
git diff --cached --stat
git --no-pager diff --cached
```

Review all staged content locally for secrets and personal identifiers. Only after review:

```bash
git commit -m "feat: implement Terraform bootstrap and remote state"
git push origin main
git status
git log -1 --oneline
```

Original lab milestone: `e7623c9`, clean working tree, HEAD/main/origin/main/origin/HEAD aligned. `origin/HEAD` is a symbolic reference to the remote default branch, not another commit.

### 4.9 Interview explanation (60 seconds)

> I designed an independent Terraform bootstrap layer for shared infrastructure. I provisioned an encrypted, zone-redundant Azure Storage account, separate state containers for bootstrap, Dev and Prod, a subscription budget and deletion protection. I used Azure CLI with MFA for the initial deployment, granted container-scoped Blob Data Contributor access and migrated the local state to Azure Blob Storage. I verified the remote state and a no-change plan. For subsequent deployments, the design uses Azure DevOps with Workload Identity Federation. The current lab has a documented public-network exception; private connectivity and production isolation are future hardening steps.

| Architect follow-up | Short answer |
|---|---|
| How do you bootstrap a backend that does not exist? | Create it with local state, verify RBAC and migrate using `terraform init -migrate-state`. |
| How do you prevent concurrent state writes? | The Azure backend uses blob leases for locking. Pipeline concurrency controls should complement this. |
| Why not use storage keys? | Entra tokens and scoped RBAC avoid distributing account-wide shared keys. |
| Is Contributor enough for state access? | Not by itself. Management-plane access and blob data-plane permissions are separate. |
| Why WIF? | Short-lived federated tokens remove the need to store and rotate client secrets. Implemented in Phase 3. |
| How do you recover state? | Use blob versions and soft delete under a controlled recovery procedure; validate state before further applies. Recovery testing is pending. |
| What happens if apply fails halfway? | Inspect state and actual resources, then create a fresh plan. Our lock retry followed this approach. |
| Is the budget a spending limit? | No. Alerts are delayed notifications; manage resource lifecycles and monitor actual cost. |
| Is this production-ready? | No. Public network access, private agent connectivity, diagnostics, stronger isolation and DR require further work. |

### 4.10 Completion evidence and open risks

Confirmed during the lab: eight managed resources, successful state migration, no-change plan, clean Git working tree and bootstrap commit `e7623c9`. These are recorded implementation results, not a fresh independent audit. AKS API connectivity, storage diagnostics and production security remediation remain open. Do not provision production against the current public-network exception.

## 5. Phase 3 — Azure DevOps and federated pipeline security

### 5.1 Objective and architecture

GitHub is the source of truth. Azure DevOps runs YAML on Microsoft-hosted Ubuntu agents. Protected resource checks precede stage execution; WIF exchanges an OIDC token for Azure access, and RBAC limits permissions. Terraform uses the existing Azure Blob backend. Bootstrap automation is plan-only.

### 5.2 Project and identity setup

1. Reuse organization `ambojorg`; create private project `enterprise-devsecops` with Agile process. Verify parallel jobs: one Microsoft-hosted job, 1,800 minutes/month at validation time (shared organization entitlement).
2. Connect GitHub using Azure Pipelines integration; limit access to the project repository. Validate checkout with a manual YAML pipeline.
3. Under Project settings > Service connections, create Azure Resource Manager connection `sc-azure-bootstrap-wif` using automatic app registration and workload identity federation. Select subscription and bootstrap resource group. Do not grant access to all pipelines.
4. Verify federated credential exists and no client secret or certificate was created. Authorize only required pipelines.

| Role | Scope | Purpose |
|---|---|---|
| Contributor | Bootstrap resource group | Management-plane access |
| Storage Blob Data Contributor | Bootstrap state container | Read/write state and leases |
| Cost Management Reader | Subscription | Read budget for plan |

The initial role grants were made by an authorized administrator using Azure CLI to avoid circular dependencies. Obtain the service principal object ID from the service connection's app registration (not the application/client ID). The following reproduces the additional grants; do not rerun unnecessarily.

```bash
SUBSCRIPTION_ID=$(az account show --query id -o tsv)
# Set SP_OBJECT_ID to the service principal object ID before running.
CONTAINER_SCOPE="/subscriptions/${SUBSCRIPTION_ID}/resourceGroups/rg-devsecops-tfstate-ci/providers/Microsoft.Storage/storageAccounts/stdevsecopstfstate1234/blobServices/default/containers/bootstrap"
az role assignment create --assignee-object-id "$SP_OBJECT_ID" --assignee-principal-type ServicePrincipal --role "Storage Blob Data Contributor" --scope "$CONTAINER_SCOPE"
az role assignment create --assignee-object-id "$SP_OBJECT_ID" --assignee-principal-type ServicePrincipal --role "Cost Management Reader" --scope "/subscriptions/$SUBSCRIPTION_ID"
az role assignment list --assignee "$SP_OBJECT_ID" --all --output table
```

No permanent subscription Contributor or Owner was granted. RG Contributor still has broad management permissions within that RG; container RBAC is not complete isolation. Budget writes, lock writes and role assignment writes need additional authorization for future apply automation.

### 5.3 Pipeline configuration

Create Library variable group `vg-terraform-bootstrap`. Match local ignored tfvars; authorize only the bootstrap pipeline.

| Variable | Example value |
|---|---|
| TF_VAR_storage_account_name | stdevsecopstfstate1234 |
| TF_VAR_monthly_budget | 2000 |
| TF_VAR_budget_start_date | 2026-12-01T00:00:00Z |
| TF_VAR_budget_alert_emails | ["your-email@example.com"] (secret) |
| TF_VAR_bootstrap_admin_object_id | Human bootstrap administrator object ID |

Use ordinary JSON quotes for the email list. Never commit real email values or credentials. Key Vault is planned for application secrets; WIF needs no stored Azure client secret.

Register existing YAML files from GitHub main in Azure DevOps:

- [`pipelines/wif-validation.yml`](../pipelines/wif-validation.yml): manual read-only identity and remote blob existence validation.
- [`pipelines/bootstrap.yml`](../pipelines/bootstrap.yml): manual main-only plan pipeline, Ubuntu 24.04, Terraform 1.16.1 and Trivy 0.77.0. Downloads pinned releases and verifies published checksums; checks formatting, scans IaC in reporting mode, initializes, validates and plans. No apply or published plan artifact.

The AzureCLI task maps its federated token into Terraform authentication:

```bash
export ARM_USE_OIDC=true
export ARM_USE_AZUREAD=true
export ARM_CLIENT_ID="$servicePrincipalId"
export ARM_TENANT_ID="$tenantId"
export ARM_OIDC_TOKEN="$idToken"
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
export TF_IN_AUTOMATION=true
export TF_INPUT=false
export ARM_RESOURCE_PROVIDER_REGISTRATIONS=none
terraform init -input=false -lockfile=readonly
terraform validate
terraform plan -input=false -lock-timeout=60s -no-color
```

Use the committed YAML for exact task settings and variable mapping. The release checksums are integrity checks, not independent signature verification. Trivy currently reports findings without blocking; the source scan does not replace a plan scan.

### 5.4 Troubleshooting and validation

| Observed issue | Resolution |
|---|---|
| Invalid character / extra characters in email variable | Correct the secret variable to a JSON list with normal quotes |
| Provider checksum mismatch on Linux agent | Generate checksums for macOS ARM64 and Linux AMD64; commit lock file |
| Same error on rerun | Start a fresh run from latest main; old commit reuse was suspected, not independently confirmed |
| Budget notification change in pipeline only | Compare local plan and align email variable; fresh pipeline showed no changes |

```bash
cd terraform/bootstrap
terraform providers lock -platform=darwin_arm64 -platform=linux_amd64
terraform init -lockfile=readonly
terraform validate
```

Commit the lock file through the protected PR workflow for future changes. Do not disable checksum verification. The validated lock-file commit was `fe66aed`.

### 5.5 Branch protection and defense in depth

GitHub Settings > Branches > Add branch ruleset: `protect-main-branch`, Active, target `main`, empty bypass list, restrict deletions, block force pushes, require pull request, zero approvals, require conversation resolution. Keep restrict updates unchecked. Independent review and mandatory CI checks are deferred for the solo lab.

Azure DevOps: configure Approvals and checks > Branch control on both `sc-azure-bootstrap-wif` and `vg-terraform-bootstrap`. Allowed branches `refs/heads/main`, verify branch protection enabled, ignore unknown protection status unchecked. Keep default control options. Authorize only required pipelines. YAML conditions alone are not a security boundary.

| Validation | Observed result |
|---|---|
| Run 55, main | Service connection check passed |
| Subsequent main run | Both resource checks passed (user confirmed) |
| Run 57, test/branch-control | Both checks failed; stage blocked before agent execution |

The negative test used a temporary branch with the YAML main-only condition removed, referenced both resources and contained no Terraform operations. The branch was deleted after testing without merging. See run summary > stage > checks, not checkout logs, for evidence. These tests establish enforcement for the tested resources and branches, not all possible attack paths.

### 5.6 Interview explanation and open risks

I bootstrapped remote state locally, then moved routine planning to Azure DevOps using federated authentication and scoped RBAC. GitHub protects main, and resource-level checks prevent unauthorized branches from consuming the Azure connection or secret variable group even if YAML is modified. I validated both allowed and denied execution and resolved cross-platform provider checksums and input differences.

See [the interview guide](devsecops-interview-guide.md) for short answers covering Phases 1–3. At the end of Phase 3, remaining work included: restrict classic pipeline creation and verify resource permissions, implement blocking security gates and private connectivity, resolve AKS API access for hosted agents, add monitoring, and design apply approvals and privileges. Public storage endpoint remains a lab exception; production is blocked until addressed. No new Azure resources were required for Phase 3. Phase 4 subsequently implemented the Dev apply pipeline and AKS access, as documented below.

## 6. Phase 4 — Dev infrastructure, AKS deployment and Kubernetes verification

### 6.1 Scope, implementation status and resource inventory

Phase 4 provisioned **Dev only** in Azure Central India using reusable Terraform modules. Production architecture is planned but has not been provisioned. The infrastructure deploys from `terraform/environments/dev`, using modules in `terraform/modules/{networking,acr,keyvault,aks}`. Infrastructure source remains in GitHub, and Azure DevOps runs the Terraform workflow.

| Resource / setting | Verified Dev configuration |
|---|---|
| Subscription | Azure subscription 1 |
| Resource group | `rg-devsecops-dev-ci` |
| Azure location | `centralindia` |
| VNet / CIDR | `vnet-devsecops-dev-ci` / `10.10.0.0/16` |
| AKS subnet / CIDR | `snet-aks-dev-ci` / `10.10.1.0/24` |
| AKS NSG | `nsg-aks-dev-ci` |
| ACR | `acrdevsecopsdevci` (Basic), `acrdevsecopsdevci.azurecr.io` |
| Key Vault | `kv-devsecops-dev-ci` (Standard) |
| AKS control-plane identity | `id-aks-devsecops-dev-ci` (user-assigned) |
| AKS cluster | `aks-devsecops-dev-ci` |
| Kubernetes | `1.36.6`, Free tier, KubernetesOfficial support plan |
| System node pool | `system`, one `Standard_D4s_v3` node, 64 GiB OS disk, no autoscaling |
| Node OS / runtime observed | Ubuntu 24.04.5 LTS / containerd 2.3.7 |
| AKS status at documentation milestone | **Stopped after successful verification** |

A successful AKS provisioning response is not itself a complete verification: this phase also checked the Terraform state, Kubernetes node readiness and `kube-system` workloads.

### 6.2 Remote state, managed identities and permissions

The Dev backend uses the existing Azure storage account `stdevsecopstfstate1234`, the **`dev`** blob container and key **`dev.tfstate`** in the bootstrap state resource group `rg-devsecops-tfstate-ci`. It uses Entra-based backend authentication and Azure Blob locking; bootstrap and future Prod have separate containers. A shared state account remains a lab compromise, not complete environment isolation.

AKS uses a user-assigned control-plane managed identity. Terraform grants that identity **Network Contributor at the AKS subnet scope**, and the AKS module depends on the assignment. This is distinct from the Azure DevOps pipeline identity.

The Dev pipeline's WIF service connection is `sc-azure-dev-wif`. Its principal has Contributor on the **Dev resource group**. The separate ability to create the AKS subnet Network Contributor assignment is granted through a condition-limited Role Based Access Control Administrator assignment scoped to that subnet, constrained to the required role and managed identity. It is not unrestricted subscription-wide User Access Administrator.

For Kubernetes access, the cluster uses Microsoft Entra authentication and **Azure RBAC for Kubernetes authorization**. Local cluster accounts are disabled. The human Dev administrator was assigned **Azure Kubernetes Service RBAC Cluster Admin on this cluster**, after the first `kubectl get nodes` returned Forbidden. This lab-level administrator assignment must not be reused as a general application delivery identity.

### 6.3 AKS networking, identity and security decisions

| Setting | Dev choice |
|---|---|
| Network plugin / mode | `azure` / `overlay` |
| Data plane / network policy | `cilium` / `cilium` |
| Pod CIDR | `10.100.0.0/16` |
| Service CIDR / DNS | `10.200.0.0/16` / `10.200.0.10` |
| Load balancer / outbound | Standard / `loadBalancer` |
| Public IP on node | Disabled |
| AKS API | Public endpoint, restricted to explicitly authorized client CIDR(s) |
| Entra Kubernetes RBAC | Enabled |
| Local accounts | Disabled |
| OIDC issuer / Workload Identity | Enabled |
| Azure Policy add-on | Enabled |
| Node provisioning | Manual |

The **public-restricted API endpoint is a deliberate Dev compromise**, not a declaration that the cluster is private. Do not widen it to `0.0.0.0/0` to allow CI agents. A future private Prod cluster needs an appropriate private network path and agent strategy. AKS Workload Identity is enabled, but application service-account federation has not yet been built or tested.

### 6.4 Azure DevOps Dev Terraform pipeline

Source: [`pipelines/terraform.yml`](../pipelines/terraform.yml). Pipeline name: `terraform-dev`. The pipeline has no automatic trigger and accepts a manually selected `action` parameter:

- `plan` (default): run checks and a Terraform plan; **no apply**.
- `apply`: create an **exact saved plan**, publish it as pipeline artifact `dev-tfplan`, wait for `terraform-dev-apply` environment approval, then apply that saved plan via WIF.

Execution is limited by the pipeline's main-branch and manual-run conditions. The YAML uses a Microsoft-hosted Ubuntu 24.04 agent, Terraform 1.16.1 and Trivy 0.77.0, verifies downloaded archives with release checksums, checks Terraform formatting, runs Trivy configuration scanning in **non-blocking reporting mode**, initializes/validates and plans. Its Azure CLI task obtains an OIDC token via `sc-azure-dev-wif`; no stored Azure client secret is needed. Environment approval controls apply; it does not make the non-blocking security scan a release gate.

The Azure DevOps variable `AKS_AUTHORIZED_IP_RANGES` is stored as a **plain CIDR value** (no surrounding quotes or brackets), for example `203.0.113.10/32`. The Plan task converts this to the `list(string)` Terraform variable safely:

```bash
export TF_VAR_aks_authorized_ip_ranges="$(printf '["%s"]' "$AKS_AUTHORIZED_IP_RANGES")"
```

The `203.0.113.10` address is an **example documentation IP**; replace it with the current trusted client IP/CIDR. The same variable must be deliberately reviewed when the administrator's public IP changes. The saved plan is sensitive infrastructure data; restrict pipeline artifact/read access.

### 6.5 Deployment order and recorded Terraform results

Dev resource provisioning proceeded incrementally: resource group, VNet/subnet/NSG, ACR, Key Vault and the user-assigned AKS identity were already in the Dev Terraform state. The approved AKS deployment plan then reported:

```text
Plan: 2 to add, 0 to change, 0 to destroy.
```

The two planned additions were:

```text
azurerm_role_assignment.aks_subnet_network_contributor
module.aks.azurerm_kubernetes_cluster.this
```

The apply was run through the manually invoked `terraform-dev` pipeline using `action = apply`, with an environment approval. The subsequent Azure CLI and Terraform state checks independently confirmed both resources existed. The Terraform state check included `module.aks.azurerm_kubernetes_cluster.this` and `azurerm_role_assignment.aks_subnet_network_contributor` alongside the existing Dev resources. Do not infer unrelated application readiness from successful infrastructure provisioning.

### 6.6 Troubleshooting encountered and fixes

| Symptom | Diagnosis | Resolution / evidence |
|---|---|---|
| Terraform `Invalid number literal` for `aks_authorized_ip_ranges` | Pipeline supplied a plain CIDR as a Terraform expression although the variable is `list(string)` | Use `printf '["%s"]'` to build the one-element Terraform list; rerun Plan from merged `main`; plan succeeded |
| `az aks get-credentials` warned that `kubelogin` was required | Entra authentication requires client token acquisition | Install `kubelogin`, then `kubelogin convert-kubeconfig -l azurecli` |
| `kubectl get nodes` returned `Forbidden` for the signed-in user | Authentication succeeded; Kubernetes Azure RBAC authorization was missing | Assign `Azure Kubernetes Service RBAC Cluster Admin` at **AKS cluster scope**, verify assignment, retry |
| `az aks stop` returned missing resource group/name | CLI command needs explicit target arguments | Provide `--resource-group rg-devsecops-dev-ci --name aks-devsecops-dev-ci` |

Kubernetes access should not be recovered by enabling local accounts, granting broad subscription permissions, or making the API unrestricted.

### 6.7 Kubernetes connectivity and runtime verification

Connect from the authorized Mac after the cluster is running:

```bash
az account set --subscription "Azure subscription 1"
az aks get-credentials \
  --resource-group rg-devsecops-dev-ci \
  --name aks-devsecops-dev-ci

# Installed once using Homebrew when prompted:
# brew install Azure/kubelogin/kubelogin
kubelogin convert-kubeconfig -l azurecli
kubectl get nodes -o wide
kubectl get pods -n kube-system
```

**Observed evidence:** Azure CLI showed `ProvisioningState=Succeeded`, `PowerState=Running`, Kubernetes `1.36.6`; one system node `aks-system-36753472-vmss000001` was **Ready**, internal IP `10.10.1.4`, no external IP, Ubuntu 24.04.5 LTS, containerd `2.3.7-6`. All 19 listed `kube-system` pods had **Running** status and were fully Ready. Checked workloads included Azure CNS, Azure IP masquerade, Cilium and Cilium Operator, CoreDNS, Azure Policy and its webhook, Workload Identity webhook, CSI Disk/File drivers, Konnectivity Agent and Metrics Server.

Both Workload Identity webhook pods showed a single previous restart at the time of inspection, but were `1/1 Running`. Monitor for ongoing restarts when the cluster is next started; a single observed restart is not proof of a continuing incident.

This validates connectivity, basic Kubernetes authorization and initial system health. It does **not** constitute load testing, disaster recovery validation, private endpoint validation, container deployment verification or production acceptance.

### 6.8 Cost management and stop/start operations

The configured monthly budget is **INR 2,000** and produces alerts; **it is not a spending cap**. The single `Standard_D4s_v3` node can exceed that target if left running continuously. The Dev operating procedure is to start the cluster only for a planned verification/deployment session, then stop it after tests.

```bash
az aks start \
  --resource-group rg-devsecops-dev-ci \
  --name aks-devsecops-dev-ci

az aks show \
  --resource-group rg-devsecops-dev-ci \
  --name aks-devsecops-dev-ci \
  --query "{Name:name,ProvisioningState:provisioningState,PowerState:powerState.code}" \
  --output table

az aks stop \
  --resource-group rg-devsecops-dev-ci \
  --name aks-devsecops-dev-ci
```

After this milestone, the user verified the AKS cluster's **PowerState was Stopped**. Stopping reduces worker-node compute charges, but related managed disks, IP/network resources, ACR, storage and other services may still incur charges. Check Azure Cost Management periodically. Stop/start is an operational action, **not** a Terraform destroy or drift-remediation action.

### 6.9 Outstanding risks and next milestone

The latest recorded AKS IaC scan had **no High/Critical findings** but identified the following deferred items:

- **AZU-0040 (Medium):** Azure Monitor OMS logging configuration not implemented.
- **AZU-0065 (Medium):** restricted-public AKS API rather than private cluster.
- **AZU-0067 (Low):** customer-managed disk encryption not configured.

Trivy is reporting-only in this Dev pipeline, by explicit lab choice. These findings remain open. Production should require a reviewed security baseline and appropriate gates. Also pending: AKS-to-ACR image pull access, application and image build, namespace-scoped deploy identities, Helm/CD, secrets consumption, observability, private network design, backup/DR, and environment separation.

**Phase 4 is complete for infrastructure deployment and initial Kubernetes connectivity only.** The next milestone is **ACR-to-AKS integration and application delivery**, which has not been validated yet.

### 6.10 Interview-ready summary (60 seconds)

> I built an Azure Dev Kubernetes infrastructure with reusable Terraform modules and deployed it using an Azure DevOps manual pipeline authenticated with Workload Identity Federation. The pipeline generated a saved plan and required a deployment-environment approval. AKS uses a dedicated managed identity with subnet-scoped networking permissions, Azure CNI Overlay with Cilium, a restricted public API, Microsoft Entra authentication, Azure RBAC, OIDC Workload Identity and Azure Policy. I resolved a list-variable formatting error in the pipeline and a Kubernetes RBAC Forbidden error, then verified a Ready worker node and healthy system workloads. I stopped the cluster after validation to control costs. I am documenting deferred monitoring, private-network and security hardening work separately instead of claiming production readiness.
## 6A. Phase 5 — ReleaseGuard backend and local Kubernetes deployment

### Objective and implementation scope

Establish a small, operationally realistic workload to exercise Docker, Kubernetes, Helm, PostgreSQL, persistent storage, Kubernetes Secrets and service health checks. The reference application is intentionally minimal. Application feature development is not the focus of this DevSecOps project.

### Components implemented

- Local Kubernetes: Minikube profile and context `releaseguard-local`; namespace `releaseguard`.
- PostgreSQL 16: Helm-managed StatefulSet, internal ClusterIP and headless Services, 5Gi persistent volume claim.
- Secret delivery: Sealed Secrets controller encrypts a namespace-scoped Secret manifest; PostgreSQL and the backend consume `releaseguard-postgresql-auth`.
- FastAPI: `GET /health` for process health and `GET /ready` for PostgreSQL readiness.
- Docker: multi-stage build based on Python 3.13 slim; application runs as non-root UID/GID 10001.
- Backend Helm chart: Deployment and internal Service, one replica, resource requests and limits, Kubernetes probes, security settings and environment-based database configuration.
- Separate Helm releases: `releaseguard` for PostgreSQL and `releaseguard-api` for backend. Reusing the PostgreSQL release name would replace its Helm-managed resources.

### Repository paths

- `app/backend/Dockerfile`
- `app/backend/.dockerignore`
- `app/backend/requirements.txt`
- `app/backend/app/main.py`
- `app/backend/app/core/config.py`
- `app/backend/app/db/session.py`
- `helm/postgresql/`
- `helm/postgresql/sealed-secrets/postgresql-local.yaml`
- `helm/releaseguard-backend/Chart.yaml`
- `helm/releaseguard-backend/values.yaml`
- `helm/releaseguard-backend/templates/deployment.yaml`
- `helm/releaseguard-backend/templates/service.yaml`

### Deployment validation commands

Run from repository root. Confirm that Minikube, PostgreSQL and its Secret are ready first.

```bash
minikube -p releaseguard-local status
kubectl --context releaseguard-local -n releaseguard get pods,pvc,secret

helm lint helm/releaseguard-backend

helm template releaseguard-api helm/releaseguard-backend \
  --namespace releaseguard \
  > /tmp/releaseguard-backend-rendered.yaml

minikube -p releaseguard-local image load releaseguard-backend:0.1.0

minikube -p releaseguard-local image ls | grep releaseguard-backend

helm upgrade --install releaseguard-api helm/releaseguard-backend \
  --namespace releaseguard \
  --kube-context releaseguard-local \
  --wait --timeout 5m

kubectl --context releaseguard-local -n releaseguard \
  get deployments,pods,services

helm list --kube-context releaseguard-local -n releaseguard
```

For local development, `IfNotPresent` permits Kubernetes to run the locally loaded image. For AKS, publish versioned images to Azure Container Registry and configure the Helm image repository and tag through the deployment pipeline.

### HTTP smoke testing

Open a separate terminal and keep port forwarding active:

```bash
kubectl --context releaseguard-local -n releaseguard \
  port-forward service/releaseguard-api-backend 18000:8000
```

From a second terminal:

```bash
curl -i http://127.0.0.1:18000/health
curl -i http://127.0.0.1:18000/ready
```

Observed results: both HTTP 200; `/health` returned `{"status":"healthy"}`; `/ready` returned `{"status":"ready","database":"connected"}`. Backend and PostgreSQL pods were each 1/1 Running, with zero restarts. This verifies Kubernetes Service routing and application-to-PostgreSQL connectivity at the time tested.

### Security and operational decisions

- PostgreSQL is internal to Kubernetes; it is not exposed with a public Service.
- Database credentials originate from an existing Kubernetes Secret populated by Sealed Secrets. Plaintext database credentials are not committed.
- The backend runs without root privileges, disables privilege escalation, drops Linux capabilities and uses the RuntimeDefault seccomp profile.
- The chart defines liveness and readiness checks and CPU/memory requests and limits.
- PostgreSQL persistence was tested across Pod recreation. A 5Gi PVC was bound.
- The Sealed Secrets encryption key is controller-specific. A manifest encrypted with the local controller key cannot automatically be decrypted by a separately installed AKS controller.
- Minikube testing does not establish AKS deployment readiness, disaster recovery or production compliance.

### Findings and open work

- Trivy identified image vulnerabilities; fixes and enforcement are deferred to the security-hardening phase.
- PostgreSQL Helm scanning reported HIGH misconfigurations, including container security context and read-only-root-filesystem gaps; remediation remains open.
- Pytest test cases and automated quality gates are not implemented yet. Ruff, Pytest, Trivy, Docker build and image publishing belong to the next CI phase.
- Backend deployment to Azure AKS, Azure Container Registry integration, approval-gated application CD and production hardening remain pending.

### Git evidence

Backend and Helm implementation was validated locally, then submitted in GitHub PR #14 and squash-merged to `main` as commit `97ddffe`. The PostgreSQL Helm deployment was previously merged as commit `b100f2d`.


## 7. Current implementation roadmap (supersedes historical pending notes above)

| Area | Status at 23 December 2026 | Next proof or action |
|---|---|---|
| GitHub, Terraform bootstrap and Dev remote state | Implemented | Preserve state integrity and PR evidence |
| Azure DevOps WIF, variable group and Terraform saved-plan approval | Implemented | Capture identity boundary and approval behavior |
| Dev AKS, ACR, restricted API, ingress, gateway TLS | Implemented and previously verified | Repeat smoke tests before interviews |
| FastAPI backend, Vite frontend, PostgreSQL, Sealed Secrets | Deployed and Pods previously verified Running | Trace image version and deployment provenance |
| Backend and frontend CI, application and platform CD | YAML committed and deployments previously validated | Audit branch/PR triggers, approval, image promotion and rollback |
| Vulnerability scanning and blocking policy | Trivy image reporting present; blocking gates not yet implemented | Test deliberate policy failures and document remediation |
| Incident response, release rollback, operational runbooks | Not yet evidenced end to end | Run controlled failure and recovery scenarios |
| Azure Monitor / Container Insights | Removed and verified | No additional monitoring tasks while paused |
| Self-hosted Prometheus / Grafana | Paused; not deployed | Revisit only on explicit decision |
| Prod private connectivity, HA/DR | Designed / deferred | Do not claim provisioned production infrastructure |
| Comprehensive security hardening | Final implementation phase | Complete only after delivery exercises, with validated controls |

## 8. References and maintenance

- Azure landing zones: https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/
- AKS baseline: https://learn.microsoft.com/en-us/azure/architecture/reference-architectures/containers/aks/baseline-aks
- Azure Verified Modules: https://azure.github.io/Azure-Verified-Modules/
- Terraform Azure backend: https://developer.hashicorp.com/terraform/language/backend/azurerm

After each validated milestone, update commands, expected outputs, decisions, troubleshooting, costs, open risks and phase status. Historical section-level claims such as 'application delivery pending' describe their original milestone only and are superseded by the current status above. Phase 4 evidence records the observed deployment and Kubernetes connectivity checks, not an independent production audit. Commit documentation with the corresponding implementation or a separate documentation commit. Do not mark future work completed. This edition reconstructs the implementation from the recorded conversation; code examples are functionally intended equivalents with shortened descriptions and generic placeholders, not an independently tested copy of the repository. Check the committed code for exact implementation details.
