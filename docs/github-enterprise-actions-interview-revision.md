# GitHub Enterprise & GitHub Actions — Lead DevOps Interview Revision Guide

> **ReleaseGuard**: [enterprise-devsecops-azure-aks](https://github.com/ambhoj10/enterprise-devsecops-azure-aks). Study companion to the Terraform, Azure/AKS, Azure DevOps YAML, and CI/CD Testing & Deployment guides.
>
> **Use case:** Lead DevOps Engineer interviews. Each question has a natural first-person spoken answer, concise Why/how, and smallest relevant configuration/command. Examples use fictitious my-org teams and placeholder credentials—substitute real approved values.
>
> **Experience boundary (important):** ReleaseGuard currently stores code on GitHub and uses **Azure DevOps** for CI/CD, with Azure DevOps workload identity federation (`sc-azure-dev-wif`) and Dev AKS. GitHub Enterprise administration, organization rulesets, GitHub Actions CD, Production approvals, provenance, advanced canaries and runner infrastructure are **interview-ready proposed patterns** unless separately implemented. Do not claim these have been implemented.
>
> **Scope exclusion:** No Monitoring, Observability or SRE scenarios.

## Navigation

- [Part A — 40 preparation questions in eight batches](#part-a--40-preparation-questions-in-eight-batches)
- [Part B — 15 strict mock scenarios with corrected answers](#part-b--15-strict-mock-scenarios-with-corrected-answers)
- [Part C — Highest-priority retest topics](#part-c--highest-priority-retest-topics)
- [Part D — Exact syntax and interview command sheet](#part-d--exact-syntax-and-interview-command-sheet)
- [Part E — ReleaseGuard-specific factual architecture boundary](#part-e--releaseguard-specific-factual-architecture-boundary)

## Part A — 40 preparation questions in eight batches

## Batch 1: Enterprise governance and Actions fundamentals

### Q1. What is GitHub Enterprise and how does it differ from standard GitHub?

**Spoken answer:** I would use GitHub Enterprise to govern repositories at organization scale with teams, SSO, rulesets, audit capabilities and Actions policies. I would standardize collaboration without giving every team administrative access. I would distinguish hosted GitHub Enterprise Cloud from self-hosted Enterprise Server.

**Why/how:** Enterprise scope and identity features depend on plan and deployment model.

**Minimal configuration / commands:**

```text
Organization → Settings → Repository → Rulesets
```

### Q2. How would you protect main across enterprise repositories?

**Spoken answer:** I would require PRs, passing CI checks, reviewer and CODEOWNERS approvals, and restrict force pushes and deletion. I would use organization-level rulesets for consistent protection, restrict bypass actors and periodically test direct pushes. I would never rely on CODEOWNERS alone to block merges.

**Why/how:** Require code-owner reviews explicitly; file ownership is not file-edit authorization.

**Minimal configuration / commands:**

```text
Settings → Rules → Rulesets → target main → Active
```

### Q3. Explain workflow, jobs, steps, actions and runners.

**Spoken answer:** A workflow is an event-triggered YAML file containing jobs. Jobs execute on runners and consist of steps that use actions or shell commands. I would put required dependencies in needs and limit permissions by job.

**Why/how:** Independent jobs may run in parallel; needs forms a dependency gate.

**Minimal configuration / commands:**

```text
jobs:\n  test:\n    runs-on: ubuntu-latest\n    steps:\n      - uses: actions/checkout@v4
```

### Q4. How do you configure PR, push and manual triggers?

**Spoken answer:** I would trigger validation on pull requests to main, post-merge checks on push to main, and controlled operations with workflow_dispatch. I would review filters carefully because skipping a required workflow can leave a required check Pending. Deployment authorization remains a separate control.

**Why/how:** workflow_call invokes a reusable workflow; workflow_dispatch permits manual invocation.

**Minimal configuration / commands:**

```text
on:\n  pull_request:\n    branches: [main]\n  push:\n    branches: [main]\n  workflow_dispatch:
```

### Q5. How do GitHub rulesets differ from branch protection?

**Spoken answer:** I would use organization rulesets when consistent rules must apply across repositories. They support mandatory reviews and status checks, evaluate mode and carefully limited bypass actors. I would check cumulative applicable rules rather than assuming a single branch protection rule governs all access.

**Why/how:** Enforcement must be Active; Evaluate does not block changes.

**Minimal configuration / commands:**

```text
Org Settings → Repository → Rulesets → New branch ruleset
```
## Batch 2: Dependencies, environments, secrets, runners, reuse

### Q6. How do you define job dependencies?

**Spoken answer:** I would run independent FastAPI unit tests, PostgreSQL integration tests and Vite checks concurrently, then require all validation jobs to pass before image publishing. I would specify every prerequisite in needs, because a job not listed as a dependency cannot block publication simply by failing.

**Why/how:** Sonatype must fail on policy violations and be included in needs.

**Minimal configuration / commands:**

```text
build-and-push:\n  needs: [unit-tests, integration-tests, security-scan]\n  runs-on: ubuntu-latest
```

### Q7. How do you approve Production deployments?

**Spoken answer:** I would protect a production environment with required reviewers and deployment-branch restrictions. The deployment job must reference that environment. I would also restrict Azure identity use, because environment approval alone is not a sufficient cloud security boundary.

**Why/how:** Protection rules are configured in repository settings, not created merely by environment: production.

**Minimal configuration / commands:**

```text
jobs:\n  deploy:\n    environment: production\n    runs-on: ubuntu-latest
```

### Q8. How do you handle secrets and GITHUB_TOKEN?

**Spoken answer:** I would use secrets for sensitive information, set token permissions minimally, and use OIDC instead of Azure client secrets. I would not expose credentials to untrusted PR code. I would scope secrets and deployment permissions to the smallest authorized context.

**Why/how:** A generated GITHUB_TOKEN has job-specific authorization; it is not an Azure login token.

**Minimal configuration / commands:**

```text
permissions:\n  contents: read\n  id-token: write
```

### Q9. GitHub-hosted versus self-hosted runners?

**Spoken answer:** I prefer GitHub-hosted isolated runners for routine PR validation. I would use dedicated ephemeral self-hosted runners only when approved workloads need private networking or special hardware. I would never run external PR code on an internal AKS-connected privileged runner.

**Why/how:** A private VM without inbound public connectivity still allows malicious code to access resources reachable from inside.

**Minimal configuration / commands:**

```text
runs-on: ubuntu-latest\n# trusted jobs only: group: aks-deployment-runners
```

### Q10. What are reusable workflows?

**Spoken answer:** I would centralize approved CI workflows with workflow_call and version them in a platform repository. Application teams would pass validated inputs rather than copy YAML. To make these controls mandatory, I would use required workflow rulesets and protect the central workflow and publishing credentials.

**Why/how:** A reusable workflow being available does not force an application repository to use it.

**Minimal configuration / commands:**

```text
on:\n  workflow_call:\njobs:\n  test:\n    runs-on: ubuntu-latest
```
## Batch 3: Variables, OIDC, artifacts, matrix, concurrency

### Q11. Secrets, vars, and env: explain.

**Spoken answer:** Secrets carry confidential values, vars carry non-sensitive configuration and env injects environment variables to a workflow, job or step. I would choose environment-scoped controls for Production and avoid writing secret values to logs. I would not regard masking as proof that a leaked secret is safe.

**Why/how:** Use `${{ secrets.X }}`, `${{ vars.X }}`, and `${{ env.X }}` in GitHub expressions.

**Minimal configuration / commands:**

```text
env:\n  ACR_NAME: ${{ vars.ACR_NAME }}
```

### Q12. How would GitHub Actions use Azure OIDC?

**Spoken answer:** I would configure an Entra federated credential matching GitHub's real issuer, subject and audience. The authorized job requests id-token: write and uses azure/login with identity and tenant IDs. I would restrict federation to approved deployment workflow identity and grant minimum Azure RBAC.

**Why/how:** A branch-based subject does not necessarily match a job referencing environment: production; account for immutable subject formats.

**Minimal configuration / commands:**

```text
- uses: azure/login@v2\n  with:\n    client-id: ${{ vars.AZURE_CLIENT_ID }}\n    tenant-id: ${{ vars.AZURE_TENANT_ID }}\n    subscription-id: ${{ vars.AZURE_SUBSCRIPTION_ID }}
```

### Q13. Workflow artifacts versus dependency caching?

**Spoken answer:** I would use artifacts to preserve test results and approved image-digest metadata across jobs or workflow runs. I would cache npm or Python download data to speed repeat builds. Caches are disposable acceleration, not trusted release records.

**Why/how:** Cross-workflow artifacts must be retrieved from the specific authorized run; never select solely by ambiguous name.

**Minimal configuration / commands:**

```text
- uses: actions/upload-artifact@v4\n  with:\n    name: approved-image-digest\n    path: image-digest.txt
```

### Q14. How do matrix builds work?

**Spoken answer:** I would use strategy.matrix to test the actual supported Python and operating-system combinations while sharing one YAML definition. I would use max-parallel to control runner demand and fail-fast false to collect all compatibility results. Any required matrix failure must block promotion.

**Why/how:** fail-fast false doesn't make failures acceptable.

**Minimal configuration / commands:**

```text
strategy:\n  fail-fast: false\n  max-parallel: 2\n  matrix:\n    python-version: ['3.12','3.13']
```

### Q15. How do you prevent concurrent GitHub deployments?

**Spoken answer:** I would use one stable concurrency group for every workflow modifying a given AKS Helm release. I would avoid canceling an active Helm upgrade and consider queue: max where every eligible queued run must execute. I would check candidate freshness before deploy, since serialization alone doesn't guarantee version ordering.

**Why/how:** All writers must share the same concurrency group; default pending behavior may replace an older pending run.

**Minimal configuration / commands:**

```text
concurrency:\n  group: releaseguard-dev-backend\n  queue: max
```
## Batch 4: Reusable workflow architecture and attack surfaces

### Q16. Reusable workflows versus composite actions?

**Spoken answer:** I use reusable workflows for multi-job CI/CD processes with independent runners and permissions. I use composite actions for reusable step sequences within a job. I would centralize governance at the workflow level while keeping small repeatable commands in composite actions.

**Why/how:** Reusable workflow invoked at jobs.<job>.uses; composite action at steps[].uses.

**Minimal configuration / commands:**

```text
jobs:\n  ci:\n    uses: ./.github/workflows/shared-ci.yml\n# Composite step: - uses: ./.github/actions/setup
```

### Q17. How do you pass outputs between jobs?

**Spoken answer:** I would write a runtime-generated tag or digest to GITHUB_OUTPUT, expose the step output at job scope, and read it from needs in the downstream job. I would not recalculate a dynamic tag independently. For image promotion, I would preserve a registry digest instead of a mutable tag.

**Why/how:** This passes outputs inside one workflow; separate workflows need securely scoped artifact or release metadata retrieval.

**Minimal configuration / commands:**

```text
echo "image_tag=$IMAGE_TAG" >> "$GITHUB_OUTPUT"\n# needs.build.outputs.image_tag
```

### Q18. Why is pull_request_target dangerous?

**Spoken answer:** pull_request_target can run in a privileged base-repository context. I would not check out and execute external contributor code or shell-interpolate untrusted metadata there. For code tests I would use unprivileged pull_request with read-only permissions.

**Why/how:** Use env to pass untrusted PR metadata into scripts, never inline GitHub expressions as shell source.

**Minimal configuration / commands:**

```text
on: pull_request\npermissions:\n  contents: read
```

### Q19. How would you enforce GITHUB_TOKEN and approved Actions?

**Spoken answer:** I would default to read-only token permissions and grant specific write scopes only to authorized jobs. I would enforce enterprise Actions allowlists and reviewed full-commit pinning and protect changes to workflows. A compromised third-party action should be contained and investigated, not merely retagged.

**Why/how:** write-all is inappropriate for normal pipelines; organization restrictions still apply.

**Minimal configuration / commands:**

```text
permissions:\n  contents: read\n# release job: contents: write
```

### Q20. How would you secure self-hosted runners?

**Spoken answer:** I would isolate privileged runners in restricted groups, make them ephemeral where possible and minimize their network access and Azure RBAC. Untrusted PR tests would use hosted runners with no private connectivity. Following compromise I would quarantine and rebuild the runner, and rotate exposed credentials.

**Why/how:** Runner-group access, image hygiene, ephemeral lifecycle, and cloud authorization are separate controls.

**Minimal configuration / commands:**

```text
runs-on:\n  group: secure-linux-runners\n  labels: [linux, x64]
```
## Batch 5: Identity, access, ownership, rulesets, audit

### Q21. Explain SAML SSO and SCIM in GitHub Enterprise.

**Spoken answer:** I would integrate Entra ID as the identity provider: SAML handles authentication and SCIM handles supported provisioning and deprovisioning. I would distinguish personal account organizations from Enterprise Managed Users and use approved groups and least privilege. Offboarding should revoke access promptly.

**Why/how:** GitHub identity capabilities depend on enterprise identity model and plan.

**Minimal configuration / commands:**

```text
Entra ID → Enterprise applications → GitHub; GitHub organization SSO settings
```

### Q22. How would you design organization teams and repository roles?

**Spoken answer:** I would grant repository access through application, platform and security teams rather than direct individual assignment wherever feasible. I would use Read, Triage, Write, Maintain and Admin appropriately and minimize Admin seats. I would review inherited organization permissions and team membership regularly.

**Why/how:** CODEOWNERS reviewers need the necessary write access; a team assignment alone does not prevent edits.

**Minimal configuration / commands:**

```text
Organization → Teams → Repositories → Assign role
```

### Q23. How do you enforce CODEOWNERS?

**Spoken answer:** I would map Terraform and Helm files to the platform team, pipelines to DevOps and security to security reviewers. I would enable required code-owner reviews in the main branch ruleset and protect the CODEOWNERS file itself. This creates an approval gate, not exclusive write access to a path.

**Why/how:** CODEOWNERS without a required review rule doesn't block a merge.

**Minimal configuration / commands:**

```text
/terraform/ @my-org/platform-team\n/pipelines/ @my-org/devops-team\n/security/ @my-org/security-team
```

### Q24. How would you handle ruleset bypass in emergencies?

**Spoken answer:** I would restrict bypass rights to designated authorized actors and prefer PR-only bypass where available. Every exception would have a documented reason, limited scope and auditable record. I would test non-bypass users against a protected branch and inspect ruleset insights and audit events.

**Why/how:** Evaluate mode is informational; Active mode actually enforces.

**Minimal configuration / commands:**

```text
Organization → Settings → Repository → Rulesets → Bypass permissions
```

### Q25. How can audit logs support security governance?

**Spoken answer:** I would review audit events for access changes, ruleset changes, bypasses and application authorizations. I would preserve evidence and configure approved external audit log streaming where longer retention is required. Audit evidence supplements preventative branch and identity controls.

**Why/how:** An audit log shows activity; it does not itself prevent an unauthorized change.

**Minimal configuration / commands:**

```text
Enterprise → Settings → Audit log
```
## Batch 6: Practical troubleshooting scenarios

### Q26. OIDC to Azure fails AADSTS700213. Troubleshoot.

**Spoken answer:** I would inspect the exact issuer, subject and audience from the GitHub token and compare them with the Entra federated credential. An environment subject and a branch subject can differ despite identical repository and identity IDs. I would fix the trust match then separately verify Azure RBAC.

**Why/how:** GitHub Actions issuer differs from Azure DevOps WIF issuer. Avoid guessing legacy subject names.

**Minimal configuration / commands:**

```text
az ad app federated-credential list --id <application-object-id> --output json
```

### Q27. Why does a required check remain Pending on a docs-only PR?

**Spoken answer:** A workflow-level paths filter skipped the entire workflow, but branch rulesets still expect its check. I would trigger an always-running final gate and conditionally run expensive backend tests using changed-path detection. The gate must fail whenever relevant tests fail or unexpectedly do not execute.

**Why/how:** Do not simply make backend validation optional; merge_group triggers may also be needed for merge queue.

**Minimal configuration / commands:**

```text
required-gate:\n  if: always()\n  needs: [changes, backend-tests]
```

### Q28. Private reusable workflow not found: troubleshoot.

**Spoken answer:** I would verify the path, ref and workflow_call trigger, then inspect the central private repository's Actions access policy. I would authorize only needed caller repositories and confirm that the caller's Actions policy allows the workflow. If it runs but fails with 403, I would review inherited token permissions.

**Why/how:** Called reusable workflow cannot elevate GITHUB_TOKEN scopes beyond caller.

**Minimal configuration / commands:**

```text
Central repo → Settings → Actions → General → Access
```

### Q29. Self-hosted runner stuck Queued: troubleshoot.

**Spoken answer:** I would check whether a runner is online and idle, its runner group authorizes the repository, and its labels match runs-on. I would review runner service, diagnostic files and outbound GitHub connectivity. I would add safe runner capacity rather than send a sensitive job to an unrestricted machine.

**Why/how:** Matching labels and group are required simultaneously; a running service does not prove connectivity.

**Minimal configuration / commands:**

```text
ls -lt _diag/\n# Inspect Actions → Runners group, status, labels
```

### Q30. GITHUB_TOKEN 403 Resource not accessible by integration.

**Spoken answer:** I would identify the API endpoint and its required token permission. A Release creation generally needs contents: write, not write-all; a PR comment may need issues or pull-requests write depending on endpoint. I would also check fork restrictions and higher-level organizational policies.

**Why/how:** Only the authorized publishing job should receive write scope.

**Minimal configuration / commands:**

```text
jobs:\n  release:\n    permissions:\n      contents: write
```
## Batch 7: Enterprise security incidents and authorization

### Q31. What if a secret is leaked into workflow logs?

**Spoken answer:** I would stop affected jobs, revoke or rotate the credential at its issuer and preserve relevant evidence. I would restrict access to the logs, investigate any misuse and remove the exposure following incident policy. I would avoid set -x, unnecessary secrets and persistent Azure client credentials.

**Why/how:** Log deletion does not invalidate an exposed credential.

**Minimal configuration / commands:**

```text
gh run view <run-id> --repo <owner>/<repo> --log
```

### Q32. How do you handle a compromised third-party action?

**Spoken answer:** I would disable affected executions, block the action through organization policy and identify every affected workflow and run. I would investigate exposed tokens and artifacts, rotate credentials as necessary, and restore CI with a vetted immutable pinned revision. I would enforce approved action policies and least-privilege job scopes.

**Why/how:** Pin a real reviewed full commit SHA; never invent one or trust a moved tag.

**Minimal configuration / commands:**

```text
- uses: vendor/action@<verified-40-character-commit-sha>
```

### Q33. How do you isolate privileged PR automation?

**Spoken answer:** I would run untrusted code on pull_request with read-only permissions and no internal runner access. If a pull_request_target workflow is needed for PR metadata, it must not execute contributor code or inject titles into shell scripts. I would treat attacker-controlled artifacts as untrusted across workflows.

**Why/how:** Privileged workflows and PR code must not share a trust boundary.

**Minimal configuration / commands:**

```text
on: pull_request\npermissions:\n  contents: read
```

### Q34. An Admin bypassed branch protection. What do you do?

**Spoken answer:** I would inspect applicable rulesets, administrator exemptions and bypass actors. I would enforce organization-level active rulesets and restrict bypass to accountable emergency actors using PR-only bypass where supported. I would validate direct pushes are rejected and examine audit evidence.

**Why/how:** CODEOWNERS assigns reviewers, not file write restriction.

**Minimal configuration / commands:**

```text
git push origin HEAD:main # should be rejected for no-bypass identity
```

### Q35. Two Production workflows obtain OIDC tokens. Why?

**Spoken answer:** Both workflows can share the same trusted repository environment subject, issuer and audience. I would restrict federation to approved workflow identity using supported job_workflow_ref claims or appropriate subject customization, plus protected environment rules and workflow reviews. I would scope Production Azure RBAC to just the necessary resources.

**Why/how:** Environment-only OIDC trust does not inherently identify one workflow file.

**Minimal configuration / commands:**

```text
# Approved deployment workflow reference: job_workflow_ref
```
## Batch 8: Architecture, supply chain, integration and migration

### Q36. How would you standardize GitHub repository governance across 100 application teams?

**Spoken answer:** "I would standardize onboarding through approved repository templates, organization teams, Active rulesets, CODEOWNERS and centrally approved Actions workflows. I would mandate PR reviews, code-owner approvals and passing checks, while providing teams flexibility in non-security implementation details. I would restrict bypass actors and validate adoption across the organization."

**Why/how:** An enterprise policy is not equivalent to a repository README recommendation; it must be configured and enforced.

**Minimal configuration / command:**

```text
Organization → Settings → Repository → Rulesets → Active
Require PR, CODEOWNERS and approved CI checks
```

### Q37. How would you protect the Docker image supply chain and verify provenance?

**Spoken answer:** "I would build a container only after mandatory application and dependency validation, then scan the resulting image with Trivy. I would publish the approved image to ACR by its immutable digest and preserve the CI run, source SHA, security evidence and provenance attestation. Production CD would verify the approved digest and provenance before deploying the exact artifact tested in Dev."

**Why/how:** Git commit SHA is source identity, image digest is artifact identity, and provenance supports traceability but does not replace security scans.

**Minimal configuration / command:**

```text
acrdevsecopsdevci.azurecr.io/releaseguard-backend@sha256:<approved-digest>
# GitHub Actions: actions/attest with subject-name + subject-digest
```

### Q38. How do GitHub and Azure DevOps work together for ReleaseGuard?

**Spoken answer:** "Our current ReleaseGuard source, Terraform, Helm and Azure Pipelines YAML live in GitHub. Azure DevOps integrates with GitHub for CI triggers and uses its own WIF service connection to authenticate to Azure. I would keep GitHub branch governance independent of Azure deployment authorization, requiring approved PR checks before merge and separate Azure access controls for pipelines."

**Why/how:** The GitHub App or source connection authorizes repository access; Azure DevOps WIF authorizes Azure resources. These are separate identities.

**Minimal configuration / command:**

```yaml
- task: AzureCLI@2
  inputs:
    azureSubscription: sc-azure-dev-wif
    scriptType: bash
    scriptLocation: inlineScript
    inlineScript: az account show --output table
```

### Q39. How do you migrate Azure DevOps CI/CD to GitHub Actions without disrupting Terraform or Helm?

**Spoken answer:** "I would inventory all pipeline stages, Terraform backends, approvals and cloud identities first. I would migrate CI validation before CD, configure GitHub OIDC and protected environments, and use the same existing Azure Blob remote state. I would explicitly disable competing Azure DevOps apply and Helm write permissions before allowing GitHub Actions to deploy and require a reviewed Terraform plan prior to cutover."

**Why/how:** State locking does not guarantee release ownership, and Helm releases must not have two independent deployment writers.

**Minimal configuration / command:**

```bash
terraform init -input=false
terraform state list
terraform plan -input=false -out=tfplan
# Review plan; enable authorized GitHub apply only after old writer disabled.
```

### Q40. Design the secure end-to-end enterprise GitHub Actions platform.

**Spoken answer:** "I would enforce organization rulesets, CODEOWNERS and least-privilege teams, then require centrally managed pull-request test and security workflows. CI would test FastAPI and Vite, validate PostgreSQL/API integrations and run SonarQube, Sonatype and Trivy before publishing immutable ACR image digests. I would use protected GitHub environments, workflow-scoped OIDC federation and minimum Azure RBAC for Dev and Production, with controlled Helm concurrency and recovery. I would migrate deployment ownership incrementally from Azure DevOps to GitHub Actions without enabling simultaneous infrastructure writers."

**Why/how:** Governance, CI evidence, image identity, cloud authentication and deployment authorization are independent layers that must all be enforced.

**Minimal configuration / command:**

```text
Protected GitHub PR → Required tests/security → ACR SHA256
→ Dev AKS smoke tests → Production approval + OIDC → AKS
```

## Part B — 15 strict mock scenarios with corrected answers

**Original scores:** M1 5, M2 6, M3 4, M4 6, M5 4, M6 4, M7 6, M8 6, M9 5, M10 5, M11 7, M12 7, M13 6, M14 7, M15 6. **Total: 84/150 (56%)**. Each question was scored Technical accuracy /4, Practical /3, Clarity & Lead judgment /3.

### M1. Branch protection bypass by Admin

**Spoken answer:** I would verify which ruleset exemptions or bypass actors allowed Admin to push. I would create Active organization-level rulesets with PR reviews, CODEOWNERS and mandatory checks across the 100 repositories, restrict emergency bypass to authorized PR-only actors, and test a direct push from a user without bypass rights.

**Why/how:** Original strict mock score: 5/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
git push origin HEAD:main # rejected for unauthorized actor
```

### M2. Azure OIDC subject mismatch

**Spoken answer:** The credential may have been configured for Azure DevOps or for GitHub branch identity while the job references production environment. I would compare token issuer, subject and audience against Entra trust, configure the exact approved environment or workflow claims, and protect the environment with branch restrictions and approvals. I would grant minimal Azure RBAC.

**Why/how:** Original strict mock score: 6/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
az ad app federated-credential list --id <application-object-id>
```

### M3. Required check stuck Pending for docs change

**Spoken answer:** The path filter skips the workflow entirely, but the ruleset still expects the required check. I would trigger on all PRs and use path-aware job conditions plus an always-running final gate that passes only when any required backend test succeeds. I would make the final gate the branch-required status and test both docs and backend modifications.

**Why/how:** Original strict mock score: 4/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
required-gate:\n  if: always()\n  needs: [changes, backend-tests]
```

### M4. Third-party action tag compromised

**Spoken answer:** I would stop affected workflows, block the action, identify all 12 repos and compromised workflow runs, and assess tokens, secrets and build artifacts. I would revoke potentially exposed credentials, preserve evidence and restore CI with approved vetted commit-SHA-pinned actions. I would enforce enterprise Actions allowlists and least-privilege tokens.

**Why/how:** Original strict mock score: 6/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
gh run list --repo <owner>/<repo> --limit 100
```

### M5. Production environment OIDC reused by another workflow

**Spoken answer:** An environment-only subject, issuer and audience can match for different workflow files. I would enforce approved reusable workflow identity through job_workflow_ref or supported subject customization, protect environment and workflow modifications, and scope Production Azure identity RBAC narrowly.

**Why/how:** Original strict mock score: 4/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
# job_workflow_ref included in supported federation match
```

### M6. Security scan failed but image was published

**Spoken answer:** The Build job listed only unit-tests under needs, so the failed security-scan did not gate image publication. I would add both test and scan dependencies and configure Sonatype to exit nonzero on blocking policy violations. Organization rulesets and protected publishing identity would make the gate harder to bypass.

**Why/how:** Original strict mock score: 4/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
build-and-push:\n  needs: [unit-tests, security-scan]
```

### M7. Simultaneous Helm upgrade runs

**Spoken answer:** Two jobs attempted to change one Helm release, which triggered the operation-in-progress error. I would use one shared concurrency group, preserve active deployments, configure queueing where appropriate and reject stale candidates before Helm upgrade. All writers, including any remaining Azure DevOps pipeline, must be coordinated.

**Why/how:** Original strict mock score: 6/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
concurrency:\n  group: releaseguard-dev-backend\n  queue: max
```

### M8. Application removed security reusable workflow

**Spoken answer:** Reusable workflows don't automatically become mandatory. I would require a centrally maintained security workflow through organization rulesets, protect workflow changes, restrict ACR publish permission to a vetted OIDC identity, and verify the approved digest at promotion. The merge gate alone is not the only security boundary.

**Why/how:** Original strict mock score: 6/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
# organization rule: require workflows to pass before merge
```

### M9. Untrusted PR compromised private runner

**Spoken answer:** A malicious PR executed code inside a runner that could access internal AKS and artifacts. I would contain and replace that runner, review credentials and access attempts, and run untrusted PR tests on hosted runners without private connectivity. Trusted AKS deployment would use dedicated restricted ephemeral runners and narrow Azure identity.

**Why/how:** Original strict mock score: 5/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
pull_request CI: runs-on: ubuntu-latest
```

### M10. GITHUB_TOKEN release 403

**Spoken answer:** Creating a GitHub Release needs contents: write, whereas the workflow grants contents: read. I would grant only the release job that specific write permission, not write-all, and protect the publishing environment and main branch. I would verify the release tag targets the approved commit.

**Why/how:** Original strict mock score: 5/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
release:\n  permissions:\n    contents: write
```

### M11. Private reusable workflow inaccessible

**Spoken answer:** I would verify the path and ref, then enable the appropriate organization access from the central private workflow repository. I would check workflow_call, allowed callers and the caller's Actions policy. If execution starts but an API call returns 403, I would compare caller and called workflow token permissions.

**Why/how:** Original strict mock score: 7/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
Central repo Settings → Actions → General → Access
```

### M12. Two Terraform CI/CD platforms share state

**Spoken answer:** Azure Blob leases protect against simultaneous state modifications but not against conflicting release order, policy bypass or bad plans. I would migrate CI first, remove Azure DevOps apply authority before GitHub CD cutover, retain the exact remote backend and state key, then validate a GitHub OIDC-authenticated plan before first approved apply.

**Why/how:** Original strict mock score: 7/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
terraform init -input=false && terraform state list && terraform plan
```

### M13. Same Git SHA rebuilt with different Docker digest

**Spoken answer:** Base image tags, dependencies and build inputs can change even when the source commit is unchanged. I would build and scan once, preserve the ACR digest with CI run metadata, deploy exactly repository@sha256 in Dev and Production, and verify the live Pod image identity. Separate CD workflows must fetch a specifically approved CI artifact.

**Why/how:** Original strict mock score: 6/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
kubectl get deploy releaseguard-backend -n <namespace> -o jsonpath='{.spec.template.spec.containers[*].image}'
```

### M14. Hotfix while main contains unreleased features

**Spoken answer:** I would branch from the exact Production commit, apply the minimal fix, run required tests and scans and get expedited controlled approval. I would publish and deploy the hotfix image digest, verify the application, then merge or cherry-pick the change back to main through a reviewed PR.

**Why/how:** Original strict mock score: 7/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
git switch -c hotfix/backend-fix <production-commit>
```

### M15. Enterprise governance and migration architecture

**Spoken answer:** I would govern repositories through rulesets, teams and CODEOWNERS, enforce centrally approved tests and security jobs, and promote scanned ACR image digests. I would configure protected GitHub environments, workflow-scoped OIDC and least-privilege Azure RBAC before moving CD ownership. I would migrate CI then Dev CD and ensure Azure DevOps no longer performs competing applies or Helm upgrades.

**Why/how:** Original strict mock score: 6/10. Focus on root cause, precise configuration, and the enforceable control.

**Minimal configuration / command:**

```text
Governance → Validate → Scan → ACR digest → Dev → Approval → Prod
```


## Part C — Highest-priority retest topics

1. **M3: Stuck required check (4/10):** Workflow-level path filters can skip the entire workflow while a ruleset awaits the check. Trigger broadly; use a path detector, conditional expensive jobs, and an **always-running required gate** that requires backend tests only when backend changed. Include merge_group events when merge queue is enabled.
2. **M5: Production OIDC reuse (4/10):** A trusted environment-only `sub` can be shared by different workflows. Protect the `production` environment, main, workflow files and Azure identity; incorporate `job_workflow_ref` using supported custom OIDC claims or flexible Entra credential matching where available.
3. **M6: Security bypass through missing needs (4/10):** `needs: [unit-tests, security-scan]` is essential. Configure the **scanner's blocking policy and failing exit code**; reporting findings without failing is not an enforcement gate.
4. **M1: Admin branch bypass (5/10):** An Admin exception or listed bypass actor may override branch controls. Use Active organization rulesets, restrict bypass, require code-owner approval explicitly, and test as a no-bypass actor.
5. **M9: Private runner compromise (5/10):** No public inbound access does not make a self-hosted runner safe for untrusted code; attacker code can reach internal resources. Contain, rotate potential credentials, isolate and rebuild the runner. Separate untrusted hosted CI from privileged ephemeral deployment runners.
6. **M10: GITHUB_TOKEN 403 (5/10):** Release creation needs `contents: write`, not `write-all`. Add it narrowly to the authorized publishing job and verify the target tag and commit.

### Four precision contrasts to memorize

| Wrong or incomplete | Interview-ready correction |
|---|---|
| Reusable workflow is automatically mandatory | It becomes mandatory only through enforced rulesets/required checks plus protected artifact publishing authorization |
| CODEOWNERS prevents a developer from editing a file | CODEOWNERS defines reviewers; rulesets must require code-owner approval |
| OIDC production environment means one workflow can deploy | Environment-based trust may authorize more than one workflow; restrict by workflow identity where supported |
| Terraform remote-state lock is enough for migration | A Blob lease coordinates state writers; ownership, approval, source freshness and single-writer CD cutover remain necessary |

## Part D — Exact syntax and interview command sheet

### Job outputs across GitHub Actions jobs

```yaml
name: Output Example
on:
  workflow_dispatch:
jobs:
  build:
    runs-on: ubuntu-latest
    outputs:
      image_tag: ${{ steps.tag.outputs.image_tag }}
    steps:
      - id: tag
        run: |
          echo "image_tag=release-${GITHUB_RUN_ID}" >> "$GITHUB_OUTPUT"
  deploy:
    needs: build
    runs-on: ubuntu-latest
    steps:
      - env:
          IMAGE_TAG: ${{ needs.build.outputs.image_tag }}
        run: echo "$IMAGE_TAG"
```

### Fail-safe required status gate for path-aware backend tests

```yaml
name: PR checks
on:
  pull_request:
    branches: [main]
permissions:
  contents: read
  pull-requests: read
jobs:
  changes:
    runs-on: ubuntu-latest
    outputs:
      backend: ${{ steps.filter.outputs.backend }}
    steps:
      - uses: dorny/paths-filter@v3
        id: filter
        with:
          filters: |
            backend:
              - 'app/backend/**'
              - '.github/workflows/backend-ci.yml'
  backend-tests:
    needs: changes
    if: needs.changes.outputs.backend == 'true'
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: |
          python -m pip install -r app/backend/requirements.txt
          python -m pip install pytest
          python -m pytest app/backend/tests -q
  backend-required:
    needs: [changes, backend-tests]
    if: always()
    runs-on: ubuntu-latest
    steps:
      - env:
          CHANGES: ${{ needs.changes.result }}
          BACKEND: ${{ needs.changes.outputs.backend }}
          TESTS: ${{ needs.backend-tests.result }}
        run: |
          test "$CHANGES" = "success"
          if [ "$BACKEND" = "true" ]; then
            test "$TESTS" = "success"
          else
            test "$TESTS" = "skipped"
          fi
```

Configure the **backend-required** status as the required ruleset check. For enterprise use, pin approved external actions to vetted full commit SHAs. Also extend this example for `merge_group` when using GitHub merge queue.

### Blocking mandatory security dependencies

```yaml
jobs:
  unit-tests:
    runs-on: ubuntu-latest
    steps:
      - run: ./scripts/run-unit-tests.sh
  security-scan:
    runs-on: ubuntu-latest
    steps:
      - run: ./scripts/run-sonatype-blocking-policy.sh
  build-and-push:
    needs: [unit-tests, security-scan]
    runs-on: ubuntu-latest
    steps:
      - run: ./scripts/build-and-push.sh
```

The scripts here are placeholders. A Sonatype scan **must exit nonzero on a blocking violation**, otherwise needs does not help.

### Protected GitHub Production OIDC job

```yaml
jobs:
  deploy-production:
    if: github.ref == 'refs/heads/main'
    environment: production
    runs-on: ubuntu-latest
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: azure/login@v2
        with:
          client-id: ${{ vars.AZURE_PROD_CLIENT_ID }}
          tenant-id: ${{ vars.AZURE_TENANT_ID }}
          subscription-id: ${{ vars.AZURE_PROD_SUBSCRIPTION_ID }}
```

Create a Production environment with required reviewers and branch controls; configure Entra federation to match **actual** issuer, subject and audience and, where supported, approved workflow identity; assign narrow Azure RBAC. No Helm deploy is included above.

### Concurrent Helm deployment control

```yaml
jobs:
  deploy-dev:
    runs-on: ubuntu-latest
    concurrency:
      group: releaseguard-dev-backend
      queue: max
    steps:
      - uses: actions/checkout@v4
      - env:
          COMMIT: ${{ github.sha }}
        run: |
          git fetch origin main
          test "$COMMIT" = "$(git rev-parse origin/main)"
      - run: |
          helm upgrade --install releaseguard-backend \
            ./helm/releaseguard-backend \
            -n development --atomic --wait --timeout 5m
```

Illustrative: Azure/AKS authentication and Helm image configuration are prerequisites. `queue: max` retains pending runs subject to limits but does not itself order them by commit. All writers must share the concurrency group. Do not cancel a live Helm operation without an explicit safe-interruption procedure.

### ACR digest integrity and AKS identity checks

```bash
# Configuration reference; replace digest with an actual approved digest
IMAGE="acrdevsecopsdevci.azurecr.io/releaseguard-backend@sha256:<approved-digest>"

kubectl get deployment releaseguard-backend \
  -n <namespace> \
  -o jsonpath='{.spec.template.spec.containers[*].image}'

kubectl get pods -n <namespace> \
  -l app=releaseguard-backend \
  -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.status.containerStatuses[*].imageID}{"\n"}{end}'
```

### Azure DevOps → GitHub Actions Terraform state ownership transfer

```bash
# Disable Azure DevOps applies first; authenticate approved GitHub identity.
terraform init -input=false
terraform state list
terraform plan -input=false -out=tfplan
terraform show tfplan
# Apply only through approved GitHub deployment authorization, after review.
```

### Emergency hotfix and local main synchronization

```bash
git fetch origin
git switch -c hotfix/backend-fix <deployed-production-commit>
# Edit, test, commit, push, open reviewed hotfix PR and deploy approved digest.
# After hotfix has been integrated into GitHub main via PR:
git switch main
git pull --ff-only origin main
git status
git log -1 --oneline
```

## Part E — ReleaseGuard-specific factual architecture boundary

| Topic | Existing ReleaseGuard baseline | Enterprise interview target |
|---|---|---|
| Source control | GitHub `ambhoj10/enterprise-devsecops-azure-aks` | Organization rulesets, CODEOWNERS and enforced workflows |
| Pipelines | Azure DevOps YAML | GitHub Actions is a proposed alternative |
| Azure trust | Azure DevOps service connection `sc-azure-dev-wif` | GitHub OIDC trust restricted to approved workflow identities |
| Container registry | ACR `acrdevsecopsdevci.azurecr.io` | Digest-approved promotion with verified build provenance |
| Kubernetes | Dev AKS `aks-devsecops-dev-ci` | Dev then protected Production deployments |
| Infrastructure | Terraform Azure remote state in Blob Storage | Single authorized writer during any CD migration |
| Application | FastAPI backend + Node.js/Vite frontend + Kubernetes PostgreSQL | Mandatory tests, security gates and interface compatibility |
| Delivery controls | Dev pipeline and Helm progress | Organization-wide required workflows, Production approvals, controlled rollback |

**Interview framing:** Say *"I would implement ..."* for unimplemented GitHub Enterprise features, not *"We have implemented ..."*. Maintain truthfulness about actual ReleaseGuard accomplishments.

## Official reference links

- [GitHub Actions](https://docs.github.com/en/actions)
- [GitHub rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)
- [GitHub reusable workflows](https://docs.github.com/en/actions/sharing-automations/reusing-workflows)
- [GitHub OIDC in Azure](https://docs.github.com/en/actions/how-tos/security-for-github-actions/security-hardening-your-deployments/configuring-openid-connect-in-azure)
- [GitHub Actions security](https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions)
- [Azure DevOps GitHub repository integration](https://learn.microsoft.com/en-us/azure/devops/pipelines/repos/github)

*Revision note:* Code blocks intentionally favor interview-sized examples. Some are skeletons rather than ready-to-execute workflows; confirm actual repository paths, permissions, approved action commit SHAs, identity trust and chart settings before applying in a real environment.
