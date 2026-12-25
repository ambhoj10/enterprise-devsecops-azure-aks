# Terraform Interview — Concept Revision Guide
**Lead DevOps / DevSecOps | Enterprise DevSecOps Azure AKS | December 2026**

**Interview pattern:** Define the concept → explain why/how it works → show the smallest example → say how you would verify it. **Read the Answer to memorize; read Concept explained to understand.** Short spoken answers; snippets are illustrative. Never run state-changing commands on the live Dev AKS environment solely for practice.

## How to revise
- **Quick review:** Read Q1–Q24 and the memory card first (existing guide).
- **Original mock interview:** Practice M1–M15 below (each question with an interview answer and a short concept explanation).
- **Practical revision + retest:** Practice R1–R20 below, including key mistakes from spoken answers.
- **Additional foundation questions:** F1–F15 for bootstrap, auth, modules, tests and safe delivery.
- Answers use short interview-ready wording followed by a practical why/how explanation; code is illustrative, not a live-change instruction.
- This consolidates all identifiable question topics from the preparation, mocks and retests. Exact wording from some earlier eight-batch questions isn't fully retrievable, so those are grouped as topic-faithful foundation questions instead of claimed verbatim transcripts.

## A. Terraform State & Resource Management

### 1. What is Terraform state?
**Answer:** State maps Terraform resource addresses to real Azure resources. Without correct state, Terraform may propose duplicate creation or deletion.

**Concept explained:** Terraform uses the state file to remember that a particular HCL resource maps to a specific Azure resource ID. The code says what should exist; state says what Terraform currently manages.
```bash
terraform state list
terraform state show 'module.aks.azurerm_kubernetes_cluster.this'
```

### 2. What happens after `terraform state rm`?
**Answer:** It forgets that resource but does **not** delete Azure infrastructure. If code still declares it, the next plan normally proposes creation. Import the existing object to recover.

**Concept explained:** Think of `state rm` as deleting a contact from an address book, not deleting the actual person. The remote state file remains; only the selected record is forgotten.
```bash
terraform state rm 'module.acr.azurerm_container_registry.this'
terraform import 'module.acr.azurerm_container_registry.this' '<EXISTING_ACR_ID>'
terraform plan
```

### 3. When do you use `terraform import`?
**Answer:** When an Azure resource already exists but is not tracked at its Terraform address. Verify Azure ID → import → inspect plan; import does not create the resource.

**Concept explained:** Import reattaches an already-running resource to an address in your Terraform configuration. The configuration must still describe that resource, or a later plan can propose changes.
```hcl
import {
  to = module.acr.azurerm_container_registry.this
  id = "<EXISTING_ACR_ID>"
}
```
**Note:** Configuration generation is separate and only occurs with a supported `-generate-config-out` workflow. Existing module code needs no generation.

### 4. What is a `moved` block?
**Answer:** It changes a Terraform **address**, not the Azure resource's real name. Use it when renaming `module.aks` to `module.kubernetes`; verify the plan shows moves, not replacement.

**Concept explained:** Two addresses can refer to the same existing Azure object. A `moved` block tells Terraform that an address was renamed so it should retain the same state association.
```hcl
moved {
  from = module.aks
  to   = module.kubernetes
}
```

### 5. What is `terraform state mv`?
**Answer:** It directly changes a tracked resource's state address without changing Azure infrastructure. Coordinate a deployment freeze and inspect the resulting state and plan. Prefer a `moved` block for normal PR-reviewed refactoring.

**Concept explained:** `state mv` changes state immediately, unlike a declarative `moved` block that is reviewed in code. Ensure the old address exists, new address is appropriate and no other deployment touches that state.
```bash
terraform state mv 'azurerm_key_vault.main' 'module.keyvault.azurerm_key_vault.this'
terraform plan
```

### 6. How do you stop managing Key Vault without deleting it?
**Answer:** Remove the managed declaration and add a `removed` block with `destroy = false`. Plan shows **forget, not destroy**. Apply the reviewed change; the receiving team imports it into its state.

**Concept explained:** Deleting a resource block alone normally means “destroy this managed object.” A `removed` block explicitly means “forget this object,” and `destroy = false` says to leave the real Azure object untouched.
```hcl
removed {
  from = module.keyvault.azurerm_key_vault.this
  lifecycle { destroy = false }
}
```

### 7. Deleted state Blob—what next?
**Answer:** Pause applies; restore the latest **verified** Azure Blob version/soft-deleted object; check `state list` and `plan`. If no good backup exists, reconstruct missing associations with controlled imports. Don't blindly overwrite newer valid state.

**Concept explained:** Versioning or soft delete lets you retrieve an earlier version of the *whole state blob*. Check for valid changes after that version so restoration does not accidentally lose newer resources from state.
```bash
terraform state list
terraform plan
```

### 8. What does an abandoned state lock require?
**Answer:** First confirm no pipeline or engineer is running Terraform. Only then use the recorded lock ID to force-unlock; never unlock an active writer.

**Concept explained:** The Azure Blob backend uses a lease for state locking. A lingering lock may be safe to clear only after you confirm the associated Terraform operation is no longer running.
```bash
terraform force-unlock '<LOCK_ID>'
```

### 9. What happens when a saved plan becomes stale?
**Answer:** If Pipeline B changes remote state after Pipeline A saved its plan, A fails with **Saved plan is stale**. Replan, review, reapprove. Serialize plan → approval → apply for each state; Blob lease locking alone does not cover approval waiting time.

**Concept explained:** A saved `.tfplan` includes the state snapshot it was built against. Terraform does not silently replan at apply time; it rejects a plan made before another successful state change.
```bash
terraform plan -out=tfplan
terraform apply tfplan
```

### 10. What is drift and `-refresh-only`?
**Answer:** Drift means Azure differs from recorded/configured values. `plan -refresh-only` proposes **state updates** to reflect Azure; normal `plan` evaluates changes to reconcile Azure with code. Investigate the manual change before approval.

**Concept explained:** A normal plan tries to converge Azure to the declared code. A refresh-only plan instead proposes updating Terraform's understanding of Azure without planning infrastructure remediation.
```bash
terraform plan -refresh-only
terraform plan
```

## B. Safety, Lifecycle & Dependencies

### 11. What does `prevent_destroy` protect?
**Answer:** It blocks a Terraform plan that destroys/replaces a resource **while the rule is configured**. Deleting the entire resource block deletes the rule too, so Terraform can propose destruction.

**Concept explained:** The lifecycle rule is part of the resource's configuration. If the entire resource declaration is removed, that rule is gone; an independent Azure deletion lock may provide another layer, but can affect AKS operations.
```hcl
lifecycle { prevent_destroy = true }
```
**Extra layers:** PR reviews, destructive-plan checks, approvals; consider Azure `CanNotDelete` locks with operational impact assessment.

### 12. What is `ignore_changes`? Does `all` prevent deletion?
**Answer:** It tells Terraform to ignore drift in specified attributes during updates; it is **not** an address rename or deletion safeguard. `ignore_changes = all` can hide important drift and does not protect a deleted resource block.

**Concept explained:** For example, if a tag is legitimately maintained by another service, Terraform can ignore changes to that tag. Ignoring all attributes can conceal real configuration drift and is not a deletion safeguard.
```hcl
lifecycle { ignore_changes = [tags["CostCenter"]] }
```

### 13. Why does a plan say `-/+` / forces replacement?
**Answer:** The provider cannot update that property in place. Investigate the exact field; a `moved` block only changes Terraform addresses and **cannot** rename an actual AKS cluster. Stop unexpected replacement and plan an approved migration if truly required.

**Concept explained:** `-/+` means a property requires a replacement rather than an in-place update. Changing the `name` of a real Azure AKS cluster is not the same as renaming Terraform's module address.
```text
-/+ azurerm_kubernetes_cluster.this  # forces replacement
```

### 14. Implicit vs explicit dependencies?
**Answer:** Terraform infers dependencies from references. Use `depends_on` only when an extra ordering requirement is not implied—for example, AKS must wait for its subnet Network Contributor role assignment. An assignment's completion does **not** guarantee Azure RBAC has propagated.

**Concept explained:** Terraform forms a graph from references such as a subnet ID. Extra requirements, such as “role assignment must complete before AKS,” need `depends_on`; Azure permission propagation can still lag.
```hcl
depends_on = [azurerm_role_assignment.aks_subnet_network_contributor]
```

### 15. `count` vs `for_each` for Dev/QA/Prod?
**Answer:** `count` gives numeric addresses; removing QA can shift Prod's index. `for_each` uses stable names, so deleting QA does not rename the other resource addresses.

**Concept explained:** With `count`, `qa` at index 1 and `prod` at index 2 may shift when QA is removed. With `for_each`, keys `qa` and `prod` are stable, so removing QA does not alter Prod's Terraform address.
```hcl
for_each = toset(["dev", "qa", "prod"])
# state["dev"], state["qa"], state["prod"]
```

## C. Providers, Pipelines & Security

### 16. Why doesn't `terraform init` upgrade AzureRM?
**Answer:** `~> 4.0` allows 4.x releases, but `.terraform.lock.hcl` pins the selected build. Use `init -upgrade`, check release notes and plan, commit the reviewed lock file; CI uses read-only lock mode.

**Concept explained:** The constraint describes which provider versions *may* be selected, while `.terraform.lock.hcl` records which version *was* selected. Upgrade intentionally, review behavior changes and commit the new lock file.
```bash
terraform init -upgrade
terraform validate
terraform plan
# CI: terraform init -lockfile=readonly
```

### 17. WIF error `AADSTS70021`—what to check?
**Answer:** Entra cannot find a matching federated credential. Check Azure DevOps service connection, its linked identity and exact OIDC **issuer, subject, audience**. Giving Contributor doesn't fix federation authentication.

**Concept explained:** Azure DevOps supplies an OIDC assertion to Entra. Entra must find a federated credential with matching `iss`, `sub` and `aud`; a role assignment cannot fix a failed token exchange.
```text
AADSTS70021 → issuer / subject / audience mismatch
```

### 18. `AuthorizationFailed` after WIF succeeds?
**Answer:** Identity authenticated but has insufficient rights. Verify principal, required operation (e.g., VNet write), effective role and **scope**. Grant least privilege—not subscription Owner.

**Concept explained:** The identity has already proven who it is; the Azure API denies the requested action. Check whether the correct principal has a role permitting that action at the target resource or inherited scope.
```bash
az role assignment list --assignee-object-id '<PRINCIPAL_ID>' --all -o table
```

### 19. How to protect a managed PostgreSQL password?
**Answer:** `sensitive = true` redacts output but does **not** necessarily keep a password out of state. Prefer Microsoft Entra database authentication where applicable; otherwise use supported ephemeral/write-only provisioning and secure Key Vault access. WIF protects pipeline authentication, not automatically database secrets.

**Concept explained:** `sensitive` hides normal output, not all stored copies of a password. For a managed Azure database, prefer supported identity-based auth or provider-supported write-only inputs; Kubernetes Sealed Secrets solve a different problem.
```hcl
variable "db_password" {
  type      = string
  sensitive = true  # redaction, NOT state exclusion
}
```
**Project distinction:** Our Kubernetes PostgreSQL uses Sealed Secrets, which is different from Azure PostgreSQL Flexible Server.

### 20. How should Terraform security scanning work?
**Answer:** Dev POC may report findings, but production should block defined high/critical misconfigurations. Exceptions require scoped, documented, expiring risk acceptance; an approval alone isn't a security gate.

**Concept explained:** Terraform syntax validity is not security compliance. A report-only scanner records findings; a blocking scan fails the pipeline for a policy-defined severity unless a narrowly reviewed exception applies.
```bash
# Report-only
trivy config --severity HIGH,CRITICAL --exit-code 0 .
# Blocking
trivy config --severity HIGH,CRITICAL --exit-code 1 .
```

### 21. What is your Terraform architecture for our project?
**Answer:** Reusable networking/AKS/ACR/Key Vault modules; isolated Dev state in Azure Blob; GitHub PRs; Azure DevOps fmt → validate → scan → plan → approved apply; WIF authentication and scoped RBAC. Dev first, Prod designed separately—not deployed.

**Concept explained:** The backend stores resource mappings; modules define repeatable infrastructure; CI checks changes; WIF authenticates the pipeline. These separate responsibilities reduce risk and make deployments reproducible.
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

**Concept explained:** Start by assessing existing teams and piloting with a few teams. Shared versioned modules plus standard pipelines reduce inconsistent provisioning; track adoption and operational outcomes before expanding.
```hcl
module "networking" {
  source = "git::https://example.org/platform/modules.git//networking?ref=v1.2.0"
  # Approved module inputs...
}
```

### 23. How to recover a partial AKS `apply` failure?
**Answer:** Never blindly destroy. Inspect Azure and Terraform state, identify the failed resource, fix the error and rerun a reviewed plan. Terraform records successfully completed resources when possible.

**Concept explained:** Partial apply can leave some resources created and others absent. Read the latest state and Azure reality, fix the actual failure, then plan again rather than tearing down the environment.
```bash
terraform state list
terraform plan
```

### 24. How to automate Terraform testing?
**Answer:** In PR/CI: `fmt -check`, `init -lockfile=readonly`, `validate`, IaC scan and reviewed plan; use `terraform test` for module tests where authored. Gate apply behind approval. **Do not claim tests exist unless implemented.**

**Concept explained:** `fmt` and `validate` catch formatting/configuration problems; scanners evaluate misconfigurations; plan previews changes. Real module tests use `terraform test` only when test cases have been written and executed.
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

**Note:** The initial 24 topics above remain the fast 5-minute summary. The sections below explicitly cover the 15-question mock, the 15 practical revision questions, retest variants and additional foundation topics without long explanations. Each question gives a concise spoken answer plus a practical concept explanation and a tiny example.

## D. Original 15-question Terraform mock — M1–M15

### M1. Explain our Terraform architecture and deployment flow.
**Answer:** Reusable local modules; separate Azure Blob backends; GitHub PR → Azure DevOps fmt/validate/scan/plan → approved apply using WIF.

**Concept explained:** Describe each layer independently: configuration uses modules, backend stores state, WIF grants credentials, and pipeline approval controls the apply. This is a Dev implementation, not proof Prod was deployed.
```bash
terraform plan -out=tfplan
terraform apply tfplan
```

### M2. AKS apply failed midway; what do you do?
**Answer:** Check error, Azure resources and state; fix cause; re-plan. Never destroy everything blindly.

**Concept explained:** After a partial apply, successful resource operations can already exist in state. Re-running apply without inspecting the latest plan risks unexpected changes; first diagnose the original error.
```bash
terraform state list
terraform plan
```

### M3. Remote state is locked but no pipeline is running. Next?
**Answer:** Confirm lock is abandoned, then force-unlock by exact lock ID. Don't remove an active lock.

**Concept explained:** The lock prevents concurrent writers corrupting state. `force-unlock` is an emergency action for a confirmed abandoned lock, not a routine way to bypass a running pipeline.
```bash
terraform force-unlock '<LOCK_ID>'
```

### M4. A resource was changed manually in Azure. How detect drift?
**Answer:** Normal plan compares desired configuration with refreshed reality; refresh-only previews state refresh, not remediation.

**Concept explained:** Manual Azure changes create drift even if GitHub code never changes. A normal plan shows the proposed reconciliation; a refresh-only plan shows the state-record update instead.
```bash
terraform plan -refresh-only
terraform plan
```

### M5. How protect a PostgreSQL admin password from state?
**Answer:** Sensitive only redacts output. Prefer Entra DB auth or provider-supported ephemeral/write-only password handling; WIF protects pipeline identity.

**Concept explained:** A password used in a normal resource argument may be serialized in state even if its input variable is marked sensitive. WIF is about pipeline authentication, not automatic protection of database passwords.
```hcl
sensitive = true  # output redaction only
```

### M6. Rename module.aks to module.kubernetes without AKS replacement.
**Answer:** Use a moved block; update references and verify plan indicates address movement.

**Concept explained:** Renaming `module.aks` changes a logical state address; it should not require an Azure cluster rename. A moved mapping preserves Terraform's ownership during the refactor.
```hcl
moved { from = module.aks to = module.kubernetes }
```

### M7. How protect critical resources against accidental destruction?
**Answer:** Use prevent_destroy while configuration exists; Azure CanNotDelete lock can add Azure-side safeguards.

**Concept explained:** A resource with `prevent_destroy` in its current configuration cannot be planned for deletion by Terraform. Removing the resource declaration removes the protection, so also use approvals and Azure safeguards.
```hcl
lifecycle { prevent_destroy = true }
```

### M8. Pipeline B applies while A waits with saved plan; what happens?
**Answer:** A's saved plan fails as stale. Re-plan, re-review and reapprove; serialize pipeline lifecycle per state.

**Concept explained:** A saved plan is tied to the state version it observed. Once another run updates that state, the old plan is invalid and cannot become a “no changes” plan automatically.
```bash
terraform plan -out=tfplan
```

### M9. Why is older AzureRM provider still selected?
**Answer:** A compatible version constraint doesn't override the lock file; init -upgrade refreshes selection, then validate and review plan.

**Concept explained:** Provider lock files make CI predictable across machines. `init -upgrade` deliberately reselects an allowed provider, and a normal read-only CI init should not silently update it.
```bash
terraform init -upgrade
```

### M10. Remove QA from count-based list: what's the risk?
**Answer:** Numeric indexes shift, possibly replacing Prod. for_each keeps stable environment keys.

**Concept explained:** A list position is not a stable identity when items can be removed. Environment names are meaningful identities, so keyed `for_each` addresses are safer for state containers.
```hcl
for_each = toset(["dev", "prod"])
```

### M11. AKS needs subnet RBAC before deployment; what dependency?
**Answer:** References form implicit dependencies; depends_on covers extra role-assignment ordering. Azure RBAC may still need propagation time.

**Concept explained:** Terraform waits for dependencies in its graph but cannot infer side-effect requirements unless you declare them. The role-assignment operation finishing doesn't mean Azure authorizes the identity immediately.
```hcl
depends_on = [azurerm_role_assignment.aks_subnet_network_contributor]
```

### M12. WIF fails AADSTS70021; how diagnose?
**Answer:** Federated credential mismatch: verify service connection, Entra identity, issuer/subject/audience. Contributor doesn't fix authentication.

**Concept explained:** `AADSTS70021` occurs before Azure Resource Manager authorizes actions. Compare federation trust metadata and token claims before inspecting Azure RBAC roles.
```text
iss / sub / aud  # compare token and credential
```

### M13. State Blob deleted while Azure resources survive. Recovery?
**Answer:** Freeze applies; restore latest verified Blob version/soft delete; reconcile state and import missed objects.

**Concept explained:** Restoring an old blob blindly can lose all state changes made since its snapshot. Prefer the newest consistent version and reconcile anything missing by importing actual Azure objects.
```bash
terraform state list
terraform plan
```

### M14. Critical Trivy finding but Terraform plan succeeds. Deploy?
**Answer:** For production, block defined severe findings; manage narrow time-bound risk exceptions. A valid plan is not a security pass.

**Concept explained:** A valid plan only proves Terraform can describe the proposed changes. Security policy needs separate scan thresholds, risk ownership and an exception process with expiry.
```bash
trivy config --severity HIGH,CRITICAL --exit-code 1 .
```

### M15. Standardize Terraform across 20 teams—where start?
**Answer:** Inventory, pilot versioned modules and state isolation, template pipelines, WIF/RBAC and approvals; onboard via Backstage; measure adoption/time/failures.

**Concept explained:** Platform engineering includes rollout and evidence of value, not just reusable code. Pilot the standards, automate onboarding and quantify adoption and deployment reliability.
```hcl
module "network" { source = "git::https://example.org/modules.git//network?ref=v1.0.0" }
```

## E. Practical scenario revision — R1–R15

### R1. AKS module renamed; plan proposes delete/create. Fix?
**Answer:** Add moved {from,to}, update module references and review plan before approved apply.

**Concept explained:** The `moved` block does not change Azure's `name` property; it changes how Terraform addresses the same managed cluster. A correct plan says resources moved rather than `-/+` replacement.
```hcl
moved { from = module.aks to = module.kubernetes }
```

### R2. Existing ACR missing from state. Restore?
**Answer:** Get Azure registry ID; confirm address missing; import it and inspect plan.

**Concept explained:** If an existing registry's state entry is missing, Terraform believes it needs to create that declared resource. Import the Azure ID into the exact module resource address to restore the association.
```bash
terraform import 'module.acr.azurerm_container_registry.this' '<ACR_ID>'
```

### R3. Key Vault address moved into a module via CLI. Command?
**Answer:** Pause competing applies, back up state, use state mv, verify state show and plan.

**Concept explained:** This CLI operation rewrites the address in the selected state now; use it only after pausing competing changes. A source and destination address must match the refactored code.
```bash
terraform state mv 'azurerm_key_vault.main' 'module.keyvault.azurerm_key_vault.this'
```

### R4. WIF AADSTS70021: first checks?
**Answer:** Check correct service connection; federated credential's issuer/subject/audience; Entra identity and tenant. Not a role-scope issue.

**Concept explained:** To exchange an Azure DevOps OIDC token, Entra compares its issuer/subject/audience with a credential on the intended identity. Broad RBAC grants won't repair a mismatch.
```text
iss + sub + aud
```

### R5. WIF works but VNet write gets AuthorizationFailed?
**Answer:** Identify deployment principal, inspect effective RBAC role/scope and assign least privilege. Don't grant subscription Owner.

**Concept explained:** `AuthorizationFailed` means token exchange already succeeded but ARM denied an operation. For VNet writes, inspect identity rights for `Microsoft.Network/virtualNetworks/write` at the targeted scope.
```text
Microsoft.Network/virtualNetworks/write
```

### R6. state rm AKS, cluster still runs. Next plan and fix?
**Answer:** State entry forgotten; plan proposes creation. Verify Azure ID and re-import, then inspect plan.

**Concept explained:** The AKS cluster does not disappear when its state entry is forgotten. Terraform can propose creating the cluster again because HCL still declares it; a targeted import restores tracking.
```bash
terraform import 'module.aks.azurerm_kubernetes_cluster.this' '<AKS_ID>'
```

### R7. Saved plan A becomes stale after B applies. Correct recovery?
**Answer:** A fails stale plan check; generate, review and approve new plan. Serialize plan-to-apply per backend state.

**Concept explained:** Azure Blob lease locking operates during state operations, not necessarily while Pipeline A waits for approval. Coordinate whole plan-review-approval-apply workflows per state to avoid stale saved plans.
```bash
terraform plan -out=new.tfplan
```

### R8. AzureRM version locked; safe upgrade?
**Answer:** Review release notes, init -upgrade, validate/plan, commit changed lock file via PR; CI reads lock file.

**Concept explained:** A normal `init` respects previously locked provider selections. Upgrade intentionally and review the new provider's behavior, rather than relying on every agent to pick whatever is newest.
```bash
terraform init -upgrade
```

### R9. count vs for_each when QA is removed?
**Answer:** count index shifts; for_each uses stable keys. Inspect destroy impact before removing a state container.

**Concept explained:** With `count`, address `[1]` can switch from QA to Prod after a list edit, causing wrong container lifecycle actions. `for_each` uses keys that stay attached to environment identities.
```hcl
for_each = toset(["dev", "qa", "prod"])
```

### R10. AKS role assignment ordering vs propagation?
**Answer:** Use references for implicit graph, depends_on for explicit prerequisite; if Azure hasn't propagated RBAC, verify identity/role/scope and retry safely.

**Concept explained:** AKS references a subnet and identity but does not necessarily reference the subnet role assignment output. `depends_on` encodes the missing prerequisite; check propagation separately if Azure still rejects it.
```hcl
depends_on = [azurerm_role_assignment.aks_subnet_network_contributor]
```

### R11. Sealed Secrets vs managed Azure database password?
**Answer:** Sealed Secrets is for Kubernetes Secrets. For Flexible Server prefer Entra auth or supported write-only/ephemeral password inputs; sensitive alone isn't enough.

**Concept explained:** A sealed Kubernetes secret can be safely committed as encrypted manifest, but a managed Azure PostgreSQL administrator password is passed through Azure provisioning APIs. Different system, different secure-secret pattern.
```hcl
sensitive = true  # still may persist in state
```

### R12. ACR public access manually enabled: drift fix?
**Answer:** Plan shows desired correction; refresh-only previews state refresh. Investigate approval, then secure rollback or approved code update.

**Concept explained:** Refresh-only does not reset public access to the secure value in HCL; it only updates the state view of the changed Azure property. Choose revert or approved code change after security review.
```bash
terraform plan -refresh-only
terraform plan
```

### R13. Terraform proposes replacing AKS due to property change. Protection?
**Answer:** Inspect ForceNew field; prevent_destroy can block; don't use moved to rename Azure cluster. Evaluate migration if unavoidable.

**Concept explained:** Even with the correct module address, a changed Azure property may be immutable and trigger `-/+`. `moved` cannot override Azure provider replacement semantics.
```hcl
lifecycle { prevent_destroy = true }
```

### R14. Resource block removed despite prevent_destroy; ignore_changes all?
**Answer:** Removing the block removes lifecycle rule; Terraform may destroy. ignore_changes all is not deletion protection and hides drift.

**Concept explained:** `ignore_changes = all` makes Terraform overlook updates, not preserve a removed resource. For accidental deletion, review destructive plans and retain independent approval or management-lock safeguards.
```hcl
lifecycle { ignore_changes = [tags["CostCenter"]] }
```

### R15. Security team takes Key Vault ownership; how safely forget?
**Answer:** Use removed destroy=false, review forget-not-destroy plan, apply, then receiving team imports into its state.

**Concept explained:** Ownership transfer has two halves: current state forgets without destroying, and new team imports without recreating. Coordinate timing and permissions so management isn't duplicated.
```hcl
removed { from = module.keyvault.azurerm_key_vault.this lifecycle { destroy = false } }
```

## F. Final short retests — T1–T10

### T1. Retest: accidental ACR state rm—what happened?
**Answer:** Only registry's state association disappeared. Azure ACR remains; plan wants creation; import existing ID and inspect plan.

**Concept explained:** Check the *scope* of loss: `terraform state rm` removes one record, while a deleted backend blob removes state data entirely. Restore a single missing record via import.
```bash
terraform import 'module.acr.azurerm_container_registry.this' '<ACR_ID>'
```

### T2. Retest: old saved plan after state changes?
**Answer:** Apply fails with Saved plan is stale; create, review, reapprove a fresh plan. Enforce pipeline serialization.

**Concept explained:** Do not say a stale plan applies as a no-op. The saved plan is rejected when the state changes, even if another run happened to make similar cloud changes.
```bash
terraform plan -out=tfplan
```

### T3. Retest: deleted AKS block with prevent_destroy?
**Answer:** Protection disappears with resource config; plan proposes delete. Add Azure-side protection and PR/plan approval gates.

**Concept explained:** Destroy protection defined in HCL cannot remain active after the containing HCL resource block is removed. The next plan may target the orphaned state object for deletion.
```hcl
lifecycle { prevent_destroy = true }
```

### T4. Retest: AADSTS70021 vs RBAC?
**Answer:** Issuer, subject or audience doesn't match the Entra federated credential. Contributor cannot fix this authentication failure.

**Concept explained:** Think of three layers: OIDC federation authentication, Azure RBAC authorization and Terraform provisioning. `AADSTS70021` is at layer one.
```text
AADSTS70021 = federation mismatch
```

### T5. Retest: transfer managed Key Vault?
**Answer:** removed block with destroy=false, plan shows forget, then apply; receiving team imports. No Azure deletion.

**Concept explained:** `removed { lifecycle { destroy=false } }` is reviewed and applied like normal configuration. The resource stays in Azure while its old state binding is forgotten.
```hcl
removed { from = module.keyvault.azurerm_key_vault.this lifecycle { destroy = false } }
```

### T6. Short retest: state rm after ACR already exists?
**Answer:** Terraform proposes new ACR because state lost record; import existing ACR ID; check subsequent plan.

**Concept explained:** Terraform still sees ACR declared in HCL but no longer sees an existing state association. Confirm registry ID and import, rather than creating a new registry.
```bash
terraform state list
terraform plan
```

### T7. Short retest: plan A vs pipeline B?
**Answer:** Saved plan A is stale because B changed state; rerun plan, approval and apply; protect concurrency.

**Concept explained:** A saved plan carries a snapshot identity: if B changed state, A cannot apply its previous plan. Approval must be repeated on a fresh plan.
```bash
terraform apply tfplan  # fails if state changed
```

### T8. Short retest: prevent_destroy after deleting whole block?
**Answer:** No protection remains, so Terraform proposes deletion; add Azure CanNotDelete/PR/approval safeguards.

**Concept explained:** `prevent_destroy` is not an external Azure lock; it is a Terraform rule inside HCL. Removing HCL removes the rule.
```hcl
prevent_destroy = true  # only when configured
```

### T9. Short retest: WIF issuer/subject/audience?
**Answer:** Compare all 3 token claims with the Entra credential and confirm service connection/identity. Contributor won't help.

**Concept explained:** Remember `iss` = token issuer, `sub` = workload identity subject, `aud` = intended audience. These must agree with the Entra federated credential on the correct identity.
```text
iss / sub / aud
```

### T10. Short retest: removed block syntax?
**Answer:** Use removed with destroy=false, confirm forget-not-destroy plan and receiving team's import.

**Concept explained:** A removed block retains the Azure object but disconnects its old Terraform address. The new owner then associates that same Azure ID with its own state.
```hcl
lifecycle { destroy = false }
```

## G. Earlier foundation / batch-topic questions — F1–F15

### F1. What does terraform init do?
**Answer:** Initializes backend and installs selected provider/module dependencies. With a lock file, normal init retains recorded provider selections.

**Concept explained:** Initialization downloads modules/providers and configures the backend; it does not provision the Azure resources described in HCL. A read-only lock file stops implicit dependency lock updates in CI.
```bash
terraform init -lockfile=readonly
```

### F2. What do fmt, validate, plan and apply each do?
**Answer:** fmt checks style; validate checks configuration; plan previews changes; apply executes reviewed changes.

**Concept explained:** `fmt` checks style, `validate` checks Terraform configuration consistency, `plan` previews actions and `apply` executes them. Passing validation does not imply security or a safe, no-destroy plan.
```bash
terraform fmt -check -recursive
terraform validate
terraform plan
```

### F3. Why bootstrap Terraform backend separately?
**Answer:** Backend storage must exist before Dev can initialize. Provision bootstrap with its own state, then point Dev at Azure Blob.

**Concept explained:** You cannot use a remote backend that has not yet been created. First provision its storage through an independent bootstrap process and state, then initialize the Dev stack against that storage.
```hcl
container_name = "dev"
```

### F4. Why separate bootstrap, Dev and Prod state?
**Answer:** Limits blast radius, access and concurrent operations across environments. Separate containers/keys and identities.

**Concept explained:** A state boundary defines which resources are planned together and who may change them. Separating bootstrap/Dev/Prod limits cross-environment impact and contention.
```hcl
key = "dev.tfstate"
```

### F5. How does Azure Blob lock Terraform state?
**Answer:** Backend obtains an Azure Blob lease during state operations; don't bypass a valid lock.

**Concept explained:** The lease ensures two writers cannot modify one blob at the same instant. It cannot preserve a saved plan's validity across an approval wait after a lock has been released.
```bash
terraform plan -lock-timeout=60s
```

### F6. How do you secure remote state?
**Answer:** Azure AD data-plane RBAC, least privilege, encrypted storage, private/restricted access as feasible, versioning and retention; treat state as secret-bearing.

**Concept explained:** State can contain connection strings, secrets and resource metadata. Protect access and retention just as you would any sensitive operational artifact, not just Terraform source code.
```hcl
use_azuread_auth = true
```

### F7. Why use Terraform modules?
**Answer:** Reuse tested standard resources and inputs; reduce drift and duplication. Pin released versions for shared module libraries.

**Concept explained:** Modules encapsulate repeated combinations of resources, inputs and outputs. Version pins let each team adopt reviewed upgrades instead of accidentally consuming untested changes.
```hcl
module "aks" { source = "../../modules/aks" }
```

### F8. variables vs locals vs outputs?
**Answer:** Variables accept external inputs; locals name computed values; outputs expose selected results.

**Concept explained:** Use variables for inputs from a caller, locals for expressions within a module and outputs for values consumers need. This separates configuration boundaries cleanly.
```hcl
locals { env = "dev" }
```

### F9. Data source vs resource?
**Answer:** A resource manages lifecycle; a data source reads an existing object without creating it.

**Concept explained:** A data source queries an object Terraform does not create or own; a managed resource represents something Terraform may update or destroy. Confusing the two can create unintended ownership.
```hcl
data "azurerm_client_config" "current" {}
```

### F10. What is state drift vs code change?
**Answer:** Drift originates outside Terraform; code change changes desired configuration. Use plan and context before reconciling.

**Concept explained:** Before treating drift as an error, determine whether an external change was approved. Update HCL to accept it or apply the desired HCL to restore compliance.
```bash
terraform plan
```

### F11. Is terraform apply safe after a failed plan?
**Answer:** No. Review the latest plan and state first; resolve errors and check whether proposed replacements or destructive changes are expected.

**Concept explained:** A failed command does not guarantee every resource was rolled back. Check state and live Azure before generating or applying any follow-up plan.
```bash
terraform plan
```

### F12. What is WIF in our Azure DevOps Terraform pipeline?
**Answer:** Azure DevOps OIDC token is exchanged for Entra access token; avoids stored SP client secret. RBAC then authorizes Azure actions.

**Concept explained:** The pipeline obtains a short-lived OIDC token, and Entra exchanges it for Azure credentials. This removes the need for a long-lived SP secret but still requires correct federation and RBAC.
```bash
ARM_USE_OIDC=true
```

### F13. How do Terraform backend and provider authenticate?
**Answer:** Backend needs rights to the state Blob; provider needs rights to target Azure resources. WIF principal must have each appropriate scope.

**Concept explained:** Azure Blob backend permissions and infrastructure provisioning permissions are distinct concerns. The pipeline identity needs state data access and scoped permission for the Azure resources it manages.
```bash
ARM_USE_AZUREAD=true
```

### F14. What are Terraform workspaces vs separate environment directories?
**Answer:** Workspaces partition state for same configuration; separate root directories allow clearer environment-specific stacks. Our project uses separate environment roots.

**Concept explained:** Workspaces are a way to select different state instances within one root configuration. Separate directories provide separate code/input stacks, which fits Dev-first deployment here.
```text
terraform/environments/dev/
```

### F15. How do you test Terraform modules?
**Answer:** Use terraform test where implemented; CI fmt/validate/scans, plan and approvals. Don't claim tests exist without actual test files.

**Concept explained:** Unit-style tests validate module behavior using authored test cases; a pipeline that only runs `terraform validate` is not proof that meaningful Terraform tests have been implemented.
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
