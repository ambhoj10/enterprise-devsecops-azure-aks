# Priority 7 — Platform Engineering & Backstage: Interview Revision Guide

> **Cornell quick-revision format:** The **Cue** column is the interview question. **Notes** contain only two short bullets: the answer and one supporting fact or command. Review the cues without looking at the notes, then summarize each group aloud.
> **Experience boundary:** ReleaseGuard currently uses GitHub, Azure DevOps WIF, Terraform, ACR and Dev AKS for FastAPI, Vite/Nginx and PostgreSQL. Production and advanced enterprise controls are proposed unless verified. **Do not claim unimplemented work.**
> **Scope:** Interview prep only; no Monitoring / Observability / SRE. Existing mock grades are retained when recorded in question headings; unattempted mocks are not graded.

**Original guide context:** 40 preparation Q&A + 15 mock scenarios. Natural first-person spoken answers, why/how and practical reference. Experience boundary: User has experience with Backstage onboarding, Internal Developer Portal and Golden Paths.

## Cornell cue-and-notes pages

### Cornell page 1 — Batch 1 — Questions 1–5

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q1.** What is platform engineering? | • **Answer:** I would treat the internal platform as a product that enables secure self-service, with reusable CI/CD, Terraform and Helm interfaces.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q2.** How does it differ from DevOps? | • **Answer:** DevOps is a collaboration and delivery approach; platform engineering provides reusable products that teams consume.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q3.** What is an Internal Developer Portal? | • **Answer:** I would give engineers one discovery and self-service entry point for approved workflows, metadata and docs.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q4.** What is Backstage? | • **Answer:** I would use Backstage as a pluggable portal for catalog, scaffolding, documentation and integrations. Its existence does not mean AKS is deployed or that security enforcement is automatic.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q5.** What does the Software Catalog contain? | • **Answer:** I would register Components, APIs, Systems, Resources, Users and Groups with correct owners. Catalog metadata provides discoverability and does not replace Terraform state.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |

**Cornell summary:** I would treat the internal platform as a product that enables secure self-service, with reusable CI/CD, Terraform and Helm interfaces.

### Cornell page 2 — Batch 2 — Questions 6–10

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q6.** What is a Component entity? | • **Answer:** I would represent ReleaseGuard FastAPI as a service Component and Vite frontend separately, with ownership and lifecycle.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q7.** What is a System entity? | • **Answer:** I would group related backend, frontend and API components under ReleaseGuard System. A System is a catalog abstraction, not an AKS namespace.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q8.** What is a Resource entity? | • **Answer:** I would document the PostgreSQL database or ACR as a catalog Resource with real ownership. Terraform and Helm remain authoritative for the deployed resource.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q9.** How are APIs cataloged? | • **Answer:** I would register a versioned OpenAPI definition and connect providesApi and consumesApi relationships. I would check the published contract matches the FastAPI implementation.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q10.** How do entity references work? | • **Answer:** I would use kind:namespace/name identifiers consistently and link ownedBy or partOf relations. I would validate missing owners or references before merging catalog changes.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |

**Cornell summary:** I would represent ReleaseGuard FastAPI as a service Component and Vite frontend separately, with ownership and lifecycle.

### Cornell page 3 — Batch 3 — Questions 11–15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q11.** How do you register catalog-info.yaml? | • **Answer:** I would store metadata in GitHub and register its repository location in Backstage. I would protect changes through a PR and validate syntax and ownership.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q12.** What is Backstage Scaffolder? | • **Answer:** I would use a controlled Template to produce approved service skeletons, Dockerfiles, Helm charts and pipeline configuration.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q13.** What is a Golden Path? | • **Answer:** I would define a supported default from repository creation through tests and controlled AKS deployment. Security enforcement remains in Azure DevOps checks and cloud RBAC.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q14.** Design a FastAPI Golden Path. | • **Answer:** I would generate minimal FastAPI code, Dockerfile, tests, OpenAPI documentation, Helm values and a catalog entity.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q15.** Design a Vite frontend Golden Path. | • **Answer:** I would scaffold Node/Vite source, npm lockfile, multi-stage Nginx Dockerfile and API route expectations.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |

**Cornell summary:** I would store metadata in GitHub and register its repository location in Backstage. I would protect changes through a PR and validate syntax and ownership.

### Cornell page 4 — Batch 4 — Questions 16–20

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q16.** How do template parameters work? | • **Answer:** I would validate service name, repo owner, team and supported stack using explicit schemas. Backend actions must validate authorization, not trust only the form.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q17.** How do you version shared templates? | • **Answer:** I would tag reviewed template revisions and test changes in a fixture repository before broad rollout. Existing repositories need a separate upgrade process.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q18.** How do you make Golden Path security mandatory? | • **Answer:** I would use central Azure DevOps extends plus Required template checks on publishing service connections.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q19.** How does Backstage permissioning work? | • **Answer:** I would implement scoped decisions for template use, catalog mutations and privileged actions. I would test downstream GitHub and Azure authorization separately.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q20.** How do Users and Groups relate? | • **Answer:** I would map real organizational ownership into Group entities and associate Components with them. Catalog ownership is not an automatic grant of Azure RBAC.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |

**Cornell summary:** I would validate service name, repo owner, team and supported stack using explicit schemas. Backend actions must validate authorization, not trust only the form.

### Cornell page 5 — Batch 5 — Questions 21–25

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q21.** How are scaffolder secrets protected? | • **Answer:** I would use short-lived, scoped credentials and avoid printing or writing secrets into generated repositories.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q22.** How do you onboard an existing service? | • **Answer:** I would register catalog metadata in the existing GitHub repository rather than recreate infrastructure. I would validate owner, CI links and documented API.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q23.** How would you integrate Azure DevOps? | • **Answer:** I would expose approved pipeline links or integrations and preserve authorization in Azure DevOps. A portal button should not run Production jobs as a universal admin.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q24.** How would you integrate Terraform? | • **Answer:** I would generate a reviewed Terraform change or repository PR rather than execute ad-hoc cloud creation. Terraform state and CI approvals remain the source of truth.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q25.** What is TechDocs? | • **Answer:** I would publish version-controlled technical documentation through Backstage's TechDocs integration. Teams would review updates in GitHub with implementation changes.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |

**Cornell summary:** I would use short-lived, scoped credentials and avoid printing or writing secrets into generated repositories.

### Cornell page 6 — Batch 6 — Questions 26–30

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q26.** What is a self-service platform API? | • **Answer:** I would expose a stable, validated interface to perform authorized workflows such as scaffolding and pipeline onboarding.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q27.** How do you measure developer experience? | • **Answer:** I would collect onboarding lead time, first successful approved build and developer feedback. Portal login count alone is a weak success metric.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q28.** How do you avoid becoming a ticket bottleneck? | • **Answer:** I would automate repeatable workflows and delegate safe parameters to application teams. Exceptional changes would have a published review path.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q29.** How do you manage ownership at scale? | • **Answer:** I would require real Group ownership on components, keep CODEOWNERS aligned and audit orphaned services. Ownership changes would be reviewed through PRs.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q30.** How do you validate catalog schema? | • **Answer:** I would run validation on catalog-info.yaml, entity names and references before merging. I would make the validation status mandatory for protected branches.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |

**Cornell summary:** I would expose a stable, validated interface to perform authorized workflows such as scaffolding and pipeline onboarding.

### Cornell page 7 — Batch 7 — Questions 31–35

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q31.** How do you handle leaked scaffolder tokens? | • **Answer:** I would revoke the token, inspect generated repositories and logs, repair the template action and rerun security tests.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q32.** What is component lifecycle metadata? | • **Answer:** I would standardize lifecycle values such as experimental, production and deprecated with explicit governance meanings.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q33.** How do you deprecate services? | • **Answer:** I would identify consuming APIs, coordinate replacement, update catalog lifecycle and maintainers, and remove infrastructure only through approved changes.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q34.** How do you assess a Backstage plugin? | • **Answer:** I would review maintainer trust, dependencies, permissions, data access and compatibility before installation.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q35.** How would you deploy Backstage on AKS? | • **Answer:** I would package it as a non-root Helm workload with secured identity and secret delivery and provision its Azure dependencies via Terraform.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |

**Cornell summary:** I would revoke the token, inspect generated repositories and logs, repair the template action and rerun security tests.

### Cornell page 8 — Batch 8 — Questions 36–40

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q36.** How do you prevent template misuse? | • **Answer:** I would restrict permitted actions, destination organizations and repository naming, and test hostile inputs.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q37.** How does portal governance support DevSecOps? | • **Answer:** I would surface approved templates, Sonatype/SonarQube/Trivy evidence and component ownership. Actual policy enforcement would still happen in protected CI and Azure authorizations.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q38.** How do you roll out Backstage to 50 teams? | • **Answer:** I would pilot with a few services, measure onboarding outcomes and iterate on templates and group access.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q39.** How do you manage Golden Path exceptions? | • **Answer:** I would document alternative paths with an owner, rationale, equivalent gates and expiration. Exceptions cannot grant unreviewed ACR publishing access.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |
| **Q40.** Design the enterprise Backstage platform. | • **Answer:** I would connect Catalog, Scaffolder and TechDocs to GitHub, Azure DevOps and Terraform/Helm with least privilege.<br>• **Fact:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. |

**Cornell summary:** I would restrict permitted actions, destination organizations and repository naming, and test hostile inputs.

### Cornell page 9 — Part B — 15 scenario mock questions with study answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M1.** Nonexistent catalog owner | • **Answer:** I would identify the affected service and underlying authorization boundary. Validate Group refs, correct catalog-info.yaml through PR and block registration of invalid ownership.<br>• **Fact:** State the enforcing control and verify the result. |
| **M2.** Generated repo lacks Sonatype | • **Answer:** I would identify the affected service and underlying authorization boundary. Fix scaffolder template and independently require Azure DevOps central security template plus protected publishing.<br>• **Fact:** State the enforcing control and verify the result. |
| **M3.** Template leaks credential | • **Answer:** I would identify the affected service and underlying authorization boundary. Revoke it, inspect generated content and outputs, repair and retest the action.<br>• **Fact:** State the enforcing control and verify the result. |
| **M4.** Plugin requests GitHub org admin | • **Answer:** I would identify the affected service and underlying authorization boundary. Reject overbroad scope and review integration permission alternatives.<br>• **Fact:** State the enforcing control and verify the result. |
| **M5.** Frontend template builds but routes /api incorrectly | • **Answer:** I would identify the affected service and underlying authorization boundary. Validate Nginx/Gateway route assumptions before template release.<br>• **Fact:** State the enforcing control and verify the result. |

**Cornell summary:** I would identify the affected service and underlying authorization boundary. Validate Group refs, correct catalog-info.yaml through PR and block registration of invalid ownership.

### Cornell page 10 — Part B — 15 scenario mock questions with study answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M6.** Backstage unavailable at release time | • **Answer:** I would identify the affected service and underlying authorization boundary. Keep direct governed GitHub/ADO deployment path independent and recover the portal.<br>• **Fact:** State the enforcing control and verify the result. |
| **M7.** Duplicate entity IDs | • **Answer:** I would identify the affected service and underlying authorization boundary. Fix namespace/kind/name collisions and enforce schema validation.<br>• **Fact:** State the enforcing control and verify the result. |
| **M8.** Deleted service remains in catalog | • **Answer:** I would identify the affected service and underlying authorization boundary. Reconcile registration and retire metadata with review.<br>• **Fact:** State the enforcing control and verify the result. |
| **M9.** Scaffolder provisions untracked Azure resource | • **Answer:** I would identify the affected service and underlying authorization boundary. Require Terraform PR and approved apply, remove ad-hoc privileged action.<br>• **Fact:** State the enforcing control and verify the result. |
| **M10.** User creates repo in another team | • **Answer:** I would identify the affected service and underlying authorization boundary. Check Backstage permissions and underlying GitHub authorization; deny unauthorized destination.<br>• **Fact:** State the enforcing control and verify the result. |

**Cornell summary:** I would identify the affected service and underlying authorization boundary. Keep direct governed GitHub/ADO deployment path independent and recover the portal.

### Cornell page 11 — Part B — 15 scenario mock questions with study answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M11.** OpenAPI entity missing | • **Answer:** I would identify the affected service and underlying authorization boundary. Publish contract and link providesApi/consumesApi references.<br>• **Fact:** State the enforcing control and verify the result. |
| **M12.** Generated CODEOWNERS ineffective | • **Answer:** I would identify the affected service and underlying authorization boundary. Require code-owner review in active branch rulesets.<br>• **Fact:** State the enforcing control and verify the result. |
| **M13.** Template upgrade breaks new services | • **Answer:** I would identify the affected service and underlying authorization boundary. Roll back template version, fix fixture tests and phase rollout.<br>• **Fact:** State the enforcing control and verify the result. |
| **M14.** Onboarding backlog grows | • **Answer:** I would identify the affected service and underlying authorization boundary. Create self-service Golden Paths with safe defaults and measurable outcomes.<br>• **Fact:** State the enforcing control and verify the result. |
| **M15.** Design Backstage for enterprise | • **Answer:** I would identify the affected service and underlying authorization boundary. Present catalog, docs and scaffolding with downstream protected identities, security gates and adoption measures.<br>• **Fact:** `description: ReleaseGuard FastAPI backend` |

**Cornell summary:** I would identify the affected service and underlying authorization boundary. Publish contract and link providesApi/consumesApi references.

## Last-minute Cornell recall

- **Cause:** Name the failing layer, not only the symptom.
- **Control:** State the precise YAML, IAM, Terraform, Docker, Helm or Kubernetes mechanism that enforces the fix.
- **Proof:** Give one command or observable result that confirms success.
- **ReleaseGuard:** Distinguish current Dev implementation from proposed Production and platform governance.

**Coverage:** 55 original question/scenario cues retained (Q: 40, M: 15). The former long prose and large example blocks were deliberately replaced with concise Cornell notes. GitHub PR diff preserves the original for reference.
