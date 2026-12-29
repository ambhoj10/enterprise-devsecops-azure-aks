# GitHub Enterprise & GitHub Actions — Lead DevOps Interview Revision Guide

> **Cornell quick-revision format:** The **Cue** column is the interview question. **Notes** contain only two short bullets: the answer and one supporting fact or command. Review the cues without looking at the notes, then summarize each group aloud.
> **Experience boundary:** ReleaseGuard currently uses GitHub, Azure DevOps WIF, Terraform, ACR and Dev AKS for FastAPI, Vite/Nginx and PostgreSQL. Production and advanced enterprise controls are proposed unless verified. **Do not claim unimplemented work.**
> **Scope:** Interview prep only; no Monitoring / Observability / SRE. Existing mock grades are retained when recorded in question headings; unattempted mocks are not graded.

**Original guide context:** ReleaseGuard: enterprise-devsecops-azure-aks. Study companion to the Terraform, Azure/AKS, Azure DevOps YAML, and CI/CD Testing & Deployment guides. Experience boundary (important): ReleaseGuard currently stores code on GitHub and uses Azure DevOps for CI/CD, with Azure DevOps workload identity federation (`sc-azure-dev-wif`) and Dev AKS. Scope exclusion: No Monitoring, Observability or SRE scenarios.

## Cornell cue-and-notes pages

### Cornell page 1 — Batch 1: Enterprise governance and Actions fundamentals

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q1.** What is GitHub Enterprise and how does it differ from standard GitHub? | • **Answer:** I would use GitHub Enterprise to govern repositories at organization scale with teams, SSO, rulesets, audit capabilities and Actions policies.<br>• **Fact:** Enterprise scope and identity features depend on plan and deployment model. |
| **Q2.** How would you protect main across enterprise repositories? | • **Answer:** I would require PRs, passing CI checks, reviewer and CODEOWNERS approvals, and restrict force pushes and deletion.<br>• **Fact:** Require code-owner reviews explicitly; file ownership is not file-edit authorization. |
| **Q3.** Explain workflow, jobs, steps, actions and runners. | • **Answer:** A workflow is an event-triggered YAML file containing jobs. Jobs execute on runners and consist of steps that use actions or shell commands.<br>• **Fact:** Independent jobs may run in parallel; needs forms a dependency gate. |
| **Q4.** How do you configure PR, push and manual triggers? | • **Answer:** I would trigger validation on pull requests to main, post-merge checks on push to main, and controlled operations with workflowdispatch.<br>• **Fact:** workflowcall invokes a reusable workflow; workflowdispatch permits manual invocation. |
| **Q5.** How do GitHub rulesets differ from branch protection? | • **Answer:** I would use organization rulesets when consistent rules must apply across repositories. They support mandatory reviews and status checks, evaluate mode and carefully limited bypass actors.<br>• **Fact:** Enforcement must be Active; Evaluate does not block changes. |

**Cornell summary:** I would use GitHub Enterprise to govern repositories at organization scale with teams, SSO, rulesets, audit capabilities and Actions policies.

### Cornell page 2 — Batch 2: Dependencies, environments, secrets, runners, reuse

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q6.** How do you define job dependencies? | • **Answer:** I would run independent FastAPI unit tests, PostgreSQL integration tests and Vite checks concurrently, then require all validation jobs to pass before image publishing.<br>• **Fact:** Sonatype must fail on policy violations and be included in needs. |
| **Q7.** How do you approve Production deployments? | • **Answer:** I would protect a production environment with required reviewers and deployment-branch restrictions. The deployment job must reference that environment.<br>• **Fact:** Protection rules are configured in repository settings, not created merely by environment: production. |
| **Q8.** How do you handle secrets and GITHUB_TOKEN? | • **Answer:** I would use secrets for sensitive information, set token permissions minimally, and use OIDC instead of Azure client secrets.<br>• **Fact:** A generated GITHUBTOKEN has job-specific authorization; it is not an Azure login token. |
| **Q9.** GitHub-hosted versus self-hosted runners? | • **Answer:** I prefer GitHub-hosted isolated runners for routine PR validation. I would use dedicated ephemeral self-hosted runners only when approved workloads need private networking or special hardware.<br>• **Fact:** A private VM without inbound public connectivity still allows malicious code to access resources reachable from inside. |
| **Q10.** What are reusable workflows? | • **Answer:** I would centralize approved CI workflows with workflowcall and version them in a platform repository. Application teams would pass validated inputs rather than copy YAML.<br>• **Fact:** A reusable workflow being available does not force an application repository to use it. |

**Cornell summary:** I would run independent FastAPI unit tests, PostgreSQL integration tests and Vite checks concurrently, then require all validation jobs to pass before image publishing.

### Cornell page 3 — Batch 3: Variables, OIDC, artifacts, matrix, concurrency

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q11.** Secrets, vars, and env: explain. | • **Answer:** Secrets carry confidential values, vars carry non-sensitive configuration and env injects environment variables to a workflow, job or step.<br>• **Fact:** Use `${{ secrets.X }}`, `${{ vars.X }}`, and `${{ env.X }}` in GitHub expressions. |
| **Q12.** How would GitHub Actions use Azure OIDC? | • **Answer:** I would configure an Entra federated credential matching GitHub's real issuer, subject and audience. The authorized job requests id-token: write and uses azure/login with identity and tenant IDs.<br>• **Fact:** A branch-based subject does not necessarily match a job referencing environment: production; account for immutable subject… |
| **Q13.** Workflow artifacts versus dependency caching? | • **Answer:** I would use artifacts to preserve test results and approved image-digest metadata across jobs or workflow runs.<br>• **Fact:** Cross-workflow artifacts must be retrieved from the specific authorized run; never select solely by ambiguous name. |
| **Q14.** How do matrix builds work? | • **Answer:** I would use strategy.matrix to test the actual supported Python and operating-system combinations while sharing one YAML definition.<br>• **Fact:** fail-fast false doesn't make failures acceptable. |
| **Q15.** How do you prevent concurrent GitHub deployments? | • **Answer:** I would use one stable concurrency group for every workflow modifying a given AKS Helm release.<br>• **Fact:** All writers must share the same concurrency group; default pending behavior may replace an older pending run. |

**Cornell summary:** Secrets carry confidential values, vars carry non-sensitive configuration and env injects environment variables to a workflow, job or step.

### Cornell page 4 — Batch 4: Reusable workflow architecture and attack surfaces

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q16.** Reusable workflows versus composite actions? | • **Answer:** I use reusable workflows for multi-job CI/CD processes with independent runners and permissions. I use composite actions for reusable step sequences within a job.<br>• **Fact:** Reusable workflow invoked at jobs.&lt;job&gt;.uses; composite action at steps[].uses. |
| **Q17.** How do you pass outputs between jobs? | • **Answer:** I would write a runtime-generated tag or digest to GITHUBOUTPUT, expose the step output at job scope, and read it from needs in the downstream job.<br>• **Fact:** This passes outputs inside one workflow; separate workflows need securely scoped artifact or release metadata retrieval. |
| **Q18.** Why is pull_request_target dangerous? | • **Answer:** pullrequesttarget can run in a privileged base-repository context. I would not check out and execute external contributor code or shell-interpolate untrusted metadata there.<br>• **Fact:** Use env to pass untrusted PR metadata into scripts, never inline GitHub expressions as shell source. |
| **Q19.** How would you enforce GITHUB_TOKEN and approved Actions? | • **Answer:** I would default to read-only token permissions and grant specific write scopes only to authorized jobs.<br>• **Fact:** write-all is inappropriate for normal pipelines; organization restrictions still apply. |
| **Q20.** How would you secure self-hosted runners? | • **Answer:** I would isolate privileged runners in restricted groups, make them ephemeral where possible and minimize their network access and Azure RBAC.<br>• **Fact:** Runner-group access, image hygiene, ephemeral lifecycle, and cloud authorization are separate controls. |

**Cornell summary:** I use reusable workflows for multi-job CI/CD processes with independent runners and permissions. I use composite actions for reusable step sequences within a job.

### Cornell page 5 — Batch 5: Identity, access, ownership, rulesets, audit

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q21.** Explain SAML SSO and SCIM in GitHub Enterprise. | • **Answer:** I would integrate Entra ID as the identity provider: SAML handles authentication and SCIM handles supported provisioning and deprovisioning.<br>• **Fact:** GitHub identity capabilities depend on enterprise identity model and plan. |
| **Q22.** How would you design organization teams and repository roles? | • **Answer:** I would grant repository access through application, platform and security teams rather than direct individual assignment wherever feasible.<br>• **Fact:** CODEOWNERS reviewers need the necessary write access; a team assignment alone does not prevent edits. |
| **Q23.** How do you enforce CODEOWNERS? | • **Answer:** I would map Terraform and Helm files to the platform team, pipelines to DevOps and security to security reviewers.<br>• **Fact:** CODEOWNERS without a required review rule doesn't block a merge. |
| **Q24.** How would you handle ruleset bypass in emergencies? | • **Answer:** I would restrict bypass rights to designated authorized actors and prefer PR-only bypass where available.<br>• **Fact:** Evaluate mode is informational; Active mode actually enforces. |
| **Q25.** How can audit logs support security governance? | • **Answer:** I would review audit events for access changes, ruleset changes, bypasses and application authorizations.<br>• **Fact:** An audit log shows activity; it does not itself prevent an unauthorized change. |

**Cornell summary:** I would integrate Entra ID as the identity provider: SAML handles authentication and SCIM handles supported provisioning and deprovisioning.

### Cornell page 6 — Batch 6: Practical troubleshooting scenarios

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q26.** OIDC to Azure fails AADSTS700213. Troubleshoot. | • **Answer:** I would inspect the exact issuer, subject and audience from the GitHub token and compare them with the Entra federated credential.<br>• **Fact:** GitHub Actions issuer differs from Azure DevOps WIF issuer. Avoid guessing legacy subject names. |
| **Q27.** Why does a required check remain Pending on a docs-only PR? | • **Answer:** A workflow-level paths filter skipped the entire workflow, but branch rulesets still expect its check.<br>• **Fact:** Do not simply make backend validation optional; mergegroup triggers may also be needed for merge queue. |
| **Q28.** Private reusable workflow not found: troubleshoot. | • **Answer:** I would verify the path, ref and workflowcall trigger, then inspect the central private repository's Actions access policy.<br>• **Fact:** Called reusable workflow cannot elevate GITHUBTOKEN scopes beyond caller. |
| **Q29.** Self-hosted runner stuck Queued: troubleshoot. | • **Answer:** I would check whether a runner is online and idle, its runner group authorizes the repository, and its labels match runs-on.<br>• **Fact:** Matching labels and group are required simultaneously; a running service does not prove connectivity. |
| **Q30.** GITHUB_TOKEN 403 Resource not accessible by integration. | • **Answer:** I would identify the API endpoint and its required token permission.<br>• **Fact:** Only the authorized publishing job should receive write scope. |

**Cornell summary:** I would inspect the exact issuer, subject and audience from the GitHub token and compare them with the Entra federated credential.

### Cornell page 7 — Batch 7: Enterprise security incidents and authorization

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q31.** What if a secret is leaked into workflow logs? | • **Answer:** I would stop affected jobs, revoke or rotate the credential at its issuer and preserve relevant evidence.<br>• **Fact:** Log deletion does not invalidate an exposed credential. |
| **Q32.** How do you handle a compromised third-party action? | • **Answer:** I would disable affected executions, block the action through organization policy and identify every affected workflow and run.<br>• **Fact:** Pin a real reviewed full commit SHA; never invent one or trust a moved tag. |
| **Q33.** How do you isolate privileged PR automation? | • **Answer:** I would run untrusted code on pullrequest with read-only permissions and no internal runner access.<br>• **Fact:** Privileged workflows and PR code must not share a trust boundary. |
| **Q34.** An Admin bypassed branch protection. What do you do? | • **Answer:** I would inspect applicable rulesets, administrator exemptions and bypass actors.<br>• **Fact:** CODEOWNERS assigns reviewers, not file write restriction. |
| **Q35.** Two Production workflows obtain OIDC tokens. Why? | • **Answer:** Both workflows can share the same trusted repository environment subject, issuer and audience.<br>• **Fact:** Environment-only OIDC trust does not inherently identify one workflow file. |

**Cornell summary:** I would stop affected jobs, revoke or rotate the credential at its issuer and preserve relevant evidence.

### Cornell page 8 — Batch 8: Architecture, supply chain, integration and migration

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q36.** How would you standardize GitHub repository governance across 100 application teams? | • **Answer:** I would standardize onboarding through approved repository templates, organization teams, Active rulesets, CODEOWNERS and centrally approved Actions workflows.<br>• **Fact:** An enterprise policy is not equivalent to a repository README recommendation; it must be configured and enforced. |
| **Q37.** How would you protect the Docker image supply chain and verify provenance? | • **Answer:** I would build a container only after mandatory application and dependency validation, then scan the resulting image with Trivy.<br>• **Fact:** Git commit SHA is source identity, image digest is artifact identity, and provenance supports traceability but does not replace… |
| **Q38.** How do GitHub and Azure DevOps work together for ReleaseGuard? | • **Answer:** Our current ReleaseGuard source, Terraform, Helm and Azure Pipelines YAML live in GitHub.<br>• **Fact:** The GitHub App or source connection authorizes repository access; Azure DevOps WIF authorizes Azure resources. |
| **Q39.** How do you migrate Azure DevOps CI/CD to GitHub Actions without disrupting Terraform or Helm? | • **Answer:** I would inventory all pipeline stages, Terraform backends, approvals and cloud identities first.<br>• **Fact:** State locking does not guarantee release ownership, and Helm releases must not have two independent deployment writers. |
| **Q40.** Design the secure end-to-end enterprise GitHub Actions platform. | • **Answer:** I would enforce organization rulesets, CODEOWNERS and least-privilege teams, then require centrally managed pull-request test and security workflows.<br>• **Fact:** Governance, CI evidence, image identity, cloud authentication and deployment authorization are independent layers that must all… |

**Cornell summary:** I would standardize onboarding through approved repository templates, organization teams, Active rulesets, CODEOWNERS and centrally approved Actions workflows.

### Cornell page 9 — Part B — 15 strict mock scenarios with corrected answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M1.** Branch protection bypass by Admin | • **Answer:** I would verify which ruleset exemptions or bypass actors allowed Admin to push.<br>• **Fact:** Original strict mock score: 5/10. Focus on root cause, precise configuration, and the enforceable control. |
| **M2.** Azure OIDC subject mismatch | • **Answer:** The credential may have been configured for Azure DevOps or for GitHub branch identity while the job references production environment.<br>• **Fact:** Original strict mock score: 6/10. Focus on root cause, precise configuration, and the enforceable control. |
| **M3.** Required check stuck Pending for docs change | • **Answer:** The path filter skips the workflow entirely, but the ruleset still expects the required check.<br>• **Fact:** Original strict mock score: 4/10. Focus on root cause, precise configuration, and the enforceable control. |
| **M4.** Third-party action tag compromised | • **Answer:** I would stop affected workflows, block the action, identify all 12 repos and compromised workflow runs, and assess tokens, secrets and build artifacts.<br>• **Fact:** Original strict mock score: 6/10. Focus on root cause, precise configuration, and the enforceable control. |
| **M5.** Production environment OIDC reused by another workflow | • **Answer:** An environment-only subject, issuer and audience can match for different workflow files.<br>• **Fact:** Original strict mock score: 4/10. Focus on root cause, precise configuration, and the enforceable control. |

**Cornell summary:** I would verify which ruleset exemptions or bypass actors allowed Admin to push.

### Cornell page 10 — Part B — 15 strict mock scenarios with corrected answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M6.** Security scan failed but image was published | • **Answer:** The Build job listed only unit-tests under needs, so the failed security-scan did not gate image publication.<br>• **Fact:** Original strict mock score: 4/10. Focus on root cause, precise configuration, and the enforceable control. |
| **M7.** Simultaneous Helm upgrade runs | • **Answer:** Two jobs attempted to change one Helm release, which triggered the operation-in-progress error.<br>• **Fact:** Original strict mock score: 6/10. Focus on root cause, precise configuration, and the enforceable control. |
| **M8.** Application removed security reusable workflow | • **Answer:** Reusable workflows don't automatically become mandatory.<br>• **Fact:** Original strict mock score: 6/10. Focus on root cause, precise configuration, and the enforceable control. |
| **M9.** Untrusted PR compromised private runner | • **Answer:** A malicious PR executed code inside a runner that could access internal AKS and artifacts.<br>• **Fact:** Original strict mock score: 5/10. Focus on root cause, precise configuration, and the enforceable control. |
| **M10.** GITHUB_TOKEN release 403 | • **Answer:** Creating a GitHub Release needs contents: write, whereas the workflow grants contents: read.<br>• **Fact:** Original strict mock score: 5/10. Focus on root cause, precise configuration, and the enforceable control. |

**Cornell summary:** The Build job listed only unit-tests under needs, so the failed security-scan did not gate image publication.

### Cornell page 11 — Part B — 15 strict mock scenarios with corrected answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M11.** Private reusable workflow inaccessible | • **Answer:** I would verify the path and ref, then enable the appropriate organization access from the central private workflow repository.<br>• **Fact:** Original strict mock score: 7/10. Focus on root cause, precise configuration, and the enforceable control. |
| **M12.** Two Terraform CI/CD platforms share state | • **Answer:** Azure Blob leases protect against simultaneous state modifications but not against conflicting release order, policy bypass or bad plans.<br>• **Fact:** Original strict mock score: 7/10. Focus on root cause, precise configuration, and the enforceable control. |
| **M13.** Same Git SHA rebuilt with different Docker digest | • **Answer:** Base image tags, dependencies and build inputs can change even when the source commit is unchanged.<br>• **Fact:** Original strict mock score: 6/10. Focus on root cause, precise configuration, and the enforceable control. |
| **M14.** Hotfix while main contains unreleased features | • **Answer:** I would branch from the exact Production commit, apply the minimal fix, run required tests and scans and get expedited controlled approval.<br>• **Fact:** Original strict mock score: 7/10. Focus on root cause, precise configuration, and the enforceable control. |
| **M15.** Enterprise governance and migration architecture | • **Answer:** I would govern repositories through rulesets, teams and CODEOWNERS, enforce centrally approved tests and security jobs, and promote scanned ACR image digests.<br>• **Fact:** Original strict mock score: 6/10. Focus on root cause, precise configuration, and the enforceable control. |

**Cornell summary:** I would verify the path and ref, then enable the appropriate organization access from the central private workflow repository.

## Last-minute Cornell recall

- **Cause:** Name the failing layer, not only the symptom.
- **Control:** State the precise YAML, IAM, Terraform, Docker, Helm or Kubernetes mechanism that enforces the fix.
- **Proof:** Give one command or observable result that confirms success.
- **ReleaseGuard:** Distinguish current Dev implementation from proposed Production and platform governance.

**Coverage:** 55 original question/scenario cues retained (Q: 40, M: 15). The former long prose and large example blocks were deliberately replaced with concise Cornell notes. GitHub PR diff preserves the original for reference.
