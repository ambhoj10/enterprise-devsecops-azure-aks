# Priority 4 — DevSecOps & Security Scanning Interview Revision Guide

> ReleaseGuard · Lead DevOps / DevSecOps Engineer · 40 preparation questions + 15 scenario-based mock questions.
>
> **Actual experience:** SonarQube and Sonatype Lifecycle (Nexus IQ) onboarding and enterprise CI governance. The ReleaseGuard repository is on GitHub; Azure DevOps pipelines use WIF `sc-azure-dev-wif`, images go to ACR, and Dev AKS is the current implementation focus. Trivy, enforceable centralized checks, signed attestations and Production governance are presented as **proposed or interview patterns unless verified as actually implemented**. Do not claim work that hasn't been done.
>
> **Scope:** No monitoring, observability or SRE topics. Values such as severity thresholds and chart paths are examples, not organizational policy facts.

## Part A — 40 interview preparation questions

## Batch 1 — Questions 1–5

### Q1. What is DevSecOps and how do you implement shift-left security?

**Spoken answer:** “I would integrate security controls throughout the development lifecycle rather than make them a final release activity. For ReleaseGuard, CI should check source, dependencies and images before publishing to ACR. I would enforce severity policies centrally and give teams actionable remediation results.”

**Why/how:** Shift-left identifies defects earlier; shift-right controls such as admission complement it, but cannot replace it.

**Minimal command / configuration:**

```text
PR checks → SonarQube → Sonatype → Docker build → Trivy → ACR
```

### Q2. SAST versus SCA versus image scanning?

**Spoken answer:** “I use SonarQube for code quality and supported SAST analysis, Sonatype Lifecycle for third-party dependency SCA and Trivy for container image vulnerabilities. They overlap in findings sometimes but have different input and risk models. I would keep blocking policies explicit per stage.”

**Why/how:** SAST finds code patterns, SCA tracks component risks and image scanning examines OS/application packages.

**Minimal command / configuration:**

```text
SonarQube | Sonatype Nexus IQ | Trivy
```

### Q3. How do you implement SonarQube Quality Gates?

**Spoken answer:** “I would configure a SonarQube project, scan the correct branch or pull request and set a Quality Gate based on agreed new-code standards. I would ensure Azure DevOps waits for the Quality Gate evaluation and fails the release gate on a failed result. Quality checks must not become informational-only reports.”

**Why/how:** The scanner finishing successfully does not mean the server-side Quality Gate passed.

**Minimal command / configuration:**

```text
SonarQubePrepare → SonarQubeAnalyze → SonarQubePublish
```

### Q4. How would you onboard Sonatype Lifecycle?

**Spoken answer:** “I would register the application in the appropriate Sonatype Lifecycle organization and use a governed policy configuration. The pipeline should upload application dependency data at a meaningful stage and fail on policy-defined violations. I would confirm the application ID, credentials, stage and policy evaluation actually match the intended project.”

**Why/how:** Sonatype Lifecycle is the organization-wide SCA tool; application identity and evaluation stage determine correct results.

**Minimal command / configuration:**

```text
Sonatype Lifecycle policy evaluation → nonzero failure on blocking violations
```

### Q5. What does Trivy scan in a Docker image?

**Spoken answer:** “I would scan the final FastAPI or Nginx runtime image for OS and supported language-package vulnerabilities. I would use a blocking exit code on the severities specified by policy. I would keep vulnerability database updates and ignore-rule approvals controlled.”

**Why/how:** Scanning a source directory is not equivalent to scanning the final deployed image.

**Minimal command / configuration:**

```text
trivy image --scanners vuln --severity HIGH,CRITICAL --exit-code 1 <image>
```

## Batch 2 — Questions 6–10

### Q6. At what stage should security scans run?

**Spoken answer:** “I would perform source and dependency validation before image publishing, and scan the exact built image before it is pushed. For parallel test jobs, the publish job must explicitly depend on all required security gates. I would record source SHA and approved image digest.”

**Why/how:** CI stage order must have real dependencies; a visually earlier job isn't necessarily a gate.

**Minimal command / configuration:**

```text
publish: dependsOn: [UnitTests, SonarGate, SonatypePolicy, TrivyImage]
```

### Q7. How do you manage HIGH versus CRITICAL severity thresholds?

**Spoken answer:** “I would define policies with the application and security owners, considering fix availability, exploitability and business exposure. Critical blocking exceptions need documented risk acceptance, expiration and compensation. I would keep thresholds consistent across shared templates.”

**Why/how:** Severity alone is not the full risk decision; do not silently downgrade scanner exits.

**Minimal command / configuration:**

```text
trivy image --severity HIGH,CRITICAL --exit-code 1 <image>
```

### Q8. How can a centralized security workflow be enforced?

**Spoken answer:** “I would use Azure DevOps centrally governed templates and protect the service connections and environments with Required template checks. I would also require GitHub status checks and code-owner review for pipeline edits. Most importantly, only the approved workflow should have ACR publishing authority.”

**Why/how:** A template referenced voluntarily is not enforcement; identity access is a separate boundary.

**Minimal command / configuration:**

```text
extends: {template: templates/container-ci.yml@platform}
```

### Q9. What is secret scanning and how should it block PRs?

**Spoken answer:** “I would inspect source code and repository history for credentials and tokens using approved scanners, then surface findings during PR validation. Exposed credentials require revocation, not merely deletion from Git. I would protect scanner configuration from arbitrary changes.”

**Why/how:** Git history, old artifacts and cloned repositories can retain removed secrets.

**Minimal command / configuration:**

```text
gitleaks detect --source . --redact
```

### Q10. How do you manage secrets in Azure DevOps?

**Spoken answer:** “I would use protected variable groups, Azure Key Vault integrations or approved secret stores and scope access to authorized pipelines. I would avoid storing credentials in YAML, Docker ARG or logs, preferring WIF for Azure authorization. Rotation and auditing remain essential.”

**Why/how:** WIF avoids long-lived cloud credentials; service connection authorization must be scoped.

**Minimal command / configuration:**

```text
Azure DevOps → Library variable groups / Key Vault / WIF
```

## Batch 3 — Questions 11–15

### Q11. How does Workload Identity Federation improve CI security?

**Spoken answer:** “I would use OIDC-backed federation so Azure DevOps obtains short-lived Azure access tokens instead of retaining client secrets. I would restrict the Entra federated credential to the approved service connection and assign least-privilege RBAC. I would protect the pipeline and connection from unauthorized users.”

**Why/how:** OIDC issuer, audience and subject must match; federation isn't authorization without RBAC.

**Minimal command / configuration:**

```text
AzureCLI@2 azureSubscription: sc-azure-dev-wif
```

### Q12. How would you secure Terraform plans?

**Spoken answer:** “I would run fmt, init, validate and plan with locked provider versions and isolated state. I would review plans for destructive actions and check required IaC policies before any apply. Plan files should be protected artifacts because they may contain sensitive values.”

**Why/how:** Terraform plan and state are security-sensitive, even if human output redacts some values.

**Minimal command / configuration:**

```text
terraform fmt -check && terraform validate && terraform plan -out=tfplan
```

### Q13. How do you detect IaC misconfigurations?

**Spoken answer:** “I would scan Terraform code for risks such as public unrestricted endpoints, overly broad permissions and missing encryption controls. I would treat IaC scanning as an independent gate and review results with platform engineers. Approved exceptions should be traceable.”

**Why/how:** IaC scanners complement, not replace, Terraform plan review or actual Azure policies.

**Minimal command / configuration:**

```text
trivy config ./terraform
```

### Q14. How do you test a pipeline's security gates?

**Spoken answer:** “I would deliberately introduce a controlled known failure in a nonproduction test repository and verify the gate blocks publishing. I would then remove or rename the security job and check whether independent required-template and ACR permission controls still prevent bypass. I would retain run evidence.”

**Why/how:** A green pipeline alone does not demonstrate enforcement against intentional bypass.

**Minimal command / configuration:**

```text
Negative test: scanner fails → publishing denied
```

### Q15. How do you secure container base images?

**Spoken answer:** “I would use approved minimal images with pinned release digests and controlled patch cadence. I would scan the final image, keep software inventories and rebuild applications when upstream base vulnerabilities are fixed. I would never assume an immutable digest remains safe forever.”

**Why/how:** Provenance and image digest aid inventory; they do not guarantee absence of vulnerabilities.

**Minimal command / configuration:**

```text
docker buildx imagetools inspect <approved-image>
```

## Batch 4 — Questions 16–20

### Q16. How do you handle false positives in scanning?

**Spoken answer:** “I would validate the finding against the package and code path, document evidence, and request a risk-owned exception if warranted. Suppressions should be narrowly scoped and time-bound. I would never globally disable security gates as a quick workaround.”

**Why/how:** Exception management needs approver, reason, expiry and affected artifact.

**Minimal command / configuration:**

```text
Exception record: CVE, component, scope, approver, expiry
```

### Q17. What is an SBOM and why preserve it?

**Spoken answer:** “I would generate an SBOM describing image and application components and associate it with the immutable release digest. This improves vulnerability impact analysis when a new advisory appears. I would protect SBOM provenance and avoid treating it as a complete security scan.”

**Why/how:** Inventory alone does not prove an artifact is secure or trustworthy.

**Minimal command / configuration:**

```text
syft <image> -o spdx-json > sbom.spdx.json
```

### Q18. How do you respond to an exposed build credential?

**Spoken answer:** “I would stop affected jobs, revoke or rotate the exposed token at its issuer and preserve the incident evidence. I would identify all runs, caches and artifacts that could have received it. Then I would rebuild from a clean context and add prevention checks.”

**Why/how:** Masking logs or deleting a Dockerfile line doesn't invalidate a credential.

**Minimal command / configuration:**

```text
Revoke → inspect scope → clean build → prevent recurrence
```

### Q19. How can image signing strengthen supply chains?

**Spoken answer:** “I would sign the registry SHA256 digest with an approved signing key or trusted workload identity. CD should validate signer and provenance claims before promotion. I would still run vulnerability scans and enforce separate deployment authorization.”

**Why/how:** A signature authenticates who signed the digest, not that the contents are vulnerability-free.

**Minimal command / configuration:**

```text
cosign verify --key <trusted-public-key> <image>@sha256:<digest>
```

### Q20. How do you manage security evidence between CI and CD?

**Spoken answer:** “I would retain test results, Sonatype policy decisions, Trivy findings, source SHA and image digest with an approved pipeline run ID. CD must retrieve release evidence from the authorized run rather than an arbitrary filename. I would protect artifact read and overwrite permissions.”

**Why/how:** Evidence must be bound to exactly the image and build identity being deployed.

**Minimal command / configuration:**

```text
release.json: {commit, runId, digest, securityStatus}
```

## Batch 5 — Questions 21–25

### Q21. What are Kubernetes Pod Security Standards?

**Spoken answer:** “I would enforce an appropriate Pod Security Standard, preferably Restricted for compatible application workloads, and validate it against Helm templates. For ReleaseGuard I would ensure non-root execution, no privilege escalation and capabilities dropped. Exceptions should be scoped to system components with justified requirements.”

**Why/how:** Pod Security Admission modes include enforce, audit and warn; check namespace implications.

**Minimal command / configuration:**

```text
kubectl label ns <namespace> pod-security.kubernetes.io/enforce=restricted
```

### Q22. How do you restrict Linux capabilities?

**Spoken answer:** “I would drop all container capabilities and add only specific required capabilities. FastAPI on port 8000 should not need privileged execution. I would also use RuntimeDefault seccomp and non-root UID.”

**Why/how:** Capabilities and read-only filesystem protect different operating-system surfaces.

**Minimal command / configuration:**

```text
securityContext: {allowPrivilegeEscalation: false, capabilities: {drop: [ALL]}}
```

### Q23. What is the danger of Docker socket mounts?

**Spoken answer:** “A process with access to the host Docker socket can control the Docker daemon, potentially mount host files and launch privileged containers. I would prohibit it in untrusted build jobs and use isolated disposable builders. Shared runners should never hold Production deployment permissions.”

**Why/how:** Read-only socket bind does not make the Docker API read-only.

**Minimal command / configuration:**

```text
Avoid /var/run/docker.sock mounts in application CI
```

### Q24. How do you protect CI from untrusted pull requests?

**Spoken answer:** “I would run external PR code on isolated agents with no cloud publishing identity, read-only source access and minimum network privileges. I would defer Azure WIF-backed publishing to an authorized protected-branch workflow. I would never execute attacker-controlled Dockerfiles on privileged persistent runners.”

**Why/how:** Dockerfile RUN instructions are executable code; build-time isolation matters.

**Minimal command / configuration:**

```text
PR validation → disposable runner, no ACR push
```

### Q25. How do you prevent dependency confusion?

**Spoken answer:** “I would specify approved package sources and internal feed precedence, and authenticate securely for private dependencies. I would use lockfiles, package provenance and dependency policy scans. I would test whether an internal package name can be resolved from an untrusted public index.”

**Why/how:** Dependency source selection can be exploited even if version numbers appear legitimate.

**Minimal command / configuration:**

```text
pip config list; npm config get registry
```

## Batch 6 — Questions 26–30

### Q26. How do you mitigate typosquatting and malicious packages?

**Spoken answer:** “I would require reviews on new dependencies, lock versions and evaluate their origin and policy findings through Sonatype. I would keep automated changes subject to PR gating. Suspicious package updates should be quarantined before release.”

**Why/how:** A package can be malicious even without a known CVE.

**Minimal command / configuration:**

```text
Sonatype policy → investigate new package provenance
```

### Q27. How do you handle a vulnerable dependency with no patch?

**Spoken answer:** “I would assess whether the vulnerable function is reachable, its exposure and available compensating controls. I would prioritize a substitute dependency or temporary mitigation, with a time-bound approved exception. I would keep tracking new fixes and prevent silent permanent suppression.”

**Why/how:** Risk acceptance is a business/security decision, not a developer bypass.

**Minimal command / configuration:**

```text
Document: finding, impact, compensating control, expiry
```

### Q28. How can GitHub rulesets support DevSecOps governance?

**Spoken answer:** “I would require PR reviews, code-owner approvals and successful CI/security status checks on protected branches. I would protect workflow files and restrict bypass actors. This controls merges, but ACR identity restrictions remain necessary to control publishing.”

**Why/how:** Required checks only block merge; they do not stop every arbitrary registry credential.

**Minimal command / configuration:**

```text
Org repository ruleset + required CI checks
```

### Q29. How do you secure Azure DevOps service connections?

**Spoken answer:** “I would authorize only required pipelines, restrict who can modify service connections and apply checks such as approved templates where supported. In Azure, the backing identity would have the narrowest necessary ACR or AKS rights. I would periodically inspect role assignments and pipeline usage.”

**Why/how:** Setting 'grant access to all pipelines' undermines workflow-specific protection.

**Minimal command / configuration:**

```text
ADO project settings → Service connections → Security
```

### Q30. How do you verify that Sonatype scanning is active?

**Spoken answer:** “I would confirm the application is registered, the integration has valid access and a pipeline run uploads/evaluates the expected dependencies. I would inspect actual policy evaluation and ensure a deliberate failing policy prevents image publication. I would not infer an active gate from the tool's presence in an organization.”

**Why/how:** Licensing, permissions and successful evaluation are separate checks.

**Minimal command / configuration:**

```text
Check Sonatype Lifecycle application report and pipeline exit status
```

## Batch 7 — Questions 31–35

### Q31. How do you distinguish code-coverage from security controls?

**Spoken answer:** “I would enforce agreed unit-test coverage and SonarQube new-code standards for quality while keeping SAST and SCA policy outcomes independent. Coverage percentage alone does not demonstrate security. I would ensure each required check has a clear pass/fail owner.”

**Why/how:** Coverage metrics, quality gates and vulnerability policy results are distinct.

**Minimal command / configuration:**

```text
Quality Gate + Sonatype policy + Trivy exit-code
```

### Q32. How do you prioritize vulnerability remediation across services?

**Spoken answer:** “I would rank findings by exploitability, business criticality, exposure, available fix and the affected production artifact. I would create accountable remediation work with deadlines, rather than just sending a scanner report. Critical exposure may warrant immediate containment and release block.”

**Why/how:** CVE severity is important but not the only prioritization signal.

**Minimal command / configuration:**

```text
Risk queue: critical exposed > reachable > fix available
```

### Q33. How do you handle security scans on feature branches?

**Spoken answer:** “I would run lightweight mandatory PR checks and full release security validation on trusted merge/publish workflows. I would avoid granting untrusted branches Azure publish permissions. I would make required final checks always report so branch protection doesn't hang on skipped jobs.”

**Why/how:** Path filters can leave required checks Pending; enforce always-present gates.

**Minimal command / configuration:**

```text
PR → checks; protected main → approved publish
```

### Q34. What is a secure exception-handling workflow?

**Spoken answer:** “I would require an identified risk owner, documented rationale, scoped artifact or component, compensating controls and an expiry. I would make exception decisions visible to CI/CD without allowing application teams to suppress findings on their own. I would review expiration before future releases.”

**Why/how:** Exceptions are evidence of acceptance, not technical remediation.

**Minimal command / configuration:**

```text
Exception: policy ID, artifact digest, owner, expires
```

### Q35. How do you audit security bypass attempts?

**Spoken answer:** “I would inspect GitHub ruleset/audit events, Azure DevOps pipeline edits, service connection access and ACR publishing identities. I would correlate the source commit and deployed image digest to identify unauthorized releases. I would close the route used for bypass before resuming promotion.”

**Why/how:** Investigation must identify how an artifact reached registry, not just who edited YAML.

**Minimal command / configuration:**

```text
Correlation: commit → CI run → ACR digest → Helm release
```

## Batch 8 — Questions 36–40

### Q36. How would you isolate security-scanning credentials?

**Spoken answer:** “I would scope SonarQube and Sonatype tokens to the approved organization/project and use protected secret storage. Untrusted PR jobs should receive only what is necessary for read-only validation, not production publishing rights. I would rotate potentially leaked tokens and minimize log exposure.”

**Why/how:** Least privilege also applies to scanner API tokens.

**Minimal command / configuration:**

```text
Protected variable group; no echo of tokens
```

### Q37. How do you integrate checks into a standardized container template?

**Spoken answer:** “I would create a versioned extends template defining all mandatory tests and scanners, publish preapproved outputs and restrict user customization to safe parameters. I would attach a Required template check to protected publishing resources. I would test attempts to remove or reorder scanner dependencies.”

**Why/how:** A scanner step without a blocking exit or needs dependency is not a gate.

**Minimal command / configuration:**

```text
extends: {template: templates/secure-container-ci.yml@platform}
```

### Q38. How would you verify image compliance at AKS admission?

**Spoken answer:** “I would evaluate admission policy that validates approved registries, non-root security context and trusted image signatures when the organization supports that integration. I would test its enforcement in Dev and account for system namespaces. Admission checks supplement the secured CI pipeline.”

**Why/how:** Don't claim Kubernetes checks signatures natively without an installed verifier/policy controller.

**Minimal command / configuration:**

```text
Admission condition: trusted registry + approved signature/digest
```

### Q39. How do you design DevSecOps metrics without confusing reporting with gates?

**Spoken answer:** “I would track the proportion of releases passing required checks, outstanding blocked vulnerabilities, exception age and unauthorized publish attempts using CI and security evidence. I would focus on remediation outcomes, not reward teams for hiding scan results. Security reports must never substitute for enforced decisions.”

**Why/how:** Compliance should measure verified enforcement and remediation.

**Minimal command / configuration:**

```text
Release audit: required gates passed for digest
```

### Q40. Design a secure ReleaseGuard DevSecOps pipeline end to end.

**Spoken answer:** “I would require protected GitHub PRs with tests and quality checks, run SonarQube and Sonatype, build minimal runtime images and block image publishing on Trivy violations. Approved Azure DevOps WIF identity would push to ACR and record the SHA256 digest, while Terraform-managed Azure resources and Helm would deploy the same digest to AKS. I would restrict production approvals, secrets and bypass actors at independent boundaries.”

**Why/how:** This is a target flow; don't present unimplemented enterprise controls as delivered.

**Minimal command / configuration:**

```text
GitHub PR → SAST/SCA → build → Trivy → ACR digest → authorized Helm
```

## Part B — 15 scenario-based mock interview questions and model answers

> **Mock scoring:** Technical accuracy /4, practical implementation /3, clarity and Lead reasoning /3; 10 points each, 150 total. **Not attempted**: no scores are assigned before answers are evaluated.

### M1. A developer removes Sonatype from YAML but image still publishes

**Interviewer scenario:** Team edits local YAML to skip its vulnerability-policy step, then pushes via WIF.

**Improved spoken answer:** “I would enforce a centralized extends template with Required template checks on the protected service connection and restrict which pipelines can use it. I would also make Sonatype an explicit blocking prerequisite to image publication, inspect the WIF identity and test a deliberate bypass.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M2. SonarQube analysis passes but Quality Gate is red

**Interviewer scenario:** Pipeline treats scanner exit status as acceptance despite server-side gate failure.

**Improved spoken answer:** “I would distinguish analysis completion from Quality Gate result, require the publish or wait step to finish evaluation and block CI when Quality Gate fails. I would verify the branch/project key and policy used for the result.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M3. Sonatype reports policy violations but CD continues

**Interviewer scenario:** Scanner uploads findings but is configured to warn only.

**Improved spoken answer:** “I would configure the appropriate Nexus IQ evaluation stage and failure threshold, ensure the job exits nonzero and make publish depend on this job. I would negative-test with a known blocking component before approving release.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M4. Trivy finds CRITICAL CVE after image built

**Interviewer scenario:** Security incident before ACR push.

**Improved spoken answer:** “I would block publishing via Trivy exit 1, investigate affected package and its actual exploitability, patch or replace dependencies and rescan the exact image. Any exception would require risk-owner approval and expiry.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M5. Credentials printed in an Azure DevOps log

**Interviewer scenario:** A publishing job accidentally echoes an ACR credential.

**Improved spoken answer:** “I would stop affected runs, revoke the credential and inspect logs, caches and artifacts for exposure. I would adopt WIF and protected secrets, then validate a clean build without debug tracing.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M6. A pull request contains malicious Dockerfile RUN

**Interviewer scenario:** Untrusted author changes the image build to contact external endpoints.

**Improved spoken answer:** “I would isolate PR builds on disposable unprivileged agents without cloud authorization and restrict outbound access where feasible. I would require reviewed merge checks and allow ACR publishing only from approved WIF-authenticated jobs.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M7. Shared scanner token leaked from self-hosted runner

**Interviewer scenario:** Two application teams share one persistent scanner identity.

**Improved spoken answer:** “I would quarantine the runner and revoke the token, enumerate affected pipelines and replace it with least-privilege tokens. I would isolate untrusted builds and move sensitive jobs to approved disposable runners.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M8. ACR image has valid signature but high-risk vulnerability

**Interviewer scenario:** Signer is trusted, but Trivy fails.

**Improved spoken answer:** “I would reject promotion because signature authenticity does not imply vulnerability safety. I would require both trusted signer/provenance and the current blocking scan policy tied to the specific digest.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M9. New advisory affects twenty running images

**Interviewer scenario:** SBOM inventory reveals a vulnerable upstream component.

**Improved spoken answer:** “I would map affected image digests and services, prioritize exposed workloads and rebuild from patched dependencies. I would rescan and promote approved replacements while preserving evidence.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M10. Application team requests permanent waiver for CVE

**Interviewer scenario:** No patch exists for an affected dependency.

**Improved spoken answer:** “I would evaluate exploitability and compensating controls and route temporary acceptance to the designated risk owner. I would enforce a scope and expiration and prioritize a dependency replacement or patch.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M11. Pipeline reports SAST findings in wrong project

**Interviewer scenario:** SonarQube project key points to another application.

**Improved spoken answer:** “I would verify project key, branch, token permissions and scan context before trusting the gate. I would rerun the correct analysis and stop publishing while incorrect evidence is unresolved.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M12. Build scans a tag but pushes a different digest

**Interviewer scenario:** A tag is overwritten between scan and publication.

**Improved spoken answer:** “I would bind scan and release evidence to the exact image manifest digest, prevent mutable-tag overwrite and ensure CD consumes only the approved digest. I would restrict ACR publishing to approved workflow identities.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M13. Scanner integration fails open during an outage

**Interviewer scenario:** Sonatype API is unavailable but CI marks it passed.

**Improved spoken answer:** “I would treat a mandatory security gate unavailable result as failure, not implicit approval. I would use a controlled emergency release exception only through authorized risk acceptance and retain evidence.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M14. Developer changes scan severity from CRITICAL to nothing

**Interviewer scenario:** Pipeline file is editable by application writers.

**Improved spoken answer:** “I would protect workflow files via CODEOWNERS, use centrally versioned security templates and require template checks on ACR publishing access. I would verify changes are auditable and unauthorized workflows cannot use the publishing identity.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

### M15. Design DevSecOps governance for fifty teams

**Interviewer scenario:** Management wants security centrally enforced without blocking innovation.

**Improved spoken answer:** “I would provide secure templates, mandatory CI gates, protected GitHub source, least-privilege Azure identities and evidence tied to immutable image digests. I would keep exceptions accountable and test the entire delivery chain for bypasses.”

**Verification checklist:** Name the root cause; identify the real enforcing control, job dependency and authorization; include rollback or remediation if relevant.

## Part C — Quick-reference snippets

### Trivy fail-on-policy command

```bash
trivy image --scanners vuln --severity HIGH,CRITICAL --exit-code 1 \
  acrdevsecopsdevci.azurecr.io/releaseguard-backend:<tag>
```

### Terraform verification

```bash
terraform fmt -check
terraform init -input=false
terraform validate
terraform plan -input=false -out=tfplan
trivy config ./terraform
```

### Azure DevOps WIF publishing job skeleton

```yaml
- task: AzureCLI@2
  inputs:
    azureSubscription: sc-azure-dev-wif
    scriptType: bash
    scriptLocation: inlineScript
    inlineScript: |
      set -euo pipefail
      # Mandatory independent tests/SonarQube/Sonatype/Trivy must
      # already have passed and be verified as dependencies.
      az acr login --name acrdevsecopsdevci
```

### Container least privilege

```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 10001
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
  capabilities:
    drop: [ALL]
  seccompProfile:
    type: RuntimeDefault
```

### Required release evidence

```text
Source SHA + authorized CI run + SonarQube Quality Gate + Sonatype policy
+ Trivy scan result + ACR repository@sha256 digest + approval + deploy record
```

**Critical nuance:** For separate Azure DevOps jobs hosted on different Microsoft-hosted agents, images do not automatically transfer between agents. Plan explicitly where image scanning and pushing happen, and bind both to the exact artifact. A required template check is tied to the protected Azure DevOps resource; it does not magically secure all credentials. Confirm Sonatype tool version/CLI integration before inserting vendor-specific tasks.

## Part D — Official references

- [SonarQube Azure DevOps integration](https://docs.sonarsource.com/sonarqube-server/devops-platform-integration/azure-devops-integration/)
- [Sonatype Lifecycle](https://help.sonatype.com/en/sonatype-lifecycle.html)
- [Trivy container image scanning](https://trivy.dev/latest/docs/target/container_image/)
- [Azure DevOps approvals and checks](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/approvals)
- [Azure DevOps template extends](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/templates)
- [GitHub branch rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets)

**Interview discipline:** Use “I have implemented” only for verified hands-on experiences, otherwise “I would implement”. After a guide PR merges, synchronize local `main`: `git switch main && git pull --ff-only origin main && git status && git log -1 --oneline`.
