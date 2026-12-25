# Terraform Interview — Quick Revision Guide
**Lead DevOps / DevSecOps | Enterprise DevSecOps Azure AKS | December 2026**

**Interview pattern:** Problem → correct Terraform feature/command → plan/check → approval. Short spoken answers; snippets are illustrative. Never run state-changing commands on the live Dev AKS environment solely for practice.

## A. Terraform State & Resource Management

### 1. What is Terraform state?
**Answer:** State maps Terraform resource addresses to real Azure resources. Without correct state, Terraform may propose duplicate creation or deletion.
```bash
terraform state list
terraform state show 'module.aks.azurerm_kubernetes_cluster.this'
```

### 2. What happens after `terraform state rm`?
**Answer:** It forgets that resource but does **not** delete Azure infrastructure. If code still declares it, the next plan normally proposes creation. Import the existing object to recover.
```bash
terraform state rm 'module.acr.azurerm_container_registry.this'
terraform import 'module.acr.azurerm_container_registry.this' '<EXISTING_ACR_ID>'
terraform plan
```

### 3. When do you use `terraform import`?
**Answer:** When an Azure resource already exists but is not tracked at its Terraform address. Verify Azure ID → import → inspect plan; import does not create the resource.
```hcl
import {
  to = module.acr.azurerm_container_registry.this
  id = "<EXISTING_ACR_ID>"
}
```
**Note:** Configuration generation is separate and only occurs with a supported `-generate-config-out` workflow. Existing module code needs no generation.

### 4. What is a `moved` block?
**Answer:** It changes a Terraform **address**, not the Azure resource's real name. Use it when renaming `module.aks` to `module.kubernetes`; verify the plan shows moves, not replacement.
```hcl
moved {
  from = module.aks
  to   = module.kubernetes
}
```

### 5. What is `terraform state mv`?
**Answer:** It directly changes a tracked resource's state address without changing Azure infrastructure. Coordinate a deployment freeze and inspect the resulting state and plan. Prefer a `moved` block for normal PR-reviewed refactoring.
```bash
terraform state mv 'azurerm_key_vault.main' 'module.keyvault.azurerm_key_vault.this'
terraform plan
```

### 6. How do you stop managing Key Vault without deleting it?
**Answer:** Remove the managed declaration and add a `removed` block with `destroy = false`. Plan shows **forget, not destroy**. Apply the reviewed change; the receiving team imports it into its state.
```hcl
removed {
  from = module.keyvault.azurerm_key_vault.this
  lifecycle { destroy = false }
}
```

### 7. Deleted state Blob—what next?
**Answer:** Pause applies; restore the latest **verified** Azure Blob version/soft-deleted object; check `state list` and `plan`. If no good backup exists, reconstruct missing associations with controlled imports. Don't blindly overwrite newer valid state.
```bash
terraform state list
terraform plan
```

### 8. What does an abandoned state lock require?
**Answer:** First confirm no pipeline or engineer is running Terraform. Only then use the recorded lock ID to force-unlock; never unlock an active writer.
```bash
terraform force-unlock '<LOCK_ID>'
```

### 9. What happens when a saved plan becomes stale?
**Answer:** If Pipeline B changes remote state after Pipeline A saved its plan, A fails with **Saved plan is stale**. Replan, review, reapprove. Serialize plan → approval → apply for each state; Blob lease locking alone does not cover approval waiting time.
```bash
terraform plan -out=tfplan
terraform apply tfplan
```

### 10. What is drift and `-refresh-only`?
**Answer:** Drift means Azure differs from recorded/configured values. `plan -refresh-only` proposes **state updates** to reflect Azure; normal `plan` evaluates changes to reconcile Azure with code. Investigate the manual change before approval.
```bash
terraform plan -refresh-only
terraform plan
```

## B. Safety, Lifecycle & Dependencies

### 11. What does `prevent_destroy` protect?
**Answer:** It blocks a Terraform plan that destroys/replaces a resource **while the rule is configured**. Deleting the entire resource block deletes the rule too, so Terraform can propose destruction.
```hcl
lifecycle { prevent_destroy = true }
```
**Extra layers:** PR reviews, destructive-plan checks, approvals; consider Azure `CanNotDelete` locks with operational impact assessment.

### 12. What is `ignore_changes`? Does `all` prevent deletion?
**Answer:** It tells Terraform to ignore drift in specified attributes during updates; it is **not** an address rename or deletion safeguard. `ignore_changes = all` can hide important drift and does not protect a deleted resource block.
```hcl
lifecycle { ignore_changes = [tags["CostCenter"]] }
```

### 13. Why does a plan say `-/+` / forces replacement?
**Answer:** The provider cannot update that property in place. Investigate the exact field; a `moved` block only changes Terraform addresses and **cannot** rename an actual AKS cluster. Stop unexpected replacement and plan an approved migration if truly required.
```text
-/+ azurerm_kubernetes_cluster.this  # forces replacement
```

### 14. Implicit vs explicit dependencies?
**Answer:** Terraform infers dependencies from references. Use `depends_on` only when an extra ordering requirement is not implied—for example, AKS must wait for its subnet Network Contributor role assignment. An assignment's completion does **not** guarantee Azure RBAC has propagated.
```hcl
depends_on = [azurerm_role_assignment.aks_subnet_network_contributor]
```

### 15. `count` vs `for_each` for Dev/QA/Prod?
**Answer:** `count` gives numeric addresses; removing QA can shift Prod's index. `for_each` uses stable names, so deleting QA does not rename the other resource addresses.
```hcl
for_each = toset(["dev", "qa", "prod"])
# state["dev"], state["qa"], state["prod"]
```

## C. Providers, Pipelines & Security

### 16. Why doesn't `terraform init` upgrade AzureRM?
**Answer:** `~> 4.0` allows 4.x releases, but `.terraform.lock.hcl` pins the selected build. Use `init -upgrade`, check release notes and plan, commit the reviewed lock file; CI uses read-only lock mode.
```bash
terraform init -upgrade
terraform validate
terraform plan
# CI: terraform init -lockfile=readonly
```

### 17. WIF error `AADSTS70021`—what to check?
**Answer:** Entra cannot find a matching federated credential. Check Azure DevOps service connection, its linked identity and exact OIDC **issuer, subject, audience**. Giving Contributor doesn't fix federation authentication.
```text
AADSTS70021 → issuer / subject / audience mismatch
```

### 18. `AuthorizationFailed` after WIF succeeds?
**Answer:** Identity authenticated but has insufficient rights. Verify principal, required operation (e.g., VNet write), effective role and **scope**. Grant least privilege—not subscription Owner.
```bash
az role assignment list --assignee-object-id '<PRINCIPAL_ID>' --all -o table
```

### 19. How to protect a managed PostgreSQL password?
**Answer:** `sensitive = true` redacts output but does **not** necessarily keep a password out of state. Prefer Microsoft Entra database authentication where applicable; otherwise use supported ephemeral/write-only provisioning and secure Key Vault access. WIF protects pipeline authentication, not automatically database secrets.
```hcl
variable "db_password" {
  type      = string
  sensitive = true  # redaction, NOT state exclusion
}
```
**Project distinction:** Our Kubernetes PostgreSQL uses Sealed Secrets, which is different from Azure PostgreSQL Flexible Server.

### 20. How should Terraform security scanning work?
**Answer:** Dev POC may report findings, but production should block defined high/critical misconfigurations. Exceptions require scoped, documented, expiring risk acceptance; an approval alone isn't a security gate.
```bash
# Report-only
trivy config --severity HIGH,CRITICAL --exit-code 0 .
# Blocking
trivy config --severity HIGH,CRITICAL --exit-code 1 .
```

### 21. What is your Terraform architecture for our project?
**Answer:** Reusable networking/AKS/ACR/Key Vault modules; isolated Dev state in Azure Blob; GitHub PRs; Azure DevOps fmt → validate → scan → plan → approved apply; WIF authentication and scoped RBAC. Dev first, Prod designed separately—not deployed.
```hcl
backend "azurerm" {
  container_name   = "dev"
  key              = "dev.tfstate"
  use_azuread_auth = true
  # Other backend settings...
}
```

### 22. How to scale Terraform to 20 teams?
**Answer:** Standardize versioned modules, isolated state and pipeline templates; WIF + least-privilege RBAC, review gates and Backstage onboarding. Pilot with 2–3 teams, then measure adoption, provisioning time, failures and manual changes.
```hcl
module "networking" {
  source = "git::https://example.org/platform/modules.git//networking?ref=v1.2.0"
  # Approved module inputs...
}
```

### 23. How to recover a partial AKS `apply` failure?
**Answer:** Never blindly destroy. Inspect Azure and Terraform state, identify the failed resource, fix the error and rerun a reviewed plan. Terraform records successfully completed resources when possible.
```bash
terraform state list
terraform plan
```

### 24. How to automate Terraform testing?
**Answer:** In PR/CI: `fmt -check`, `init -lockfile=readonly`, `validate`, IaC scan and reviewed plan; use `terraform test` for module tests where authored. Gate apply behind approval. **Do not claim tests exist unless implemented.**
```bash
terraform fmt -check -recursive
terraform init -lockfile=readonly
terraform validate
terraform plan
```

## Last-minute 60-second memory card

| Trigger | Short response |
|---|---|
| `state rm` | Forget existing Azure object → import to regain control |
| `moved` | Rename Terraform address without Azure rename |
| `state mv` | Move address directly in state |
| `import` | Existing Azure object → start tracking |
| `removed { destroy=false }` | Stop tracking; leave Azure object |
| Deleted Blob | Recover verified version; reconcile state |
| Stale saved plan | Fails; replan → review → approve |
| `prevent_destroy` | Blocks planned deletion while rule exists |
| `ignore_changes` | Ignore selected attribute drift, not deletion |
| `-/+` | Provider requires replacement; investigate |
| `for_each` | Stable string keys |
| `depends_on` | Explicit ordering, not RBAC propagation |
| `AADSTS70021` | OIDC issuer + subject + audience |
| `AuthorizationFailed` | Role + principal + scope |
| `sensitive=true` | Redacts output; may still store secret in state |
| `init -upgrade` | Re-select compatible provider; update lock file |
| `refresh-only` | Examine/record Azure changes in state, not remediate |

**Five-second interview template:** “The issue is __. I would use __. I would verify with `terraform plan`, then apply only after approval.”

## Source references
- https://developer.hashicorp.com/terraform/language/state/remove
- https://developer.hashicorp.com/terraform/language/block/moved
- https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle
- https://developer.hashicorp.com/terraform/cli/commands/state/rm
- https://developer.hashicorp.com/terraform/cli/commands/init
- https://learn.microsoft.com/en-us/azure/devops/pipelines/release/convert-service-connections
