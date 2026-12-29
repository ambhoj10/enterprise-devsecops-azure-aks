# Priority 7 — Platform Engineering & Backstage: Interview Revision Guide

> **40 preparation Q&A + 15 mock scenarios.** Natural first-person spoken answers, why/how and practical reference. **Mock not attempted; no scores.**
>
> **Experience boundary:** User has experience with Backstage onboarding, Internal Developer Portal and Golden Paths. Fully deploying Backstage in ReleaseGuard is a proposed design. ReleaseGuard currently uses GitHub, Azure DevOps pipelines, Terraform, ACR and AKS. **No monitoring, observability or SRE topics.**

## Part A — 40 preparation questions

## Batch 1 — Questions 1–5

### Q1. What is platform engineering?

**Spoken answer:** “I would treat the internal platform as a product that enables secure self-service, with reusable CI/CD, Terraform and Helm interfaces. I would prioritize repeated engineering friction over one-off requests. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** catalog-info.yaml.

### Q2. How does it differ from DevOps?

**Spoken answer:** “DevOps is a collaboration and delivery approach; platform engineering provides reusable products that teams consume. I would reduce ticket-based handoffs without eliminating application ownership. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** kind: Component.

### Q3. What is an Internal Developer Portal?

**Spoken answer:** “I would give engineers one discovery and self-service entry point for approved workflows, metadata and docs. I would keep GitHub and Azure DevOps as underlying authorized systems. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** spec.owner: group:default/<real-team>.

### Q4. What is Backstage?

**Spoken answer:** “I would use Backstage as a pluggable portal for catalog, scaffolding, documentation and integrations. Its existence does not mean AKS is deployed or that security enforcement is automatic. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** Backstage Scaffolder Template.

### Q5. What does the Software Catalog contain?

**Spoken answer:** “I would register Components, APIs, Systems, Resources, Users and Groups with correct owners. Catalog metadata provides discoverability and does not replace Terraform state. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** GitHub PR + required Azure DevOps template.

## Batch 2 — Questions 6–10

### Q6. What is a Component entity?

**Spoken answer:** “I would represent ReleaseGuard FastAPI as a service Component and Vite frontend separately, with ownership and lifecycle. I would link their source and system relationships. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** catalog-info.yaml.

### Q7. What is a System entity?

**Spoken answer:** “I would group related backend, frontend and API components under ReleaseGuard System. A System is a catalog abstraction, not an AKS namespace. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** kind: Component.

### Q8. What is a Resource entity?

**Spoken answer:** “I would document the PostgreSQL database or ACR as a catalog Resource with real ownership. Terraform and Helm remain authoritative for the deployed resource. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** spec.owner: group:default/<real-team>.

### Q9. How are APIs cataloged?

**Spoken answer:** “I would register a versioned OpenAPI definition and connect providesApi and consumesApi relationships. I would check the published contract matches the FastAPI implementation. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** Backstage Scaffolder Template.

### Q10. How do entity references work?

**Spoken answer:** “I would use kind:namespace/name identifiers consistently and link ownedBy or partOf relations. I would validate missing owners or references before merging catalog changes. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** GitHub PR + required Azure DevOps template.

## Batch 3 — Questions 11–15

### Q11. How do you register catalog-info.yaml?

**Spoken answer:** “I would store metadata in GitHub and register its repository location in Backstage. I would protect changes through a PR and validate syntax and ownership. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** catalog-info.yaml.

### Q12. What is Backstage Scaffolder?

**Spoken answer:** “I would use a controlled Template to produce approved service skeletons, Dockerfiles, Helm charts and pipeline configuration. Execution actions must use minimum permissions. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** kind: Component.

### Q13. What is a Golden Path?

**Spoken answer:** “I would define a supported default from repository creation through tests and controlled AKS deployment. Security enforcement remains in Azure DevOps checks and cloud RBAC. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** spec.owner: group:default/<real-team>.

### Q14. Design a FastAPI Golden Path.

**Spoken answer:** “I would generate minimal FastAPI code, Dockerfile, tests, OpenAPI documentation, Helm values and a catalog entity. I would wire SonarQube, Sonatype and Trivy into approved CI. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** Backstage Scaffolder Template.

### Q15. Design a Vite frontend Golden Path.

**Spoken answer:** “I would scaffold Node/Vite source, npm lockfile, multi-stage Nginx Dockerfile and API route expectations. I would validate build assets, nginx config and container security. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** GitHub PR + required Azure DevOps template.

## Batch 4 — Questions 16–20

### Q16. How do template parameters work?

**Spoken answer:** “I would validate service name, repo owner, team and supported stack using explicit schemas. Backend actions must validate authorization, not trust only the form. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** catalog-info.yaml.

### Q17. How do you version shared templates?

**Spoken answer:** “I would tag reviewed template revisions and test changes in a fixture repository before broad rollout. Existing repositories need a separate upgrade process. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** kind: Component.

### Q18. How do you make Golden Path security mandatory?

**Spoken answer:** “I would use central Azure DevOps extends plus Required template checks on publishing service connections. I would restrict ACR push identities so bypassing Backstage cannot bypass security. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** spec.owner: group:default/<real-team>.

### Q19. How does Backstage permissioning work?

**Spoken answer:** “I would implement scoped decisions for template use, catalog mutations and privileged actions. I would test downstream GitHub and Azure authorization separately. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** Backstage Scaffolder Template.

### Q20. How do Users and Groups relate?

**Spoken answer:** “I would map real organizational ownership into Group entities and associate Components with them. Catalog ownership is not an automatic grant of Azure RBAC. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** GitHub PR + required Azure DevOps template.

## Batch 5 — Questions 21–25

### Q21. How are scaffolder secrets protected?

**Spoken answer:** “I would use short-lived, scoped credentials and avoid printing or writing secrets into generated repositories. High-impact publishing actions should be restricted by policy. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** catalog-info.yaml.

### Q22. How do you onboard an existing service?

**Spoken answer:** “I would register catalog metadata in the existing GitHub repository rather than recreate infrastructure. I would validate owner, CI links and documented API. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** kind: Component.

### Q23. How would you integrate Azure DevOps?

**Spoken answer:** “I would expose approved pipeline links or integrations and preserve authorization in Azure DevOps. A portal button should not run Production jobs as a universal admin. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** spec.owner: group:default/<real-team>.

### Q24. How would you integrate Terraform?

**Spoken answer:** “I would generate a reviewed Terraform change or repository PR rather than execute ad-hoc cloud creation. Terraform state and CI approvals remain the source of truth. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** Backstage Scaffolder Template.

### Q25. What is TechDocs?

**Spoken answer:** “I would publish version-controlled technical documentation through Backstage's TechDocs integration. Teams would review updates in GitHub with implementation changes. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** GitHub PR + required Azure DevOps template.

## Batch 6 — Questions 26–30

### Q26. What is a self-service platform API?

**Spoken answer:** “I would expose a stable, validated interface to perform authorized workflows such as scaffolding and pipeline onboarding. I would design actions to be auditable and preferably idempotent. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** catalog-info.yaml.

### Q27. How do you measure developer experience?

**Spoken answer:** “I would collect onboarding lead time, first successful approved build and developer feedback. Portal login count alone is a weak success metric. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** kind: Component.

### Q28. How do you avoid becoming a ticket bottleneck?

**Spoken answer:** “I would automate repeatable workflows and delegate safe parameters to application teams. Exceptional changes would have a published review path. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** spec.owner: group:default/<real-team>.

### Q29. How do you manage ownership at scale?

**Spoken answer:** “I would require real Group ownership on components, keep CODEOWNERS aligned and audit orphaned services. Ownership changes would be reviewed through PRs. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** Backstage Scaffolder Template.

### Q30. How do you validate catalog schema?

**Spoken answer:** “I would run validation on catalog-info.yaml, entity names and references before merging. I would make the validation status mandatory for protected branches. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** GitHub PR + required Azure DevOps template.

## Batch 7 — Questions 31–35

### Q31. How do you handle leaked scaffolder tokens?

**Spoken answer:** “I would revoke the token, inspect generated repositories and logs, repair the template action and rerun security tests. Masking logs does not restore credential safety. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** catalog-info.yaml.

### Q32. What is component lifecycle metadata?

**Spoken answer:** “I would standardize lifecycle values such as experimental, production and deprecated with explicit governance meanings. Lifecycle text does not authorize a Production deployment. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** kind: Component.

### Q33. How do you deprecate services?

**Spoken answer:** “I would identify consuming APIs, coordinate replacement, update catalog lifecycle and maintainers, and remove infrastructure only through approved changes. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** spec.owner: group:default/<real-team>.

### Q34. How do you assess a Backstage plugin?

**Spoken answer:** “I would review maintainer trust, dependencies, permissions, data access and compatibility before installation. I would use a pilot environment and avoid unnecessary privileged plugins. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** Backstage Scaffolder Template.

### Q35. How would you deploy Backstage on AKS?

**Spoken answer:** “I would package it as a non-root Helm workload with secured identity and secret delivery and provision its Azure dependencies via Terraform. This is a proposed architecture, not implemented ReleaseGuard work. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** GitHub PR + required Azure DevOps template.

## Batch 8 — Questions 36–40

### Q36. How do you prevent template misuse?

**Spoken answer:** “I would restrict permitted actions, destination organizations and repository naming, and test hostile inputs. Downstream GitHub and Azure permissions must remain effective. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** catalog-info.yaml.

### Q37. How does portal governance support DevSecOps?

**Spoken answer:** “I would surface approved templates, Sonatype/SonarQube/Trivy evidence and component ownership. Actual policy enforcement would still happen in protected CI and Azure authorizations. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** kind: Component.

### Q38. How do you roll out Backstage to 50 teams?

**Spoken answer:** “I would pilot with a few services, measure onboarding outcomes and iterate on templates and group access. I would expand only after negative security tests pass. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** spec.owner: group:default/<real-team>.

### Q39. How do you manage Golden Path exceptions?

**Spoken answer:** “I would document alternative paths with an owner, rationale, equivalent gates and expiration. Exceptions cannot grant unreviewed ACR publishing access. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** Backstage Scaffolder Template.

### Q40. Design the enterprise Backstage platform.

**Spoken answer:** “I would connect Catalog, Scaffolder and TechDocs to GitHub, Azure DevOps and Terraform/Helm with least privilege. I would use Golden Paths as self-service products, enforce CI/cloud controls independently and measure useful adoption. I would verify authorization and ownership before allowing a platform action to change an application or environment.”

**Why/how:** Backstage metadata, developer self-service and downstream GitHub/Azure permissions are separate layers. Use a versioned template, an accountable owner and an enforceable control at the system of record.

**Practical check:** GitHub PR + required Azure DevOps template.

## Part B — 15 scenario mock questions with study answers

> When taken: Technical /4 + Practical /3 + Lead reasoning /3. No scores assigned yet.

### M1. Nonexistent catalog owner

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Validate Group refs, correct catalog-info.yaml through PR and block registration of invalid ownership. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M2. Generated repo lacks Sonatype

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Fix scaffolder template and independently require Azure DevOps central security template plus protected publishing. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M3. Template leaks credential

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Revoke it, inspect generated content and outputs, repair and retest the action. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M4. Plugin requests GitHub org admin

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Reject overbroad scope and review integration permission alternatives. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M5. Frontend template builds but routes /api incorrectly

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Validate Nginx/Gateway route assumptions before template release. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M6. Backstage unavailable at release time

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Keep direct governed GitHub/ADO deployment path independent and recover the portal. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M7. Duplicate entity IDs

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Fix namespace/kind/name collisions and enforce schema validation. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M8. Deleted service remains in catalog

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Reconcile registration and retire metadata with review. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M9. Scaffolder provisions untracked Azure resource

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Require Terraform PR and approved apply, remove ad-hoc privileged action. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M10. User creates repo in another team

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Check Backstage permissions and underlying GitHub authorization; deny unauthorized destination. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M11. OpenAPI entity missing

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Publish contract and link providesApi/consumesApi references. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M12. Generated CODEOWNERS ineffective

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Require code-owner review in active branch rulesets. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M13. Template upgrade breaks new services

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Roll back template version, fix fixture tests and phase rollout. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M14. Onboarding backlog grows

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Create self-service Golden Paths with safe defaults and measurable outcomes. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

### M15. Design Backstage for enterprise

**Model spoken answer:** “I would identify the affected service and underlying authorization boundary. Present catalog, docs and scaffolding with downstream protected identities, security gates and adoption measures. I would validate the fix through a pilot and retain evidence before rolling it out to other teams.”

## Part C — Practical Backstage examples

### ReleaseGuard Component metadata (illustrative)

```yaml
apiVersion: backstage.io/v1alpha1
kind: Component
metadata:
  name: releaseguard-backend
  description: ReleaseGuard FastAPI backend
  annotations:
    github.com/project-slug: ambhoj10/enterprise-devsecops-azure-aks
spec:
  type: service
  lifecycle: experimental
  owner: group:default/<actual-owner>
  system: releaseguard
```

### Minimal Scaffolder Template skeleton

```yaml
apiVersion: scaffolder.backstage.io/v1beta3
kind: Template
metadata:
  name: fastapi-azure-aks
  title: FastAPI with Azure DevOps and AKS
spec:
  owner: group:default/<actual-owner>
  type: service
  parameters:
    - title: Service details
      required: [name]
      properties:
        name:
          type: string
          title: Service name
  steps:
    - id: generate
      name: Render approved skeleton
      action: fetch:template
      input:
        url: ./skeleton
        values:
          name: ${{ parameters.name }}
```

This example needs a real registered Group, a skeleton and installed approved actions; it does not automatically publish a repo or deploy Azure resources.

### Golden Path flow

```text
Backstage portal → reviewed source template → GitHub PR & CODEOWNERS
→ Azure DevOps centrally required CI (SonarQube, Sonatype, Trivy)
→ restricted WIF ACR publisher → immutable image digest
→ Terraform/Helm → AKS
```

### Key differences

| Concept | Correct answer |
|---|---|
| Catalog entity | Metadata and ownership, not proof of deployment |
| Scaffolder | Authorized repository/template generation |
| Golden Path | Supported developer workflow, not a hard security boundary |
| TechDocs | Version-controlled documentation made discoverable |
| Backstage permissions | Portal/action authorization, not replacement for GitHub/Azure RBAC |
| Template adoption | Measure onboarding outcomes, not only logins |

## References

- [Backstage Catalog](https://backstage.io/docs/features/software-catalog/)
- [Backstage Scaffolder](https://backstage.io/docs/features/software-templates/)
- [Backstage Permissions](https://backstage.io/docs/permissions/overview/)
- [Backstage TechDocs](https://backstage.io/docs/features/techdocs/)

After PR merge, run `git switch main && git pull --ff-only origin main && git status && git log -1 --oneline`.
