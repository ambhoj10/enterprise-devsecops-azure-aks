# Terraform — Lead DevOps Interview Revision Guide

> **Cornell quick-revision format:** The **Cue** column is the interview question. **Notes** contain only two short bullets: the answer and one supporting fact or command. Review the cues without looking at the notes, then summarize each group aloud.
> **Experience boundary:** ReleaseGuard currently uses GitHub, Azure DevOps WIF, Terraform, ACR and Dev AKS for FastAPI, Vite/Nginx and PostgreSQL. Production and advanced enterprise controls are proposed unless verified. **Do not claim unimplemented work.**
> **Scope:** Interview prep only; no Monitoring / Observability / SRE. Existing mock grades are retained when recorded in question headings; unattempted mocks are not graded.

## Cornell cue-and-notes pages

### Cornell page 1 — Terraform State & Resource Management

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **1.** What is Terraform state? | • **Answer:** I would describe Terraform state as the record that links our HCL resource addresses to actual Azure objects.<br>• **Fact:** Terraform uses the state file to remember that a particular HCL resource maps to a specific Azure resource ID. |
| **2.** What happens after `terraform state rm`? | • **Answer:** If I run terraform state rm, Terraform stops tracking that address, but the Azure resource stays in place.<br>• **Fact:** Think of `state rm` as deleting a contact from an address book, not deleting the actual person. |
| **3.** When do you use `terraform import`? | • **Answer:** I use terraform import when an existing Azure resource is not yet tracked at the intended Terraform address.<br>• **Fact:** Import reattaches an already-running resource to an address in your Terraform configuration. |
| **4.** What is a `moved` block? | • **Answer:** I use a moved block when I rename a resource or module address without wanting to replace the underlying Azure resource.<br>• **Fact:** Two addresses can refer to the same existing Azure object. |
| **5.** What is `terraform state mv`? | • **Answer:** terraform state mv changes a resource address directly in Terraform state.<br>• **Fact:** `state mv` changes state immediately, unlike a declarative `moved` block that is reviewed in code. |

**Cornell summary:** I would describe Terraform state as the record that links our HCL resource addresses to actual Azure objects.

### Cornell page 2 — Terraform State & Resource Management

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **6.** How do you stop managing Key Vault without deleting it? | • **Answer:** If our security team takes ownership of Key Vault, I would remove its managed resource block and add a removed block with destroy = false.<br>• **Fact:** Deleting a resource block alone normally means “destroy this managed object.” A `removed` block explicitly means “forget this… |
| **7.** Deleted state Blob—what next? | • **Answer:** If the Terraform state Blob is deleted but Azure resources still exist, I would stop all applies immediately.<br>• **Fact:** Versioning or soft delete lets you retrieve an earlier version of the whole state blob. |
| **8.** What does an abandoned state lock require? | • **Answer:** If a Terraform state lock appears abandoned, I would first confirm that no pipeline or operator is actively running.<br>• **Fact:** The Azure Blob backend uses a lease for state locking. |
| **9.** What happens when a saved plan becomes stale? | • **Answer:** A saved Terraform plan becomes stale when another operation changes the state after the plan was created.<br>• **Fact:** A saved `.tfplan` includes the state snapshot it was built against. |
| **10.** What is drift and `-refresh-only`? | • **Answer:** Terraform drift means the real Azure resource differs from what Terraform state or configuration expects, often because of a manual change.<br>• **Fact:** A normal plan tries to converge Azure to the declared code. |

**Cornell summary:** If our security team takes ownership of Key Vault, I would remove its managed resource block and add a removed block with destroy = false.

### Cornell page 3 — Safety, Lifecycle & Dependencies

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **11.** What does `prevent_destroy` protect? | • **Answer:** I use preventdestroy for critical resources to stop an accidental destroy or replacement while the lifecycle rule remains in configuration.<br>• **Fact:** The lifecycle rule is part of the resource's configuration. |
| **12.** What is `ignore_changes`? Does `all` prevent deletion? | • **Answer:** ignorechanges tells Terraform to ignore selected externally modified attributes during normal planning.<br>• **Fact:** For example, if a tag is legitimately maintained by another service, Terraform can ignore changes to that tag. |
| **13.** Why does a plan say `-/+` / forces replacement? | • **Answer:** When Terraform shows -/+ or forces replacement, I examine which attribute change requires destroying and recreating the resource.<br>• **Fact:** `-/+` means a property requires a replacement rather than an in-place update. |
| **14.** Implicit vs explicit dependencies? | • **Answer:** Terraform usually builds implicit dependencies from resource attribute references.<br>• **Fact:** Terraform forms a graph from references such as a subnet ID. |
| **15.** `count` vs `for_each` for Dev/QA/Prod? | • **Answer:** I prefer foreach with stable environment keys such as dev and prod instead of count indexes for resources whose membership can change.<br>• **Fact:** With `count`, `qa` at index 1 and `prod` at index 2 may shift when QA is removed. |

**Cornell summary:** I use preventdestroy for critical resources to stop an accidental destroy or replacement while the lifecycle rule remains in configuration. ignorechanges tells Terraform to ignore…

### Cornell page 4 — Providers, Pipelines & Security

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **16.** Why doesn't `terraform init` upgrade AzureRM? | • **Answer:** terraform init normally uses the provider version selected in .terraform.lock.hcl when it satisfies the version constraints.<br>• **Fact:** The constraint describes which provider versions may be selected, while `.terraform.lock.hcl` records which version was selected. |
| **17.** WIF error `AADSTS70021`—what to check? | • **Answer:** AADSTS70021 points to a federated identity trust mismatch rather than an Azure resource permission problem.<br>• **Fact:** Azure DevOps supplies an OIDC assertion to Entra. |
| **18.** `AuthorizationFailed` after WIF succeeds? | • **Answer:** If WIF authentication succeeds but Terraform gets AuthorizationFailed, the identity lacks a required Azure permission at the relevant scope.<br>• **Fact:** The identity has already proven who it is; the Azure API denies the requested action. |
| **19.** How to protect a managed PostgreSQL password? | • **Answer:** For an Azure-managed PostgreSQL resource created through Terraform, I would avoid hardcoding an admin password in code, variables or pipeline logs.<br>• **Fact:** `sensitive` hides normal output, not all stored copies of a password. |
| **20.** How should Terraform security scanning work? | • **Answer:** I would run terraform fmt and validate in CI, then use approved IaC security scanning and a reviewed plan before apply.<br>• **Fact:** Terraform syntax validity is not security compliance. |

**Cornell summary:** terraform init normally uses the provider version selected in .terraform.lock.hcl when it satisfies the version constraints.

### Cornell page 5 — Providers, Pipelines & Security

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **21.** What is your Terraform architecture for our project? | • **Answer:** Our Terraform project separates a bootstrap backend from environment-specific root configurations and reusable Azure modules.<br>• **Fact:** The backend stores resource mappings; modules define repeatable infrastructure; CI checks changes; WIF authenticates the pipeline. |
| **22.** How to scale Terraform to 20 teams? | • **Answer:** To scale Terraform across many teams, I would provide versioned reusable modules, standardized root configuration patterns and a secure remote-state design.<br>• **Fact:** Start by assessing existing teams and piloting with a few teams. |
| **23.** How to recover a partial AKS `apply` failure? | • **Answer:** If a Terraform apply fails partway through AKS provisioning, I would not blindly rerun it.<br>• **Fact:** Partial apply can leave some resources created and others absent. |
| **24.** How to automate Terraform testing? | • **Answer:** I would automate terraform fmt, validate, and plan for pull requests and run explicit terraform test cases for modules where we have authored test files.<br>• **Fact:** `fmt` and `validate` catch formatting/configuration problems; scanners evaluate misconfigurations; plan previews changes. |

**Cornell summary:** Our Terraform project separates a bootstrap backend from environment-specific root configurations and reusable Azure modules.

### Cornell page 6 — Original 15-question Terraform mock — M1–M15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M1.** Explain our Terraform architecture and deployment flow. | • **Answer:** Our project uses separate Terraform root configurations for bootstrap and environments with reusable networking, AKS and ACR modules.<br>• **Fact:** Describe each layer independently: configuration uses modules, backend stores state, WIF grants credentials, and pipeline… |
| **M2.** AKS apply failed midway; what do you do? | • **Answer:** I would begin by examining the failed Terraform apply output, state and current Azure resources before changing code.<br>• **Fact:** After a partial apply, successful resource operations can already exist in state. |
| **M3.** Remote state is locked but no pipeline is running. Next? | • **Answer:** I would first confirm that no Terraform process is still using the state. I would inspect the lease or lock details and identify the exact lock ID.<br>• **Fact:** The lock prevents concurrent writers corrupting state. `force-unlock` is an emergency action for a confirmed abandoned lock, not… |
| **M4.** A resource was changed manually in Azure. How detect drift? | • **Answer:** I would run terraform plan and compare the proposed changes against our intended configuration and the Azure resource.<br>• **Fact:** Manual Azure changes create drift even if GitHub code never changes. |
| **M5.** How protect a PostgreSQL admin password from state? | • **Answer:** I would handle a PostgreSQL admin password through an approved secrets mechanism and avoid exposing it in code, commits or logs.<br>• **Fact:** A password used in a normal resource argument may be serialized in state even if its input variable is marked sensitive. |

**Cornell summary:** Our project uses separate Terraform root configurations for bootstrap and environments with reusable networking, AKS and ACR modules.

### Cornell page 7 — Original 15-question Terraform mock — M1–M15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M6.** Rename module.aks to module.kubernetes without AKS replacement. | • **Answer:** I would use a moved block to rename module.aks to module.kubernetes while retaining the existing cluster state association.<br>• **Fact:** Renaming `module.aks` changes a logical state address; it should not require an Azure cluster rename. |
| **M7.** How protect critical resources against accidental destruction? | • **Answer:** I would use preventdestroy for critical resources while their configuration remains present, backed by PR review and Azure-side restrictions.<br>• **Fact:** A resource with `preventdestroy` in its current configuration cannot be planned for deletion by Terraform. |
| **M8.** Pipeline B applies while A waits with saved plan; what happens? | • **Answer:** If another pipeline modifies the same remote state, a previously saved plan can become stale. I would not force the old plan through; I would regenerate, review and approve a new plan.<br>• **Fact:** A saved plan is tied to the state version it observed. |
| **M9.** Why is older AzureRM provider still selected? | • **Answer:** I would inspect .terraform.lock.hcl because terraform init normally reuses the locked compatible provider version.<br>• **Fact:** Provider lock files make CI predictable across machines. `init -upgrade` deliberately reselects an allowed provider, and a normal… |
| **M10.** Remove QA from count-based list: what's the risk? | • **Answer:** I would avoid count for resources that represent independent environments because removing qa can change numeric indexes for prod.<br>• **Fact:** A list position is not a stable identity when items can be removed. |

**Cornell summary:** I would use a moved block to rename module.aks to module.kubernetes while retaining the existing cluster state association.

### Cornell page 8 — Original 15-question Terraform mock — M1–M15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M11.** AKS needs subnet RBAC before deployment; what dependency? | • **Answer:** I would reference the subnet role assignment through an explicit dependson where the role is a prerequisite not captured by normal attributes.<br>• **Fact:** Terraform waits for dependencies in its graph but cannot infer side-effect requirements unless you declare them. |
| **M12.** WIF fails AADSTS70021; how diagnose? | • **Answer:** I would treat AADSTS70021 as a federation mismatch and compare issuer, subject and audience in the correct Entra identity and Azure DevOps connection.<br>• **Fact:** `AADSTS70021` occurs before Azure Resource Manager authorizes actions. |
| **M13.** State Blob deleted while Azure resources survive. Recovery? | • **Answer:** I would stop all applies and restore the latest consistent version of the Azure Blob state file when possible.<br>• **Fact:** Restoring an old blob blindly can lose all state changes made since its snapshot. |
| **M14.** Critical Trivy finding but Terraform plan succeeds. Deploy? | • **Answer:** I would not allow an infrastructure deployment to bypass an organizationally required critical vulnerability gate simply because terraform plan succeeded.<br>• **Fact:** A valid plan only proves Terraform can describe the proposed changes. |
| **M15.** Standardize Terraform across 20 teams—where start? | • **Answer:** I would start with shared module standards, separate state and a common validated Terraform pipeline template.<br>• **Fact:** Platform engineering includes rollout and evidence of value, not just reusable code. |

**Cornell summary:** I would reference the subnet role assignment through an explicit dependson where the role is a prerequisite not captured by normal attributes.

### Cornell page 9 — Practical scenario revision — R1–R15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **R1.** AKS module renamed; plan proposes delete/create. Fix? | • **Answer:** If a module rename causes Terraform to propose delete/create for AKS, I would stop and use a moved block mapping the old module address to the new one.<br>• **Fact:** The `moved` block does not change Azure's `name` property; it changes how Terraform addresses the same managed cluster. |
| **R2.** Existing ACR missing from state. Restore? | • **Answer:** If an existing ACR disappears from state, I would first confirm it is still present in Azure and identify its resource ID.<br>• **Fact:** If an existing registry's state entry is missing, Terraform believes it needs to create that declared resource. |
| **R3.** Key Vault address moved into a module via CLI. Command? | • **Answer:** For a controlled resource move into a module, I can run terraform state mv with the current and target addresses.<br>• **Fact:** This CLI operation rewrites the address in the selected state now; use it only after pausing competing changes. |
| **R4.** WIF AADSTS70021: first checks? | • **Answer:** I would compare the WIF issuer, subject and audience on the Azure DevOps connection and Entra federated credential.<br>• **Fact:** To exchange an Azure DevOps OIDC token, Entra compares its issuer/subject/audience with a credential on the intended identity. |
| **R5.** WIF works but VNet write gets AuthorizationFailed? | • **Answer:** If WIF authentication succeeds but creating or updating a VNet fails with AuthorizationFailed, I would inspect the signed-in principal and the exact scope.<br>• **Fact:** `AuthorizationFailed` means token exchange already succeeded but ARM denied an operation. |

**Cornell summary:** If a module rename causes Terraform to propose delete/create for AKS, I would stop and use a moved block mapping the old module address to the new one.

### Cornell page 10 — Practical scenario revision — R1–R15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **R6.** state rm AKS, cluster still runs. Next plan and fix? | • **Answer:** After terraform state rm removes the AKS address, the existing cluster keeps running because the command affects state only.<br>• **Fact:** The AKS cluster does not disappear when its state entry is forgotten. |
| **R7.** Saved plan A becomes stale after B applies. Correct recovery? | • **Answer:** I would treat the old saved plan as invalid once pipeline B changed the state. I would regenerate and re-review the plan rather than forcing an apply.<br>• **Fact:** Azure Blob lease locking operates during state operations, not necessarily while Pipeline A waits for approval. |
| **R8.** AzureRM version locked; safe upgrade? | • **Answer:** I would upgrade the provider intentionally with terraform init -upgrade and review the provider lockfile diff.<br>• **Fact:** A normal `init` respects previously locked provider selections. |
| **R9.** count vs for_each when QA is removed? | • **Answer:** I would replace fragile count indexes with foreach keyed by stable environment names. Removing qa then removes only that key, not an unrelated environment index.<br>• **Fact:** With `count`, address `[1]` can switch from QA to Prod after a list edit, causing wrong container lifecycle actions. `foreach`… |
| **R10.** AKS role assignment ordering vs propagation? | • **Answer:** I would declare a dependency on the role assignment when AKS provisioning requires permission assigned by a separate resource.<br>• **Fact:** AKS references a subnet and identity but does not necessarily reference the subnet role assignment output. `dependson` encodes… |

**Cornell summary:** After terraform state rm removes the AKS address, the existing cluster keeps running because the command affects state only.

### Cornell page 11 — Practical scenario revision — R1–R15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **R11.** Sealed Secrets vs managed Azure database password? | • **Answer:** Sealed Secrets covers encrypted Kubernetes runtime secrets that the controller decrypts inside AKS.<br>• **Fact:** A sealed Kubernetes secret can be safely committed as encrypted manifest, but a managed Azure PostgreSQL administrator password… |
| **R12.** ACR public access manually enabled: drift fix? | • **Answer:** I would use a fresh Terraform plan to discover the manual ACR public-access change and decide whether it is approved.<br>• **Fact:** Refresh-only does not reset public access to the secure value in HCL; it only updates the state view of the changed Azure… |
| **R13.** Terraform proposes replacing AKS due to property change. Protection? | • **Answer:** I would identify the exact AKS attribute that forces replacement and assess whether the change is necessary.<br>• **Fact:** Even with the correct module address, a changed Azure property may be immutable and trigger `-/+`. `moved` cannot override Azure… |
| **R14.** Resource block removed despite prevent_destroy; ignore_changes all? | • **Answer:** ignorechanges = all does not stop deletion of the resource. preventdestroy works only while that lifecycle rule is present in the evaluated configuration, so removing the entire block can remove that…<br>• **Fact:** `ignorechanges = all` makes Terraform overlook updates, not preserve a removed resource. |
| **R15.** Security team takes Key Vault ownership; how safely forget? | • **Answer:** If another team takes over Key Vault, I would use a removed block with destroy = false so Terraform stops managing it without deleting the Azure object.<br>• **Fact:** Ownership transfer has two halves: current state forgets without destroying, and new team imports without recreating. |

**Cornell summary:** Sealed Secrets covers encrypted Kubernetes runtime secrets that the controller decrypts inside AKS.

### Cornell page 12 — Final short retests — T1–T10

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **T1.** Retest: accidental ACR state rm—what happened? | • **Answer:** Running terraform state rm on ACR only removes its tracking record; the registry itself remains. If the configuration still contains the resource, the next plan can propose creating it.<br>• **Fact:** Check the scope of loss: `terraform state rm` removes one record, while a deleted backend blob removes state data entirely. |
| **T2.** Retest: old saved plan after state changes? | • **Answer:** A saved plan is based on a specific state version. If another run changes that state, the old plan becomes stale and should not be applied.<br>• **Fact:** Do not say a stale plan applies as a no-op. |
| **T3.** Retest: deleted AKS block with prevent_destroy? | • **Answer:** If I remove the entire AKS resource declaration, the preventdestroy lifecycle rule in that declaration is no longer effective.<br>• **Fact:** Destroy protection defined in HCL cannot remain active after the containing HCL resource block is removed. |
| **T4.** Retest: AADSTS70021 vs RBAC? | • **Answer:** AADSTS70021 is an OIDC federation-trust error, so I check issuer, subject and audience. Azure RBAC is evaluated later, after successful authentication.<br>• **Fact:** Think of three layers: OIDC federation authentication, Azure RBAC authorization and Terraform provisioning. `AADSTS70021` is at… |
| **T5.** Retest: transfer managed Key Vault? | • **Answer:** To stop managing Key Vault without deleting it, I would use a removed block with destroy = false. I would check the plan for forgetting the address rather than destroying the Azure resource.<br>• **Fact:** `removed { lifecycle { destroy=false } }` is reviewed and applied like normal configuration. |

**Cornell summary:** Running terraform state rm on ACR only removes its tracking record; the registry itself remains. If the configuration still contains the resource, the next plan can propose creating it.

### Cornell page 13 — Final short retests — T1–T10

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **T6.** Short retest: state rm after ACR already exists? | • **Answer:** The state rm command forgets the resource address without deleting the Azure resource. I would avoid running an apply that tries to recreate it.<br>• **Fact:** Terraform still sees ACR declared in HCL but no longer sees an existing state association. |
| **T7.** Short retest: plan A vs pipeline B? | • **Answer:** If pipeline B applied a different change after pipeline A saved its plan, A's plan can be stale. I would re-plan and request approval of the new plan.<br>• **Fact:** A saved plan carries a snapshot identity: if B changed state, A cannot apply its previous plan. |
| **T8.** Short retest: prevent_destroy after deleting whole block? | • **Answer:** Deleting the AKS resource block can remove the preventdestroy safeguard. I would stop when the plan shows unexpected destruction and keep separate Azure deletion protections in place.<br>• **Fact:** `preventdestroy` is not an external Azure lock; it is a Terraform rule inside HCL. Removing HCL removes the rule. |
| **T9.** Short retest: WIF issuer/subject/audience? | • **Answer:** I would match Issuer, Subject and Audience for the WIF service connection to the Entra federated credential.<br>• **Fact:** Remember `iss` = token issuer, `sub` = workload identity subject, `aud` = intended audience. |
| **T10.** Short retest: removed block syntax? | • **Answer:** I would create a removed block for the old resource address and set lifecycle destroy = false. This tells Terraform to remove the address from state but leave the real Azure object intact.<br>• **Fact:** A removed block retains the Azure object but disconnects its old Terraform address. |

**Cornell summary:** The state rm command forgets the resource address without deleting the Azure resource. I would avoid running an apply that tries to recreate it.

### Cornell page 14 — Earlier foundation / batch-topic questions — F1–F15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **F1.** What does terraform init do? | • **Answer:** terraform init prepares the working directory, installs required providers and modules, and initializes the backend.<br>• **Fact:** Initialization downloads modules/providers and configures the backend; it does not provision the Azure resources described in HCL. |
| **F2.** What do fmt, validate, plan and apply each do? | • **Answer:** terraform fmt normalizes HCL style, validate checks configuration structure, plan previews changes and apply performs the approved changes.<br>• **Fact:** `fmt` checks style, `validate` checks Terraform configuration consistency, `plan` previews actions and `apply` executes them. |
| **F3.** Why bootstrap Terraform backend separately? | • **Answer:** I bootstrap the Azure storage account and state containers separately because Terraform cannot reliably depend on a backend it has not yet created.<br>• **Fact:** You cannot use a remote backend that has not yet been created. |
| **F4.** Why separate bootstrap, Dev and Prod state? | • **Answer:** I separate bootstrap, Dev and Production state to keep their infrastructure lifecycles and access boundaries distinct.<br>• **Fact:** A state boundary defines which resources are planned together and who may change them. |
| **F5.** How does Azure Blob lock Terraform state? | • **Answer:** Azure Blob-backed Terraform state supports leasing to coordinate locking, so simultaneous writers do not safely apply at the same time.<br>• **Fact:** The lease ensures two writers cannot modify one blob at the same instant. |

**Cornell summary:** terraform init prepares the working directory, installs required providers and modules, and initializes the backend. terraform fmt normalizes HCL style, validate checks configuration…

### Cornell page 15 — Earlier foundation / batch-topic questions — F1–F15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **F6.** How do you secure remote state? | • **Answer:** I protect remote state through Entra RBAC, restricted storage networking and applicable data-protection controls such as versioning.<br>• **Fact:** State can contain connection strings, secrets and resource metadata. |
| **F7.** Why use Terraform modules? | • **Answer:** I use reusable Terraform modules for networking, AKS, ACR and other shared infrastructure components. Modules reduce duplication and allow versioned platform standards.<br>• **Fact:** Modules encapsulate repeated combinations of resources, inputs and outputs. |
| **F8.** variables vs locals vs outputs? | • **Answer:** Input variables let callers configure Terraform modules, locals compute reusable values inside a module, and outputs expose selected results.<br>• **Fact:** Use variables for inputs from a caller, locals for expressions within a module and outputs for values consumers need. |
| **F9.** Data source vs resource? | • **Answer:** A Terraform resource declares infrastructure that Terraform manages, while a data source reads information about an existing object.<br>• **Fact:** A data source queries an object Terraform does not create or own; a managed resource represents something Terraform may update or… |
| **F10.** What is state drift vs code change? | • **Answer:** State drift is a difference between real infrastructure and Terraform's tracked view or intended configuration; a code change is a planned modification to that intent.<br>• **Fact:** Before treating drift as an error, determine whether an external change was approved. |

**Cornell summary:** I protect remote state through Entra RBAC, restricted storage networking and applicable data-protection controls such as versioning.

### Cornell page 16 — Earlier foundation / batch-topic questions — F1–F15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **F11.** Is terraform apply safe after a failed plan? | • **Answer:** I would not assume terraform apply is safe following a failed plan or interrupted apply. I would check state and live Azure resources and generate a new plan after resolving the error.<br>• **Fact:** A failed command does not guarantee every resource was rolled back. |
| **F12.** What is WIF in our Azure DevOps Terraform pipeline? | • **Answer:** Workload Identity Federation allows Azure DevOps to exchange a short-lived OIDC assertion for Microsoft Entra credentials without a stored service principal secret.<br>• **Fact:** The pipeline obtains a short-lived OIDC token, and Entra exchanges it for Azure credentials. |
| **F13.** How do Terraform backend and provider authenticate? | • **Answer:** The Terraform Azure Blob backend needs access to state storage, while the AzureRM provider needs permissions on the resources it provisions.<br>• **Fact:** Azure Blob backend permissions and infrastructure provisioning permissions are distinct concerns. |
| **F14.** What are Terraform workspaces vs separate environment directories? | • **Answer:** Terraform workspaces can select separate state instances under one root configuration. Separate environment root directories let Dev and Prod have clearer dedicated inputs and execution boundaries.<br>• **Fact:** Workspaces are a way to select different state instances within one root configuration. |
| **F15.** How do you test Terraform modules? | • **Answer:** I would write Terraform test cases for module behavior where appropriate and run terraform test in CI when those files exist.<br>• **Fact:** Unit-style tests validate module behavior using authored test cases; a pipeline that only runs `terraform validate` is not proof… |

**Cornell summary:** I would not assume terraform apply is safe following a failed plan or interrupted apply. I would check state and live Azure resources and generate a new plan after resolving the error.

## Last-minute Cornell recall

- **Cause:** Name the failing layer, not only the symptom.
- **Control:** State the precise YAML, IAM, Terraform, Docker, Helm or Kubernetes mechanism that enforces the fix.
- **Proof:** Give one command or observable result that confirms success.
- **ReleaseGuard:** Distinguish current Dev implementation from proposed Production and platform governance.

**Coverage:** 79 original question/scenario cues retained (Q: 24, M: 15, R: 15, T: 10, F: 15). The former long prose and large example blocks were deliberately replaced with concise Cornell notes. GitHub PR diff preserves the original for reference.
