# Terraform Interview — Quick Revision Guide
**Lead DevOps / DevSecOps | Enterprise DevSecOps Azure AKS | December 2026**

**Interview pattern:** Problem → correct Terraform feature/command → plan/check → approval. Short spoken answers; snippets are illustrative. Never run state-changing commands on the live Dev AKS environment solely for practice.

## How to revise
- **Quick review:** Read Q1–Q24 and the memory card first (existing guide).
- **Original mock interview:** Practice M1–M15 below (each question restated with a one-line answer).
- **Practical revision + retest:** Practice R1–R20 below, including key mistakes from spoken answers.
- **Additional foundation questions:** F1–F15 for bootstrap, auth, modules, tests and safe delivery.
- Answers are intentionally short; code is illustrative, not a live-change instruction.
- This consolidates all identifiable question topics from the preparation, mocks and retests. Exact wording from some earlier eight-batch questions isn't fully retrievable, so those are grouped as topic-faithful foundation questions instead of claimed verbatim transcripts.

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

---

# Expanded interview question bank (mock tests + practice retests)

**Note:** The initial 24 topics above remain the fast 5-minute summary. The sections below explicitly cover the 15-question mock, the 15 practical revision questions, retest variants and additional foundation topics without long explanations. Answers are deliberately 1–2 sentences with tiny examples.

## D. Original 15-question Terraform mock — M1–M15

### M1. Explain our Terraform architecture and deployment flow.
**Answer:** Reusable local modules; separate Azure Blob backends; GitHub PR → Azure DevOps fmt/validate/scan/plan → approved apply using WIF.
```bash
terraform plan -out=tfplan
terraform apply tfplan
```

### M2. AKS apply failed midway; what do you do?
**Answer:** Check error, Azure resources and state; fix cause; re-plan. Never destroy everything blindly.
```bash
terraform state list
terraform plan
```

### M3. Remote state is locked but no pipeline is running. Next?
**Answer:** Confirm lock is abandoned, then force-unlock by exact lock ID. Don't remove an active lock.
```bash
terraform force-unlock '<LOCK_ID>'
```

### M4. A resource was changed manually in Azure. How detect drift?
**Answer:** Normal plan compares desired configuration with refreshed reality; refresh-only previews state refresh, not remediation.
```bash
terraform plan -refresh-only
terraform plan
```

### M5. How protect a PostgreSQL admin password from state?
**Answer:** Sensitive only redacts output. Prefer Entra DB auth or provider-supported ephemeral/write-only password handling; WIF protects pipeline identity.
```hcl
sensitive = true  # output redaction only
```

### M6. Rename module.aks to module.kubernetes without AKS replacement.
**Answer:** Use a moved block; update references and verify plan indicates address movement.
```hcl
moved { from = module.aks to = module.kubernetes }
```

### M7. How protect critical resources against accidental destruction?
**Answer:** Use prevent_destroy while configuration exists; Azure CanNotDelete lock can add Azure-side safeguards.
```hcl
lifecycle { prevent_destroy = true }
```

### M8. Pipeline B applies while A waits with saved plan; what happens?
**Answer:** A's saved plan fails as stale. Re-plan, re-review and reapprove; serialize pipeline lifecycle per state.
```bash
terraform plan -out=tfplan
```

### M9. Why is older AzureRM provider still selected?
**Answer:** A compatible version constraint doesn't override the lock file; init -upgrade refreshes selection, then validate and review plan.
```bash
terraform init -upgrade
```

### M10. Remove QA from count-based list: what's the risk?
**Answer:** Numeric indexes shift, possibly replacing Prod. for_each keeps stable environment keys.
```hcl
for_each = toset(["dev", "prod"])
```

### M11. AKS needs subnet RBAC before deployment; what dependency?
**Answer:** References form implicit dependencies; depends_on covers extra role-assignment ordering. Azure RBAC may still need propagation time.
```hcl
depends_on = [azurerm_role_assignment.aks_subnet_network_contributor]
```

### M12. WIF fails AADSTS70021; how diagnose?
**Answer:** Federated credential mismatch: verify service connection, Entra identity, issuer/subject/audience. Contributor doesn't fix authentication.
```text
iss / sub / aud  # compare token and credential
```

### M13. State Blob deleted while Azure resources survive. Recovery?
**Answer:** Freeze applies; restore latest verified Blob version/soft delete; reconcile state and import missed objects.
```bash
terraform state list
terraform plan
```

### M14. Critical Trivy finding but Terraform plan succeeds. Deploy?
**Answer:** For production, block defined severe findings; manage narrow time-bound risk exceptions. A valid plan is not a security pass.
```bash
trivy config --severity HIGH,CRITICAL --exit-code 1 .
```

### M15. Standardize Terraform across 20 teams—where start?
**Answer:** Inventory, pilot versioned modules and state isolation, template pipelines, WIF/RBAC and approvals; onboard via Backstage; measure adoption/time/failures.
```hcl
module "network" { source = "git::https://example.org/modules.git//network?ref=v1.0.0" }
```

## E. Practical scenario revision — R1–R15

### R1. AKS module renamed; plan proposes delete/create. Fix?
**Answer:** Add moved {from,to}, update module references and review plan before approved apply.
```hcl
moved { from = module.aks to = module.kubernetes }
```

### R2. Existing ACR missing from state. Restore?
**Answer:** Get Azure registry ID; confirm address missing; import it and inspect plan.
```bash
terraform import 'module.acr.azurerm_container_registry.this' '<ACR_ID>'
```

### R3. Key Vault address moved into a module via CLI. Command?
**Answer:** Pause competing applies, back up state, use state mv, verify state show and plan.
```bash
terraform state mv 'azurerm_key_vault.main' 'module.keyvault.azurerm_key_vault.this'
```

### R4. WIF AADSTS70021: first checks?
**Answer:** Check correct service connection; federated credential's issuer/subject/audience; Entra identity and tenant. Not a role-scope issue.
```text
iss + sub + aud
```

### R5. WIF works but VNet write gets AuthorizationFailed?
**Answer:** Identify deployment principal, inspect effective RBAC role/scope and assign least privilege. Don't grant subscription Owner.
```text
Microsoft.Network/virtualNetworks/write
```

### R6. state rm AKS, cluster still runs. Next plan and fix?
**Answer:** State entry forgotten; plan proposes creation. Verify Azure ID and re-import, then inspect plan.
```bash
terraform import 'module.aks.azurerm_kubernetes_cluster.this' '<AKS_ID>'
```

### R7. Saved plan A becomes stale after B applies. Correct recovery?
**Answer:** A fails stale plan check; generate, review and approve new plan. Serialize plan-to-apply per backend state.
```bash
terraform plan -out=new.tfplan
```

### R8. AzureRM version locked; safe upgrade?
**Answer:** Review release notes, init -upgrade, validate/plan, commit changed lock file via PR; CI reads lock file.
```bash
terraform init -upgrade
```

### R9. count vs for_each when QA is removed?
**Answer:** count index shifts; for_each uses stable keys. Inspect destroy impact before removing a state container.
```hcl
for_each = toset(["dev", "qa", "prod"])
```

### R10. AKS role assignment ordering vs propagation?
**Answer:** Use references for implicit graph, depends_on for explicit prerequisite; if Azure hasn't propagated RBAC, verify identity/role/scope and retry safely.
```hcl
depends_on = [azurerm_role_assignment.aks_subnet_network_contributor]
```

### R11. Sealed Secrets vs managed Azure database password?
**Answer:** Sealed Secrets is for Kubernetes Secrets. For Flexible Server prefer Entra auth or supported write-only/ephemeral password inputs; sensitive alone isn't enough.
```hcl
sensitive = true  # still may persist in state
```

### R12. ACR public access manually enabled: drift fix?
**Answer:** Plan shows desired correction; refresh-only previews state refresh. Investigate approval, then secure rollback or approved code update.
```bash
terraform plan -refresh-only
terraform plan
```

### R13. Terraform proposes replacing AKS due to property change. Protection?
**Answer:** Inspect ForceNew field; prevent_destroy can block; don't use moved to rename Azure cluster. Evaluate migration if unavoidable.
```hcl
lifecycle { prevent_destroy = true }
```

### R14. Resource block removed despite prevent_destroy; ignore_changes all?
**Answer:** Removing the block removes lifecycle rule; Terraform may destroy. ignore_changes all is not deletion protection and hides drift.
```hcl
lifecycle { ignore_changes = [tags["CostCenter"]] }
```

### R15. Security team takes Key Vault ownership; how safely forget?
**Answer:** Use removed destroy=false, review forget-not-destroy plan, apply, then receiving team imports into its state.
```hcl
removed { from = module.keyvault.azurerm_key_vault.this lifecycle { destroy = false } }
```

## F. Final short retests — T1–T10

### T1. Retest: accidental ACR state rm—what happened?
**Answer:** Only registry's state association disappeared. Azure ACR remains; plan wants creation; import existing ID and inspect plan.
```bash
terraform import 'module.acr.azurerm_container_registry.this' '<ACR_ID>'
```

### T2. Retest: old saved plan after state changes?
**Answer:** Apply fails with Saved plan is stale; create, review, reapprove a fresh plan. Enforce pipeline serialization.
```bash
terraform plan -out=tfplan
```

### T3. Retest: deleted AKS block with prevent_destroy?
**Answer:** Protection disappears with resource config; plan proposes delete. Add Azure-side protection and PR/plan approval gates.
```hcl
lifecycle { prevent_destroy = true }
```

### T4. Retest: AADSTS70021 vs RBAC?
**Answer:** Issuer, subject or audience doesn't match the Entra federated credential. Contributor cannot fix this authentication failure.
```text
AADSTS70021 = federation mismatch
```

### T5. Retest: transfer managed Key Vault?
**Answer:** removed block with destroy=false, plan shows forget, then apply; receiving team imports. No Azure deletion.
```hcl
removed { from = module.keyvault.azurerm_key_vault.this lifecycle { destroy = false } }
```

### T6. Short retest: state rm after ACR already exists?
**Answer:** Terraform proposes new ACR because state lost record; import existing ACR ID; check subsequent plan.
```bash
terraform state list
terraform plan
```

### T7. Short retest: plan A vs pipeline B?
**Answer:** Saved plan A is stale because B changed state; rerun plan, approval and apply; protect concurrency.
```bash
terraform apply tfplan  # fails if state changed
```

### T8. Short retest: prevent_destroy after deleting whole block?
**Answer:** No protection remains, so Terraform proposes deletion; add Azure CanNotDelete/PR/approval safeguards.
```hcl
prevent_destroy = true  # only when configured
```

### T9. Short retest: WIF issuer/subject/audience?
**Answer:** Compare all 3 token claims with the Entra credential and confirm service connection/identity. Contributor won't help.
```text
iss / sub / aud
```

### T10. Short retest: removed block syntax?
**Answer:** Use removed with destroy=false, confirm forget-not-destroy plan and receiving team's import.
```hcl
lifecycle { destroy = false }
```

## G. Earlier foundation / batch-topic questions — F1–F15

### F1. What does terraform init do?
**Answer:** Initializes backend and installs selected provider/module dependencies. With a lock file, normal init retains recorded provider selections.
```bash
terraform init -lockfile=readonly
```

### F2. What do fmt, validate, plan and apply each do?
**Answer:** fmt checks style; validate checks configuration; plan previews changes; apply executes reviewed changes.
```bash
terraform fmt -check -recursive
terraform validate
terraform plan
```

### F3. Why bootstrap Terraform backend separately?
**Answer:** Backend storage must exist before Dev can initialize. Provision bootstrap with its own state, then point Dev at Azure Blob.
```hcl
container_name = "dev"
```

### F4. Why separate bootstrap, Dev and Prod state?
**Answer:** Limits blast radius, access and concurrent operations across environments. Separate containers/keys and identities.
```hcl
key = "dev.tfstate"
```

### F5. How does Azure Blob lock Terraform state?
**Answer:** Backend obtains an Azure Blob lease during state operations; don't bypass a valid lock.
```bash
terraform plan -lock-timeout=60s
```

### F6. How do you secure remote state?
**Answer:** Azure AD data-plane RBAC, least privilege, encrypted storage, private/restricted access as feasible, versioning and retention; treat state as secret-bearing.
```hcl
use_azuread_auth = true
```

### F7. Why use Terraform modules?
**Answer:** Reuse tested standard resources and inputs; reduce drift and duplication. Pin released versions for shared module libraries.
```hcl
module "aks" { source = "../../modules/aks" }
```

### F8. variables vs locals vs outputs?
**Answer:** Variables accept external inputs; locals name computed values; outputs expose selected results.
```hcl
locals { env = "dev" }
```

### F9. Data source vs resource?
**Answer:** A resource manages lifecycle; a data source reads an existing object without creating it.
```hcl
data "azurerm_client_config" "current" {}
```

### F10. What is state drift vs code change?
**Answer:** Drift originates outside Terraform; code change changes desired configuration. Use plan and context before reconciling.
```bash
terraform plan
```

### F11. Is terraform apply safe after a failed plan?
**Answer:** No. Review the latest plan and state first; resolve errors and check whether proposed replacements or destructive changes are expected.
```bash
terraform plan
```

### F12. What is WIF in our Azure DevOps Terraform pipeline?
**Answer:** Azure DevOps OIDC token is exchanged for Entra access token; avoids stored SP client secret. RBAC then authorizes Azure actions.
```bash
ARM_USE_OIDC=true
```

### F13. How do Terraform backend and provider authenticate?
**Answer:** Backend needs rights to the state Blob; provider needs rights to target Azure resources. WIF principal must have each appropriate scope.
```bash
ARM_USE_AZUREAD=true
```

### F14. What are Terraform workspaces vs separate environment directories?
**Answer:** Workspaces partition state for same configuration; separate root directories allow clearer environment-specific stacks. Our project uses separate environment roots.
```text
terraform/environments/dev/
```

### F15. How do you test Terraform modules?
**Answer:** Use terraform test where implemented; CI fmt/validate/scans, plan and approvals. Don't claim tests exist without actual test files.
```bash
terraform test
```

## 30-second rescue checklist

- **State missing, Azure exists:** import.
- **State address renamed:** moved (or controlled state mv).
- **Keep Azure, stop management:** removed + destroy=false.
- **Azure state Blob deleted:** recover verified version, reconcile.
- **Saved plan old:** stale → fresh plan, reapprove.
- **AKS replacement:** identify forcing field, prevent_destroy/approval; moved does not rename Azure.
- **WIF AADSTS70021:** issuer / subject / audience; not Contributor.
- **ARM AuthorizationFailed:** principal / role / scope.
- **Drift:** refresh-only previews state update; normal plan reconciles code.
- **Security:** sensitive redacts only; WIF protects pipeline auth; use supported secret handling.

**Practice rule:** Speak 3 sentences: *what happens → exact operation → verify safe plan.*
