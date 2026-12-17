# DevSecOps Guide
## End-to-End Enterprise Implementation

**Version:** 0.3 | **Status:** Phases 1–3 technically validated; Dev infrastructure pending

## How to use this guide

Each phase explains what we built, why we chose it, how to reproduce it, how to validate it, and how to explain it in an interview. Keep implementation steps practical and architecture explanations short. Treat planned features as planned, not as achievements. Use the code blocks as a hands-on reference and the interview sections for revision.

## 1. Purpose and architecture

Build a reproducible Azure DevSecOps platform using GitHub, Azure DevOps YAML pipelines, Terraform, AKS, ACR, Key Vault, Docker, Helm, SonarQube, Trivy, Prometheus, Grafana and Azure Monitor. The sample application will use FastAPI, a frontend and PostgreSQL. This is a learning environment, not a production-certified landing zone.

Design Dev and Prod together, deploy Dev first. Use reusable Terraform modules, separate state, federated pipeline identities and build-once/deploy-many image digests. Keep the monthly subscription budget at INR 2,000 for the lab; budget alerts are not spending caps. AKS may exceed this budget if left running.

| Network | Dev | Prod (planned) |
|---|---|---|
| VNet | 10.10.0.0/16 | 10.20.0.0/16 |
| AKS subnet | 10.10.1.0/24 | 10.20.1.0/24 |
| Pod CIDR | 10.100.0.0/16 | 10.101.0.0/16 |
| Service CIDR | 10.200.0.0/16 | 10.201.0.0/16 |
| DNS service IP | 10.200.0.10 | 10.201.0.10 |
| API access | Restricted public, solution pending | Private |

Reserve 10.0.0.0/16 for a future hub. Plan Azure CNI Overlay with Cilium, Entra RBAC, no public node IPs, workload identity and network policies. Private endpoints, WAF, HA and DR are production design tasks. Do not expose the AKS API to all IPs as a workaround for hosted-agent access.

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

See [the interview guide](devsecops-interview-guide.md) for short answers covering Phases 1–3. Remaining work: restrict classic pipeline creation and verify resource permissions, implement blocking security gates and private connectivity, resolve AKS API access for hosted agents, add monitoring, and design apply approvals and privileges. Public storage endpoint remains a lab exception; production is blocked until addressed. No new Azure resources were required for Phase 3.

## 6. Remaining implementation roadmap

| Phase | Scope | Status |
|---|---|---|
| 1 | Repository and tools | Completed |
| 2 | Bootstrap, remote state, budget | Completed; security debt open |
| 3 | Azure DevOps private project, GitHub integration, hosted agent entitlement, WIF, least-privilege RBAC, bootstrap pipeline | Completed (plan-only) |
| 4 | Dev VNet, AKS, ACR, Key Vault, reusable Terraform modules | Pending |
| 5 | FastAPI, frontend, PostgreSQL, Docker | Pending |
| 6 | CI, tests, SonarQube, Trivy, immutable images | Pending |
| 7 | Helm, CD, approvals, rollback | Pending |
| 8 | Azure Monitor, Prometheus, Grafana, storage diagnostics | Pending |
| 9 | Security hardening and end-to-end validation | Pending |
| 10 | Production private connectivity, HA, DR and governance | Pending |

## 7. References and maintenance

- Azure landing zones: https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/
- AKS baseline: https://learn.microsoft.com/en-us/azure/architecture/reference-architectures/containers/aks/baseline-aks
- Azure Verified Modules: https://azure.github.io/Azure-Verified-Modules/
- Terraform Azure backend: https://developer.hashicorp.com/terraform/language/backend/azurerm

After each validated milestone, update commands, expected outputs, decisions, troubleshooting, costs, open risks and phase status. Commit documentation with the corresponding implementation or a separate documentation commit. Do not mark future work completed. This edition reconstructs the implementation from the recorded conversation; code examples are functionally intended equivalents with shortened descriptions and generic placeholders, not an independently tested copy of the repository. Check the committed code for exact implementation details.
