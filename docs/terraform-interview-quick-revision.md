# Terraform — Lead DevOps Interview Revision Guide
**Lead DevOps / DevSecOps | Enterprise DevSecOps Azure AKS | December 2026**

**Interview pattern:** Speak the **Spoken answer** naturally in 3–5 sentences: what it means → what I would do → how I would verify. Then read **Concept explained** and the smallest code example. Answers are framed as practical interview explanations, not claims that every scenario has happened in our Dev project. Never perform state-changing practice commands against live infrastructure.

## How to revise
- **Quick review:** Read Q1–Q24 and the memory card first (existing guide).
- **Original mock interview:** Practice M1–M15 below (each question with an interview answer and a short concept explanation).
- **Practical revision + retest:** Practice R1–R20 below, including key mistakes from spoken answers.
- **Additional foundation questions:** F1–F15 for bootstrap, auth, modules, tests and safe delivery.
- Answers now use natural, first-person **Spoken answer** wording followed by practical **Concept explained** detail; code is illustrative, not a live-change instruction.
- This consolidates all identifiable question topics from the preparation, mocks and retests. Exact wording from some earlier eight-batch questions isn't fully retrievable, so those are grouped as topic-faithful foundation questions instead of claimed verbatim transcripts.

## A. Terraform State & Resource Management

### 1. What is Terraform state?
**Spoken answer:** "I would describe Terraform state as the record that links our HCL resource addresses to actual Azure objects. In our project we keep Dev state in Azure Blob Storage so different pipeline runs work against the same tracked resources. Before any risky change, I check the state and review the plan to avoid unexpected creation or deletion."

**Concept explained:** Terraform uses the state file to remember that a particular HCL resource maps to a specific Azure resource ID. The code says what should exist; state says what Terraform currently manages.
```bash
terraform state list
terraform state show 'module.aks.azurerm_kubernetes_cluster.this'
```

### 2. What happens after `terraform state rm`?
**Spoken answer:** "If I run terraform state rm, Terraform stops tracking that address, but the Azure resource stays in place. If the resource block still exists, a new plan can propose creating another resource. I would re-import the existing Azure object and validate the plan before applying anything."

**Concept explained:** Think of `state rm` as deleting a contact from an address book, not deleting the actual person. The remote state file remains; only the selected record is forgotten.
```bash
terraform state rm 'module.acr.azurerm_container_registry.this'
terraform import 'module.acr.azurerm_container_registry.this' '<EXISTING_ACR_ID>'
terraform plan
```

### 3. When do you use `terraform import`?
**Spoken answer:** "I use terraform import when an existing Azure resource is not yet tracked at the intended Terraform address. I first confirm the exact resource ID and that the configuration matches the resource. Then I import it and review terraform plan to ensure it does not propose unwanted changes."

**Concept explained:** Import reattaches an already-running resource to an address in your Terraform configuration. The configuration must still describe that resource, or a later plan can propose changes.
```hcl
import {
  to = module.acr.azurerm_container_registry.this
  id = "<EXISTING_ACR_ID>"
}
```
**Note:** Configuration generation is separate and only occurs with a supported `-generate-config-out` workflow. Existing module code needs no generation.

### 4. What is a `moved` block?
**Spoken answer:** "I use a moved block when I rename a resource or module address without wanting to replace the underlying Azure resource. For example, moving module.aks to module.kubernetes is a configuration refactor, not a real cluster rename. I check the plan for a move rather than destruction and recreation."

**Concept explained:** Two addresses can refer to the same existing Azure object. A `moved` block tells Terraform that an address was renamed so it should retain the same state association.
```hcl
moved {
  from = module.aks
  to   = module.kubernetes
}
```

### 5. What is `terraform state mv`?
**Spoken answer:** "terraform state mv changes a resource address directly in Terraform state. I use it only as a controlled state operation after coordinating with other pipeline users, and I prefer a declarative moved block for normal code-reviewed refactoring. Afterward I verify state and the new plan."

**Concept explained:** `state mv` changes state immediately, unlike a declarative `moved` block that is reviewed in code. Ensure the old address exists, new address is appropriate and no other deployment touches that state.
```bash
terraform state mv 'azurerm_key_vault.main' 'module.keyvault.azurerm_key_vault.this'
terraform plan
```

### 6. How do you stop managing Key Vault without deleting it?
**Spoken answer:** "If our security team takes ownership of Key Vault, I would remove its managed resource block and add a removed block with destroy = false. That tells Terraform to forget the resource rather than destroy it. I would verify the plan and coordinate ownership before applying the change."

**Concept explained:** Deleting a resource block alone normally means “destroy this managed object.” A `removed` block explicitly means “forget this object,” and `destroy = false` says to leave the real Azure object untouched.
```hcl
removed {
  from = module.keyvault.azurerm_key_vault.this
  lifecycle { destroy = false }
}
```

### 7. Deleted state Blob—what next?
**Spoken answer:** "If the Terraform state Blob is deleted but Azure resources still exist, I would stop all applies immediately. I would recover the latest consistent Blob version or backup and compare restored state with real infrastructure. Any objects created after the recovered version must be reconciled or imported before a new apply."

**Concept explained:** Versioning or soft delete lets you retrieve an earlier version of the *whole state blob*. Check for valid changes after that version so restoration does not accidentally lose newer resources from state.
```bash
terraform state list
terraform plan
```

### 8. What does an abandoned state lock require?
**Spoken answer:** "If a Terraform state lock appears abandoned, I would first confirm that no pipeline or operator is actively running. After checking the backend lease and lock ID, I could use terraform force-unlock with the verified ID. I would not force-unlock an active apply because it risks state corruption."

**Concept explained:** The Azure Blob backend uses a lease for state locking. A lingering lock may be safe to clear only after you confirm the associated Terraform operation is no longer running.
```bash
terraform force-unlock '<LOCK_ID>'
```

### 9. What happens when a saved plan becomes stale?
**Spoken answer:** "A saved Terraform plan becomes stale when another operation changes the state after the plan was created. I would discard the old plan, generate a new one against current state and get it reviewed again. I would also serialize apply operations against the same backend state."

**Concept explained:** A saved `.tfplan` includes the state snapshot it was built against. Terraform does not silently replan at apply time; it rejects a plan made before another successful state change.
```bash
terraform plan -out=tfplan
terraform apply tfplan
```

### 10. What is drift and `-refresh-only`?
**Spoken answer:** "Terraform drift means the real Azure resource differs from what Terraform state or configuration expects, often because of a manual change. I would run a new plan to inspect the difference and decide whether to restore code-defined settings or adopt an approved change. Refresh-only updates state information; it does not by itself make the live resource match our HCL."

**Concept explained:** A normal plan tries to converge Azure to the declared code. A refresh-only plan instead proposes updating Terraform's understanding of Azure without planning infrastructure remediation.
```bash
terraform plan -refresh-only
terraform plan
```

## B. Safety, Lifecycle & Dependencies

### 11. What does `prevent_destroy` protect?
**Spoken answer:** "I use prevent_destroy for critical resources to stop an accidental destroy or replacement while the lifecycle rule remains in configuration. I would still protect the resource through PR review and appropriate Azure-side controls. Removing the entire resource block can remove this Terraform safeguard, so I never rely on it alone."

**Concept explained:** The lifecycle rule is part of the resource's configuration. If the entire resource declaration is removed, that rule is gone; an independent Azure deletion lock may provide another layer, but can affect AKS operations.
```hcl
lifecycle { prevent_destroy = true }
```
**Extra layers:** PR reviews, destructive-plan checks, approvals; consider Azure `CanNotDelete` locks with operational impact assessment.

### 12. What is `ignore_changes`? Does `all` prevent deletion?
**Spoken answer:** "ignore_changes tells Terraform to ignore selected externally modified attributes during normal planning. It can be useful for an approved externally managed setting, but it does not stop the resource itself from being destroyed. Even ignore_changes = all is not a replacement for prevent_destroy or an Azure resource lock."

**Concept explained:** For example, if a tag is legitimately maintained by another service, Terraform can ignore changes to that tag. Ignoring all attributes can conceal real configuration drift and is not a deletion safeguard.
```hcl
lifecycle { ignore_changes = [tags["CostCenter"]] }
```

### 13. Why does a plan say `-/+` / forces replacement?
**Spoken answer:** "When Terraform shows -/+ or forces replacement, I examine which attribute change requires destroying and recreating the resource. For critical resources like AKS, I would stop and confirm the plan against provider documentation and existing state. I would not apply until the replacement impact and recovery strategy are approved."

**Concept explained:** `-/+` means a property requires a replacement rather than an in-place update. Changing the `name` of a real Azure AKS cluster is not the same as renaming Terraform's module address.
```text
-/+ azurerm_kubernetes_cluster.this  # forces replacement
```

### 14. Implicit vs explicit dependencies?
**Spoken answer:** "Terraform usually builds implicit dependencies from resource attribute references. I add depends_on only when an ordering requirement is not represented by those references, such as a role assignment needed before another operation. I also account for Azure RBAC propagation delays, which Terraform graph order alone cannot eliminate."

**Concept explained:** Terraform forms a graph from references such as a subnet ID. Extra requirements, such as “role assignment must complete before AKS,” need `depends_on`; Azure permission propagation can still lag.
```hcl
depends_on = [azurerm_role_assignment.aks_subnet_network_contributor]
```

### 15. `count` vs `for_each` for Dev/QA/Prod?
**Spoken answer:** "I prefer for_each with stable environment keys such as dev and prod instead of count indexes for resources whose membership can change. Removing qa from a count-based list can shift indexes and unintentionally replace other resources. With for_each, the surviving resource addresses remain tied to their names."

**Concept explained:** With `count`, `qa` at index 1 and `prod` at index 2 may shift when QA is removed. With `for_each`, keys `qa` and `prod` are stable, so removing QA does not alter Prod's Terraform address.
```hcl
for_each = toset(["dev", "qa", "prod"])
# state["dev"], state["qa"], state["prod"]
```

## C. Providers, Pipelines & Security

### 16. Why doesn't `terraform init` upgrade AzureRM?
**Spoken answer:** "terraform init normally uses the provider version selected in .terraform.lock.hcl when it satisfies the version constraints. I use terraform init -upgrade intentionally to select a newer allowed version and review the resulting lockfile. CI should use the checked-in lockfile rather than unexpectedly upgrading dependencies."

**Concept explained:** The constraint describes which provider versions *may* be selected, while `.terraform.lock.hcl` records which version *was* selected. Upgrade intentionally, review behavior changes and commit the new lock file.
```bash
terraform init -upgrade
terraform validate
terraform plan
# CI: terraform init -lockfile=readonly
```

### 17. WIF error `AADSTS70021`—what to check?
**Spoken answer:** "AADSTS70021 points to a federated identity trust mismatch rather than an Azure resource permission problem. I compare Issuer, Subject and Audience between the Azure DevOps service connection and the credential on the correct Entra identity. I also check whether a project or service connection was renamed and revalidate authentication."

**Concept explained:** Azure DevOps supplies an OIDC assertion to Entra. Entra must find a federated credential with matching `iss`, `sub` and `aud`; a role assignment cannot fix a failed token exchange.
```text
AADSTS70021 → issuer / subject / audience mismatch
```

### 18. `AuthorizationFailed` after WIF succeeds?
**Spoken answer:** "If WIF authentication succeeds but Terraform gets AuthorizationFailed, the identity lacks a required Azure permission at the relevant scope. I check which principal is authenticated, the failed operation and the resource scope. Then I request the smallest suitable RBAC role instead of changing the federation settings."

**Concept explained:** The identity has already proven who it is; the Azure API denies the requested action. Check whether the correct principal has a role permitting that action at the target resource or inherited scope.
```bash
az role assignment list --assignee-object-id '<PRINCIPAL_ID>' --all -o table
```

### 19. How to protect a managed PostgreSQL password?
**Spoken answer:** "For an Azure-managed PostgreSQL resource created through Terraform, I would avoid hardcoding an admin password in code, variables or pipeline logs. I would use an approved secret-generation and delivery pattern and restrict state access because Terraform may still store sensitive values in state. Marking a variable sensitive only masks display; it does not eliminate state exposure."

**Concept explained:** `sensitive` hides normal output, not all stored copies of a password. For a managed Azure database, prefer supported identity-based auth or provider-supported write-only inputs; Kubernetes Sealed Secrets solve a different problem.
```hcl
variable "db_password" {
  type      = string
  sensitive = true  # redaction, NOT state exclusion
}
```
**Project distinction:** Our Kubernetes PostgreSQL uses Sealed Secrets, which is different from Azure PostgreSQL Flexible Server.

### 20. How should Terraform security scanning work?
**Spoken answer:** "I would run terraform fmt and validate in CI, then use approved IaC security scanning and a reviewed plan before apply. Mandatory security findings should return a failing pipeline status rather than only being published as warnings. I would keep the release blocked until findings are fixed or an authorized exception is approved."

**Concept explained:** Terraform syntax validity is not security compliance. A report-only scanner records findings; a blocking scan fails the pipeline for a policy-defined severity unless a narrowly reviewed exception applies.
```bash
# Report-only
trivy config --severity HIGH,CRITICAL --exit-code 0 .
# Blocking
trivy config --severity HIGH,CRITICAL --exit-code 1 .
```

### 21. What is your Terraform architecture for our project?
**Spoken answer:** "Our Terraform project separates a bootstrap backend from environment-specific root configurations and reusable Azure modules. Azure DevOps authenticates through WIF and stores state remotely in Azure Blob Storage with environment isolation. We provision Dev first and use reviewed plan/apply stages; Production is a planned extension."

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
**Spoken answer:** "To scale Terraform across many teams, I would provide versioned reusable modules, standardized root configuration patterns and a secure remote-state design. I would enforce validation, scanning and plan review through common pipeline templates. Teams would own application-specific inputs while platform owners govern the shared modules and release process."

**Concept explained:** Start by assessing existing teams and piloting with a few teams. Shared versioned modules plus standard pipelines reduce inconsistent provisioning; track adoption and operational outcomes before expanding.
```hcl
module "networking" {
  source = "git::https://example.org/platform/modules.git//networking?ref=v1.2.0"
  # Approved module inputs...
}
```

### 23. How to recover a partial AKS `apply` failure?
**Spoken answer:** "If a Terraform apply fails partway through AKS provisioning, I would not blindly rerun it. I would check which Azure resources actually exist, compare them with Terraform state and run a fresh plan to identify incomplete operations. After resolving the cause, I would apply only the reviewed recovery plan."

**Concept explained:** Partial apply can leave some resources created and others absent. Read the latest state and Azure reality, fix the actual failure, then plan again rather than tearing down the environment.
```bash
terraform state list
terraform plan
```

### 24. How to automate Terraform testing?
**Spoken answer:** "I would automate terraform fmt, validate, and plan for pull requests and run explicit terraform test cases for modules where we have authored test files. A successful terraform validate does not prove the infrastructure design behaves correctly. I would reserve apply for an authorized pipeline stage after the plan is reviewed."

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
**Spoken answer:** "Our project uses separate Terraform root configurations for bootstrap and environments with reusable networking, AKS and ACR modules. Azure DevOps uses a WIF connection, remote Azure Blob state and plan/apply stages to control changes. We implement Dev first and keep Production deployment as a planned extension."

**Concept explained:** Describe each layer independently: configuration uses modules, backend stores state, WIF grants credentials, and pipeline approval controls the apply. This is a Dev implementation, not proof Prod was deployed.
```bash
terraform plan -out=tfplan
terraform apply tfplan
```

### M2. AKS apply failed midway; what do you do?
**Spoken answer:** "I would begin by examining the failed Terraform apply output, state and current Azure resources before changing code. A partial failure can leave some resources created, so the next plan is the source of what Terraform proposes to do. I would fix the actual issue and proceed only with a reviewed plan."

**Concept explained:** After a partial apply, successful resource operations can already exist in state. Re-running apply without inspecting the latest plan risks unexpected changes; first diagnose the original error.
```bash
terraform state list
terraform plan
```

### M3. Remote state is locked but no pipeline is running. Next?
**Spoken answer:** "I would first confirm that no Terraform process is still using the state. I would inspect the lease or lock details and identify the exact lock ID. Only if it is genuinely stale would I run force-unlock and then retry a fresh plan."

**Concept explained:** The lock prevents concurrent writers corrupting state. `force-unlock` is an emergency action for a confirmed abandoned lock, not a routine way to bypass a running pipeline.
```bash
terraform force-unlock '<LOCK_ID>'
```

### M4. A resource was changed manually in Azure. How detect drift?
**Spoken answer:** "I would run terraform plan and compare the proposed changes against our intended configuration and the Azure resource. I would establish whether the manual change was approved before deciding to restore the HCL-defined value or update the configuration. I would never apply unexpected deletions without review."

**Concept explained:** Manual Azure changes create drift even if GitHub code never changes. A normal plan shows the proposed reconciliation; a refresh-only plan shows the state-record update instead.
```bash
terraform plan -refresh-only
terraform plan
```

### M5. How protect a PostgreSQL admin password from state?
**Spoken answer:** "I would handle a PostgreSQL admin password through an approved secrets mechanism and avoid exposing it in code, commits or logs. Terraform sensitive flags can mask output but do not guarantee the password is absent from state. I would secure remote state permissions and consider database designs that reduce reliance on static credentials."

**Concept explained:** A password used in a normal resource argument may be serialized in state even if its input variable is marked sensitive. WIF is about pipeline authentication, not automatic protection of database passwords.
```hcl
sensitive = true  # output redaction only
```

### M6. Rename module.aks to module.kubernetes without AKS replacement.
**Spoken answer:** "I would use a moved block to rename module.aks to module.kubernetes while retaining the existing cluster state association. That allows the change to be reviewed and applied in the normal pipeline. I would verify the plan shows moved addresses without AKS replacement."

**Concept explained:** Renaming `module.aks` changes a logical state address; it should not require an Azure cluster rename. A moved mapping preserves Terraform's ownership during the refactor.
```hcl
moved { from = module.aks to = module.kubernetes }
```

### M7. How protect critical resources against accidental destruction?
**Spoken answer:** "I would use prevent_destroy for critical resources while their configuration remains present, backed by PR review and Azure-side restrictions. It prevents Terraform from planning a destructive change in that situation. I would still inspect every plan because deleting the whole configuration block removes that specific safeguard."

**Concept explained:** A resource with `prevent_destroy` in its current configuration cannot be planned for deletion by Terraform. Removing the resource declaration removes the protection, so also use approvals and Azure safeguards.
```hcl
lifecycle { prevent_destroy = true }
```

### M8. Pipeline B applies while A waits with saved plan; what happens?
**Spoken answer:** "If another pipeline modifies the same remote state, a previously saved plan can become stale. I would not force the old plan through; I would regenerate, review and approve a new plan. I would also serialize applies using the backend locking and deployment workflow."

**Concept explained:** A saved plan is tied to the state version it observed. Once another run updates that state, the old plan is invalid and cannot become a “no changes” plan automatically.
```bash
terraform plan -out=tfplan
```

### M9. Why is older AzureRM provider still selected?
**Spoken answer:** "I would inspect .terraform.lock.hcl because terraform init normally reuses the locked compatible provider version. When an approved upgrade is needed, I would run terraform init -upgrade, validate and examine the plan. I would commit the reviewed lockfile change so CI stays consistent."

**Concept explained:** Provider lock files make CI predictable across machines. `init -upgrade` deliberately reselects an allowed provider, and a normal read-only CI init should not silently update it.
```bash
terraform init -upgrade
```

### M10. Remove QA from count-based list: what's the risk?
**Spoken answer:** "I would avoid count for resources that represent independent environments because removing qa can change numeric indexes for prod. I would use for_each with stable environment keys instead. Before converting existing resources, I would plan moved mappings carefully to avoid accidental recreation."

**Concept explained:** A list position is not a stable identity when items can be removed. Environment names are meaningful identities, so keyed `for_each` addresses are safer for state containers.
```hcl
for_each = toset(["dev", "prod"])
```

### M11. AKS needs subnet RBAC before deployment; what dependency?
**Spoken answer:** "I would reference the subnet role assignment through an explicit depends_on where the role is a prerequisite not captured by normal attributes. That ensures Terraform schedules the role assignment before the dependent operation. I would also consider Azure RBAC propagation delays if the following operation is initially denied."

**Concept explained:** Terraform waits for dependencies in its graph but cannot infer side-effect requirements unless you declare them. The role-assignment operation finishing doesn't mean Azure authorizes the identity immediately.
```hcl
depends_on = [azurerm_role_assignment.aks_subnet_network_contributor]
```

### M12. WIF fails AADSTS70021; how diagnose?
**Spoken answer:** "I would treat AADSTS70021 as a federation mismatch and compare issuer, subject and audience in the correct Entra identity and Azure DevOps connection. Azure Contributor permission cannot fix a token that fails the federation exchange. After correcting trust, I would verify the connection and rerun the pipeline."

**Concept explained:** `AADSTS70021` occurs before Azure Resource Manager authorizes actions. Compare federation trust metadata and token claims before inspecting Azure RBAC roles.
```text
iss / sub / aud  # compare token and credential
```

### M13. State Blob deleted while Azure resources survive. Recovery?
**Spoken answer:** "I would stop all applies and restore the latest consistent version of the Azure Blob state file when possible. Then I would compare the restored state to actual Azure resources, importing anything missing. I would approve a fresh plan only after the state has been reconciled."

**Concept explained:** Restoring an old blob blindly can lose all state changes made since its snapshot. Prefer the newest consistent version and reconcile anything missing by importing actual Azure objects.
```bash
terraform state list
terraform plan
```

### M14. Critical Trivy finding but Terraform plan succeeds. Deploy?
**Spoken answer:** "I would not allow an infrastructure deployment to bypass an organizationally required critical vulnerability gate simply because terraform plan succeeded. I would identify the affected image or component and enforce the agreed policy. Release should proceed only after remediation or an authorized exception."

**Concept explained:** A valid plan only proves Terraform can describe the proposed changes. Security policy needs separate scan thresholds, risk ownership and an exception process with expiry.
```bash
trivy config --severity HIGH,CRITICAL --exit-code 1 .
```

### M15. Standardize Terraform across 20 teams—where start?
**Spoken answer:** "I would start with shared module standards, separate state and a common validated Terraform pipeline template. Teams should have controlled inputs and review requirements rather than duplicating code. I would roll the standards out gradually and protect critical infrastructure changes with approvals."

**Concept explained:** Platform engineering includes rollout and evidence of value, not just reusable code. Pilot the standards, automate onboarding and quantify adoption and deployment reliability.
```hcl
module "network" { source = "git::https://example.org/modules.git//network?ref=v1.0.0" }
```

## E. Practical scenario revision — R1–R15

### R1. AKS module renamed; plan proposes delete/create. Fix?
**Spoken answer:** "If a module rename causes Terraform to propose delete/create for AKS, I would stop and use a moved block mapping the old module address to the new one. I would verify the plan shows a move and no replacement. I would not apply destructive changes to a working cluster merely to rename code."

**Concept explained:** The `moved` block does not change Azure's `name` property; it changes how Terraform addresses the same managed cluster. A correct plan says resources moved rather than `-/+` replacement.
```hcl
moved { from = module.aks to = module.kubernetes }
```

### R2. Existing ACR missing from state. Restore?
**Spoken answer:** "If an existing ACR disappears from state, I would first confirm it is still present in Azure and identify its resource ID. I would import it at the correct Terraform address and review the plan. I would not allow Terraform to create a second registry unnecessarily."

**Concept explained:** If an existing registry's state entry is missing, Terraform believes it needs to create that declared resource. Import the Azure ID into the exact module resource address to restore the association.
```bash
terraform import 'module.acr.azurerm_container_registry.this' '<ACR_ID>'
```

### R3. Key Vault address moved into a module via CLI. Command?
**Spoken answer:** "For a controlled resource move into a module, I can run terraform state mv with the current and target addresses. I would coordinate a deployment freeze because the command changes remote state immediately. Afterward I would check terraform state list and terraform plan to confirm the mapping."

**Concept explained:** This CLI operation rewrites the address in the selected state now; use it only after pausing competing changes. A source and destination address must match the refactored code.
```bash
terraform state mv 'azurerm_key_vault.main' 'module.keyvault.azurerm_key_vault.this'
```

### R4. WIF AADSTS70021: first checks?
**Spoken answer:** "I would compare the WIF issuer, subject and audience on the Azure DevOps connection and Entra federated credential. I would verify the correct app or managed identity and check recent renames. I would not adjust Azure RBAC until token exchange works."

**Concept explained:** To exchange an Azure DevOps OIDC token, Entra compares its issuer/subject/audience with a credential on the intended identity. Broad RBAC grants won't repair a mismatch.
```text
iss + sub + aud
```

### R5. WIF works but VNet write gets AuthorizationFailed?
**Spoken answer:** "If WIF authentication succeeds but creating or updating a VNet fails with AuthorizationFailed, I would inspect the signed-in principal and the exact scope. I would verify that its role includes the needed network operations. Then I would apply least-privilege RBAC and retest after any propagation delay."

**Concept explained:** `AuthorizationFailed` means token exchange already succeeded but ARM denied an operation. For VNet writes, inspect identity rights for `Microsoft.Network/virtualNetworks/write` at the targeted scope.
```text
Microsoft.Network/virtualNetworks/write
```

### R6. state rm AKS, cluster still runs. Next plan and fix?
**Spoken answer:** "After terraform state rm removes the AKS address, the existing cluster keeps running because the command affects state only. If the HCL still declares AKS, Terraform may plan to create it again. I would import the real cluster into the intended address and verify a non-destructive plan."

**Concept explained:** The AKS cluster does not disappear when its state entry is forgotten. Terraform can propose creating the cluster again because HCL still declares it; a targeted import restores tracking.
```bash
terraform import 'module.aks.azurerm_kubernetes_cluster.this' '<AKS_ID>'
```

### R7. Saved plan A becomes stale after B applies. Correct recovery?
**Spoken answer:** "I would treat the old saved plan as invalid once pipeline B changed the state. I would regenerate and re-review the plan rather than forcing an apply. I would also ensure the pipeline serializes changes to a given state key."

**Concept explained:** Azure Blob lease locking operates during state operations, not necessarily while Pipeline A waits for approval. Coordinate whole plan-review-approval-apply workflows per state to avoid stale saved plans.
```bash
terraform plan -out=new.tfplan
```

### R8. AzureRM version locked; safe upgrade?
**Spoken answer:** "I would upgrade the provider intentionally with terraform init -upgrade and review the provider lockfile diff. I would validate and plan to detect version-related changes. Regular CI runs should use the checked-in lockfile so jobs remain reproducible."

**Concept explained:** A normal `init` respects previously locked provider selections. Upgrade intentionally and review the new provider's behavior, rather than relying on every agent to pick whatever is newest.
```bash
terraform init -upgrade
```

### R9. count vs for_each when QA is removed?
**Spoken answer:** "I would replace fragile count indexes with for_each keyed by stable environment names. Removing qa then removes only that key, not an unrelated environment index. I would map existing state addresses through moved blocks or a controlled state operation before applying."

**Concept explained:** With `count`, address `[1]` can switch from QA to Prod after a list edit, causing wrong container lifecycle actions. `for_each` uses keys that stay attached to environment identities.
```hcl
for_each = toset(["dev", "qa", "prod"])
```

### R10. AKS role assignment ordering vs propagation?
**Spoken answer:** "I would declare a dependency on the role assignment when AKS provisioning requires permission assigned by a separate resource. I understand that successful role-assignment creation does not ensure immediate Azure authorization due to propagation. I would diagnose that separately rather than assuming depends_on solves everything."

**Concept explained:** AKS references a subnet and identity but does not necessarily reference the subnet role assignment output. `depends_on` encodes the missing prerequisite; check propagation separately if Azure still rejects it.
```hcl
depends_on = [azurerm_role_assignment.aks_subnet_network_contributor]
```

### R11. Sealed Secrets vs managed Azure database password?
**Spoken answer:** "Sealed Secrets covers encrypted Kubernetes runtime secrets that the controller decrypts inside AKS. A managed Azure PostgreSQL password created by Terraform needs a separate approved secret-handling strategy. I would protect any secret-bearing state and avoid claiming the Kubernetes controller automatically handles Terraform provider inputs."

**Concept explained:** A sealed Kubernetes secret can be safely committed as encrypted manifest, but a managed Azure PostgreSQL administrator password is passed through Azure provisioning APIs. Different system, different secure-secret pattern.
```hcl
sensitive = true  # still may persist in state
```

### R12. ACR public access manually enabled: drift fix?
**Spoken answer:** "I would use a fresh Terraform plan to discover the manual ACR public-access change and decide whether it is approved. If it violates the desired configuration, I would restore the HCL-defined value through reviewed Terraform apply. I would avoid accepting drift simply because it exists."

**Concept explained:** Refresh-only does not reset public access to the secure value in HCL; it only updates the state view of the changed Azure property. Choose revert or approved code change after security review.
```bash
terraform plan -refresh-only
terraform plan
```

### R13. Terraform proposes replacing AKS due to property change. Protection?
**Spoken answer:** "I would identify the exact AKS attribute that forces replacement and assess whether the change is necessary. I would use prevent_destroy and approvals to block accidental destruction while the configuration remains intact. I would stop the apply until a safe upgrade or migration plan is approved."

**Concept explained:** Even with the correct module address, a changed Azure property may be immutable and trigger `-/+`. `moved` cannot override Azure provider replacement semantics.
```hcl
lifecycle { prevent_destroy = true }
```

### R14. Resource block removed despite prevent_destroy; ignore_changes all?
**Spoken answer:** "ignore_changes = all does not stop deletion of the resource. prevent_destroy works only while that lifecycle rule is present in the evaluated configuration, so removing the entire block can remove that protection. I would rely on additional Azure controls and explicit plan review for critical resources."

**Concept explained:** `ignore_changes = all` makes Terraform overlook updates, not preserve a removed resource. For accidental deletion, review destructive plans and retain independent approval or management-lock safeguards.
```hcl
lifecycle { ignore_changes = [tags["CostCenter"]] }
```

### R15. Security team takes Key Vault ownership; how safely forget?
**Spoken answer:** "If another team takes over Key Vault, I would use a removed block with destroy = false so Terraform stops managing it without deleting the Azure object. I would remove the old resource declaration and review the plan's forget operation. Then I would coordinate the ownership handoff."

**Concept explained:** Ownership transfer has two halves: current state forgets without destroying, and new team imports without recreating. Coordinate timing and permissions so management isn't duplicated.
```hcl
removed { from = module.keyvault.azurerm_key_vault.this lifecycle { destroy = false } }
```

## F. Final short retests — T1–T10

### T1. Retest: accidental ACR state rm—what happened?
**Spoken answer:** "Running terraform state rm on ACR only removes its tracking record; the registry itself remains. If the configuration still contains the resource, the next plan can propose creating it. I would import the existing ACR at the correct address before applying."

**Concept explained:** Check the *scope* of loss: `terraform state rm` removes one record, while a deleted backend blob removes state data entirely. Restore a single missing record via import.
```bash
terraform import 'module.acr.azurerm_container_registry.this' '<ACR_ID>'
```

### T2. Retest: old saved plan after state changes?
**Spoken answer:** "A saved plan is based on a specific state version. If another run changes that state, the old plan becomes stale and should not be applied. I would generate and review a new plan, then enforce serialization against the shared state."

**Concept explained:** Do not say a stale plan applies as a no-op. The saved plan is rejected when the state changes, even if another run happened to make similar cloud changes.
```bash
terraform plan -out=tfplan
```

### T3. Retest: deleted AKS block with prevent_destroy?
**Spoken answer:** "If I remove the entire AKS resource declaration, the prevent_destroy lifecycle rule in that declaration is no longer effective. I would review the resulting plan instead of assuming the cluster is protected. Azure deletion safeguards and protected approvals provide another line of defense."

**Concept explained:** Destroy protection defined in HCL cannot remain active after the containing HCL resource block is removed. The next plan may target the orphaned state object for deletion.
```hcl
lifecycle { prevent_destroy = true }
```

### T4. Retest: AADSTS70021 vs RBAC?
**Spoken answer:** "AADSTS70021 is an OIDC federation-trust error, so I check issuer, subject and audience. Azure RBAC is evaluated later, after successful authentication. I would not fix this by granting Contributor."

**Concept explained:** Think of three layers: OIDC federation authentication, Azure RBAC authorization and Terraform provisioning. `AADSTS70021` is at layer one.
```text
AADSTS70021 = federation mismatch
```

### T5. Retest: transfer managed Key Vault?
**Spoken answer:** "To stop managing Key Vault without deleting it, I would use a removed block with destroy = false. I would check the plan for forgetting the address rather than destroying the Azure resource. I would coordinate the transition with the team now responsible."

**Concept explained:** `removed { lifecycle { destroy=false } }` is reviewed and applied like normal configuration. The resource stays in Azure while its old state binding is forgotten.
```hcl
removed { from = module.keyvault.azurerm_key_vault.this lifecycle { destroy = false } }
```

### T6. Short retest: state rm after ACR already exists?
**Spoken answer:** "The state rm command forgets the resource address without deleting the Azure resource. I would avoid running an apply that tries to recreate it. Instead I would import the real resource into state and check the plan."

**Concept explained:** Terraform still sees ACR declared in HCL but no longer sees an existing state association. Confirm registry ID and import, rather than creating a new registry.
```bash
terraform state list
terraform plan
```

### T7. Short retest: plan A vs pipeline B?
**Spoken answer:** "If pipeline B applied a different change after pipeline A saved its plan, A's plan can be stale. I would re-plan and request approval of the new plan. I would also control concurrency against the same state."

**Concept explained:** A saved plan carries a snapshot identity: if B changed state, A cannot apply its previous plan. Approval must be repeated on a fresh plan.
```bash
terraform apply tfplan  # fails if state changed
```

### T8. Short retest: prevent_destroy after deleting whole block?
**Spoken answer:** "Deleting the AKS resource block can remove the prevent_destroy safeguard. I would stop when the plan shows unexpected destruction and keep separate Azure deletion protections in place. I would not treat ignore_changes as destroy protection."

**Concept explained:** `prevent_destroy` is not an external Azure lock; it is a Terraform rule inside HCL. Removing HCL removes the rule.
```hcl
prevent_destroy = true  # only when configured
```

### T9. Short retest: WIF issuer/subject/audience?
**Spoken answer:** "I would match Issuer, Subject and Audience for the WIF service connection to the Entra federated credential. I would check the correct identity and any recent naming changes. I would only investigate Azure RBAC after authentication succeeds."

**Concept explained:** Remember `iss` = token issuer, `sub` = workload identity subject, `aud` = intended audience. These must agree with the Entra federated credential on the correct identity.
```text
iss / sub / aud
```

### T10. Short retest: removed block syntax?
**Spoken answer:** "I would create a removed block for the old resource address and set lifecycle destroy = false. This tells Terraform to remove the address from state but leave the real Azure object intact. I would verify the forget action in the plan before applying."

**Concept explained:** A removed block retains the Azure object but disconnects its old Terraform address. The new owner then associates that same Azure ID with its own state.
```hcl
lifecycle { destroy = false }
```

## G. Earlier foundation / batch-topic questions — F1–F15

### F1. What does terraform init do?
**Spoken answer:** "terraform init prepares the working directory, installs required providers and modules, and initializes the backend. In our Azure project it also connects to the configured remote state backend. I would run it before validate or plan and review backend configuration carefully."

**Concept explained:** Initialization downloads modules/providers and configures the backend; it does not provision the Azure resources described in HCL. A read-only lock file stops implicit dependency lock updates in CI.
```bash
terraform init -lockfile=readonly
```

### F2. What do fmt, validate, plan and apply each do?
**Spoken answer:** "terraform fmt normalizes HCL style, validate checks configuration structure, plan previews changes and apply performs the approved changes. In CI I would run fmt and validate before a saved plan. I would not claim these steps alone are full Terraform behavior testing."

**Concept explained:** `fmt` checks style, `validate` checks Terraform configuration consistency, `plan` previews actions and `apply` executes them. Passing validation does not imply security or a safe, no-destroy plan.
```bash
terraform fmt -check -recursive
terraform validate
terraform plan
```

### F3. Why bootstrap Terraform backend separately?
**Spoken answer:** "I bootstrap the Azure storage account and state containers separately because Terraform cannot reliably depend on a backend it has not yet created. After bootstrap, environment stacks use that remote state. I manage bootstrap access and recovery separately."

**Concept explained:** You cannot use a remote backend that has not yet been created. First provision its storage through an independent bootstrap process and state, then initialize the Dev stack against that storage.
```hcl
container_name = "dev"
```

### F4. Why separate bootstrap, Dev and Prod state?
**Spoken answer:** "I separate bootstrap, Dev and Production state to keep their infrastructure lifecycles and access boundaries distinct. A Dev change should never target Production state by accident. I verify backend container and key before planning or applying."

**Concept explained:** A state boundary defines which resources are planned together and who may change them. Separating bootstrap/Dev/Prod limits cross-environment impact and contention.
```hcl
key = "dev.tfstate"
```

### F5. How does Azure Blob lock Terraform state?
**Spoken answer:** "Azure Blob-backed Terraform state supports leasing to coordinate locking, so simultaneous writers do not safely apply at the same time. I let Terraform manage normal lock acquisition and release. I only force-unlock after verifying that no active operation owns the lock."

**Concept explained:** The lease ensures two writers cannot modify one blob at the same instant. It cannot preserve a saved plan's validity across an approval wait after a lock has been released.
```bash
terraform plan -lock-timeout=60s
```

### F6. How do you secure remote state?
**Spoken answer:** "I protect remote state through Entra RBAC, restricted storage networking and applicable data-protection controls such as versioning. State can contain sensitive values, so I keep access narrow and audit any restoration. I separate permissions for state access from permissions to create Azure resources."

**Concept explained:** State can contain connection strings, secrets and resource metadata. Protect access and retention just as you would any sensitive operational artifact, not just Terraform source code.
```hcl
use_azuread_auth = true
```

### F7. Why use Terraform modules?
**Spoken answer:** "I use reusable Terraform modules for networking, AKS, ACR and other shared infrastructure components. Modules reduce duplication and allow versioned platform standards. Environment roots provide different inputs while I keep module changes reviewed and tested."

**Concept explained:** Modules encapsulate repeated combinations of resources, inputs and outputs. Version pins let each team adopt reviewed upgrades instead of accidentally consuming untested changes.
```hcl
module "aks" { source = "../../modules/aks" }
```

### F8. variables vs locals vs outputs?
**Spoken answer:** "Input variables let callers configure Terraform modules, locals compute reusable values inside a module, and outputs expose selected results. I use them to keep shared modules flexible without duplicating HCL. I avoid exposing secrets through outputs unnecessarily."

**Concept explained:** Use variables for inputs from a caller, locals for expressions within a module and outputs for values consumers need. This separates configuration boundaries cleanly.
```hcl
locals { env = "dev" }
```

### F9. Data source vs resource?
**Spoken answer:** "A Terraform resource declares infrastructure that Terraform manages, while a data source reads information about an existing object. I use data sources when an Azure resource is externally owned and should not be recreated by our stack. I verify that the external resource exists and the reading identity has access."

**Concept explained:** A data source queries an object Terraform does not create or own; a managed resource represents something Terraform may update or destroy. Confusing the two can create unintended ownership.
```hcl
data "azurerm_client_config" "current" {}
```

### F10. What is state drift vs code change?
**Spoken answer:** "State drift is a difference between real infrastructure and Terraform's tracked view or intended configuration; a code change is a planned modification to that intent. I run terraform plan and investigate the source of the difference. I adopt approved changes or restore the desired configuration only after review."

**Concept explained:** Before treating drift as an error, determine whether an external change was approved. Update HCL to accept it or apply the desired HCL to restore compliance.
```bash
terraform plan
```

### F11. Is terraform apply safe after a failed plan?
**Spoken answer:** "I would not assume terraform apply is safe following a failed plan or interrupted apply. I would check state and live Azure resources and generate a new plan after resolving the error. I would obtain approval again before applying any potentially destructive changes."

**Concept explained:** A failed command does not guarantee every resource was rolled back. Check state and live Azure before generating or applying any follow-up plan.
```bash
terraform plan
```

### F12. What is WIF in our Azure DevOps Terraform pipeline?
**Spoken answer:** "Workload Identity Federation allows Azure DevOps to exchange a short-lived OIDC assertion for Microsoft Entra credentials without a stored service principal secret. Our Terraform pipeline uses the authorized Azure connection for Azure operations. I still require backend access and appropriate infrastructure RBAC roles."

**Concept explained:** The pipeline obtains a short-lived OIDC token, and Entra exchanges it for Azure credentials. This removes the need for a long-lived SP secret but still requires correct federation and RBAC.
```bash
ARM_USE_OIDC=true
```

### F13. How do Terraform backend and provider authenticate?
**Spoken answer:** "The Terraform Azure Blob backend needs access to state storage, while the AzureRM provider needs permissions on the resources it provisions. Even if both use the WIF-backed identity, their permissions and configurations are separate. I verify both scopes before applying."

**Concept explained:** Azure Blob backend permissions and infrastructure provisioning permissions are distinct concerns. The pipeline identity needs state data access and scoped permission for the Azure resources it manages.
```bash
ARM_USE_AZUREAD=true
```

### F14. What are Terraform workspaces vs separate environment directories?
**Spoken answer:** "Terraform workspaces can select separate state instances under one root configuration. Separate environment root directories let Dev and Prod have clearer dedicated inputs and execution boundaries. Our project uses environment directories and separate state rather than relying only on workspace switching."

**Concept explained:** Workspaces are a way to select different state instances within one root configuration. Separate directories provide separate code/input stacks, which fits Dev-first deployment here.
```text
terraform/environments/dev/
```

### F15. How do you test Terraform modules?
**Spoken answer:** "I would write Terraform test cases for module behavior where appropriate and run terraform test in CI when those files exist. I would also use fmt, validate, security scanning and a reviewed plan. I wouldn't claim automatic module tests are implemented merely because terraform validate passes."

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

**Practice rule:** Speak 3–5 sentences in your own voice: *what happened → what I would do → exact control or command → what I would verify.*
