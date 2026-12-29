# Priority 4 — DevSecOps & Security Scanning Interview Revision Guide

> **Cornell quick-revision format:** The **Cue** column is the interview question. **Notes** contain only two short bullets: the answer and one supporting fact or command. Review the cues without looking at the notes, then summarize each group aloud.
> **Experience boundary:** ReleaseGuard currently uses GitHub, Azure DevOps WIF, Terraform, ACR and Dev AKS for FastAPI, Vite/Nginx and PostgreSQL. Production and advanced enterprise controls are proposed unless verified. **Do not claim unimplemented work.**
> **Scope:** Interview prep only; no Monitoring / Observability / SRE. Existing mock grades are retained when recorded in question headings; unattempted mocks are not graded.

**Original guide context:** Scope: No monitoring, observability or SRE topics. Values such as severity thresholds and chart paths are examples, not organizational policy facts.

## Cornell cue-and-notes pages

### Cornell page 1 — Batch 1 — Questions 1–5

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q1.** What is DevSecOps and how do you implement shift-left security? | • **Answer:** I would integrate security controls throughout the development lifecycle rather than make them a final release activity.<br>• **Fact:** Shift-left identifies defects earlier; shift-right controls such as admission complement it, but cannot replace it. |
| **Q2.** SAST versus SCA versus image scanning? | • **Answer:** I use SonarQube for code quality and supported SAST analysis, Sonatype Lifecycle for third-party dependency SCA and Trivy for container image vulnerabilities.<br>• **Fact:** SAST finds code patterns, SCA tracks component risks and image scanning examines OS/application packages. |
| **Q3.** How do you implement SonarQube Quality Gates? | • **Answer:** I would configure a SonarQube project, scan the correct branch or pull request and set a Quality Gate based on agreed new-code standards.<br>• **Fact:** The scanner finishing successfully does not mean the server-side Quality Gate passed. |
| **Q4.** How would you onboard Sonatype Lifecycle? | • **Answer:** I would register the application in the appropriate Sonatype Lifecycle organization and use a governed policy configuration.<br>• **Fact:** Sonatype Lifecycle is the organization-wide SCA tool; application identity and evaluation stage determine correct results. |
| **Q5.** What does Trivy scan in a Docker image? | • **Answer:** I would scan the final FastAPI or Nginx runtime image for OS and supported language-package vulnerabilities.<br>• **Fact:** Scanning a source directory is not equivalent to scanning the final deployed image. |

**Cornell summary:** I would integrate security controls throughout the development lifecycle rather than make them a final release activity.

### Cornell page 2 — Batch 2 — Questions 6–10

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q6.** At what stage should security scans run? | • **Answer:** I would perform source and dependency validation before image publishing, and scan the exact built image before it is pushed.<br>• **Fact:** CI stage order must have real dependencies; a visually earlier job isn't necessarily a gate. |
| **Q7.** How do you manage HIGH versus CRITICAL severity thresholds? | • **Answer:** I would define policies with the application and security owners, considering fix availability, exploitability and business exposure.<br>• **Fact:** Severity alone is not the full risk decision; do not silently downgrade scanner exits. |
| **Q8.** How can a centralized security workflow be enforced? | • **Answer:** I would use Azure DevOps centrally governed templates and protect the service connections and environments with Required template checks.<br>• **Fact:** A template referenced voluntarily is not enforcement; identity access is a separate boundary. |
| **Q9.** What is secret scanning and how should it block PRs? | • **Answer:** I would inspect source code and repository history for credentials and tokens using approved scanners, then surface findings during PR validation.<br>• **Fact:** Git history, old artifacts and cloned repositories can retain removed secrets. |
| **Q10.** How do you manage secrets in Azure DevOps? | • **Answer:** I would use protected variable groups, Azure Key Vault integrations or approved secret stores and scope access to authorized pipelines.<br>• **Fact:** WIF avoids long-lived cloud credentials; service connection authorization must be scoped. |

**Cornell summary:** I would perform source and dependency validation before image publishing, and scan the exact built image before it is pushed.

### Cornell page 3 — Batch 3 — Questions 11–15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q11.** How does Workload Identity Federation improve CI security? | • **Answer:** I would use OIDC-backed federation so Azure DevOps obtains short-lived Azure access tokens instead of retaining client secrets.<br>• **Fact:** OIDC issuer, audience and subject must match; federation isn't authorization without RBAC. |
| **Q12.** How would you secure Terraform plans? | • **Answer:** I would run fmt, init, validate and plan with locked provider versions and isolated state. I would review plans for destructive actions and check required IaC policies before any apply.<br>• **Fact:** Terraform plan and state are security-sensitive, even if human output redacts some values. |
| **Q13.** How do you detect IaC misconfigurations? | • **Answer:** I would scan Terraform code for risks such as public unrestricted endpoints, overly broad permissions and missing encryption controls.<br>• **Fact:** IaC scanners complement, not replace, Terraform plan review or actual Azure policies. |
| **Q14.** How do you test a pipeline's security gates? | • **Answer:** I would deliberately introduce a controlled known failure in a nonproduction test repository and verify the gate blocks publishing.<br>• **Fact:** A green pipeline alone does not demonstrate enforcement against intentional bypass. |
| **Q15.** How do you secure container base images? | • **Answer:** I would use approved minimal images with pinned release digests and controlled patch cadence.<br>• **Fact:** Provenance and image digest aid inventory; they do not guarantee absence of vulnerabilities. |

**Cornell summary:** I would use OIDC-backed federation so Azure DevOps obtains short-lived Azure access tokens instead of retaining client secrets.

### Cornell page 4 — Batch 4 — Questions 16–20

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q16.** How do you handle false positives in scanning? | • **Answer:** I would validate the finding against the package and code path, document evidence, and request a risk-owned exception if warranted.<br>• **Fact:** Exception management needs approver, reason, expiry and affected artifact. |
| **Q17.** What is an SBOM and why preserve it? | • **Answer:** I would generate an SBOM describing image and application components and associate it with the immutable release digest.<br>• **Fact:** Inventory alone does not prove an artifact is secure or trustworthy. |
| **Q18.** How do you respond to an exposed build credential? | • **Answer:** I would stop affected jobs, revoke or rotate the exposed token at its issuer and preserve the incident evidence.<br>• **Fact:** Masking logs or deleting a Dockerfile line doesn't invalidate a credential. |
| **Q19.** How can image signing strengthen supply chains? | • **Answer:** I would sign the registry SHA256 digest with an approved signing key or trusted workload identity. CD should validate signer and provenance claims before promotion.<br>• **Fact:** A signature authenticates who signed the digest, not that the contents are vulnerability-free. |
| **Q20.** How do you manage security evidence between CI and CD? | • **Answer:** I would retain test results, Sonatype policy decisions, Trivy findings, source SHA and image digest with an approved pipeline run ID.<br>• **Fact:** Evidence must be bound to exactly the image and build identity being deployed. |

**Cornell summary:** I would validate the finding against the package and code path, document evidence, and request a risk-owned exception if warranted.

### Cornell page 5 — Batch 5 — Questions 21–25

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q21.** What are Kubernetes Pod Security Standards? | • **Answer:** I would enforce an appropriate Pod Security Standard, preferably Restricted for compatible application workloads, and validate it against Helm templates.<br>• **Fact:** Pod Security Admission modes include enforce, audit and warn; check namespace implications. |
| **Q22.** How do you restrict Linux capabilities? | • **Answer:** I would drop all container capabilities and add only specific required capabilities. FastAPI on port 8000 should not need privileged execution.<br>• **Fact:** Capabilities and read-only filesystem protect different operating-system surfaces. |
| **Q23.** What is the danger of Docker socket mounts? | • **Answer:** A process with access to the host Docker socket can control the Docker daemon, potentially mount host files and launch privileged containers.<br>• **Fact:** Read-only socket bind does not make the Docker API read-only. |
| **Q24.** How do you protect CI from untrusted pull requests? | • **Answer:** I would run external PR code on isolated agents with no cloud publishing identity, read-only source access and minimum network privileges.<br>• **Fact:** Dockerfile RUN instructions are executable code; build-time isolation matters. |
| **Q25.** How do you prevent dependency confusion? | • **Answer:** I would specify approved package sources and internal feed precedence, and authenticate securely for private dependencies.<br>• **Fact:** Dependency source selection can be exploited even if version numbers appear legitimate. |

**Cornell summary:** I would enforce an appropriate Pod Security Standard, preferably Restricted for compatible application workloads, and validate it against Helm templates.

### Cornell page 6 — Batch 6 — Questions 26–30

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q26.** How do you mitigate typosquatting and malicious packages? | • **Answer:** I would require reviews on new dependencies, lock versions and evaluate their origin and policy findings through Sonatype.<br>• **Fact:** A package can be malicious even without a known CVE. |
| **Q27.** How do you handle a vulnerable dependency with no patch? | • **Answer:** I would assess whether the vulnerable function is reachable, its exposure and available compensating controls.<br>• **Fact:** Risk acceptance is a business/security decision, not a developer bypass. |
| **Q28.** How can GitHub rulesets support DevSecOps governance? | • **Answer:** I would require PR reviews, code-owner approvals and successful CI/security status checks on protected branches.<br>• **Fact:** Required checks only block merge; they do not stop every arbitrary registry credential. |
| **Q29.** How do you secure Azure DevOps service connections? | • **Answer:** I would authorize only required pipelines, restrict who can modify service connections and apply checks such as approved templates where supported.<br>• **Fact:** Setting 'grant access to all pipelines' undermines workflow-specific protection. |
| **Q30.** How do you verify that Sonatype scanning is active? | • **Answer:** I would confirm the application is registered, the integration has valid access and a pipeline run uploads/evaluates the expected dependencies.<br>• **Fact:** Licensing, permissions and successful evaluation are separate checks. |

**Cornell summary:** I would require reviews on new dependencies, lock versions and evaluate their origin and policy findings through Sonatype.

### Cornell page 7 — Batch 7 — Questions 31–35

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q31.** How do you distinguish code-coverage from security controls? | • **Answer:** I would enforce agreed unit-test coverage and SonarQube new-code standards for quality while keeping SAST and SCA policy outcomes independent.<br>• **Fact:** Coverage metrics, quality gates and vulnerability policy results are distinct. |
| **Q32.** How do you prioritize vulnerability remediation across services? | • **Answer:** I would rank findings by exploitability, business criticality, exposure, available fix and the affected production artifact.<br>• **Fact:** CVE severity is important but not the only prioritization signal. |
| **Q33.** How do you handle security scans on feature branches? | • **Answer:** I would run lightweight mandatory PR checks and full release security validation on trusted merge/publish workflows.<br>• **Fact:** Path filters can leave required checks Pending; enforce always-present gates. |
| **Q34.** What is a secure exception-handling workflow? | • **Answer:** I would require an identified risk owner, documented rationale, scoped artifact or component, compensating controls and an expiry.<br>• **Fact:** Exceptions are evidence of acceptance, not technical remediation. |
| **Q35.** How do you audit security bypass attempts? | • **Answer:** I would inspect GitHub ruleset/audit events, Azure DevOps pipeline edits, service connection access and ACR publishing identities.<br>• **Fact:** Investigation must identify how an artifact reached registry, not just who edited YAML. |

**Cornell summary:** I would enforce agreed unit-test coverage and SonarQube new-code standards for quality while keeping SAST and SCA policy outcomes independent.

### Cornell page 8 — Batch 8 — Questions 36–40

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q36.** How would you isolate security-scanning credentials? | • **Answer:** I would scope SonarQube and Sonatype tokens to the approved organization/project and use protected secret storage.<br>• **Fact:** Least privilege also applies to scanner API tokens. |
| **Q37.** How do you integrate checks into a standardized container template? | • **Answer:** I would create a versioned extends template defining all mandatory tests and scanners, publish preapproved outputs and restrict user customization to safe parameters.<br>• **Fact:** A scanner step without a blocking exit or needs dependency is not a gate. |
| **Q38.** How would you verify image compliance at AKS admission? | • **Answer:** I would evaluate admission policy that validates approved registries, non-root security context and trusted image signatures when the organization supports that integration.<br>• **Fact:** Don't claim Kubernetes checks signatures natively without an installed verifier/policy controller. |
| **Q39.** How do you design DevSecOps metrics without confusing reporting with gates? | • **Answer:** I would track the proportion of releases passing required checks, outstanding blocked vulnerabilities, exception age and unauthorized publish attempts using CI and security evidence.<br>• **Fact:** Compliance should measure verified enforcement and remediation. |
| **Q40.** Design a secure ReleaseGuard DevSecOps pipeline end to end. | • **Answer:** I would require protected GitHub PRs with tests and quality checks, run SonarQube and Sonatype, build minimal runtime images and block image publishing on Trivy violations.<br>• **Fact:** This is a target flow; don't present unimplemented enterprise controls as delivered. |

**Cornell summary:** I would scope SonarQube and Sonatype tokens to the approved organization/project and use protected secret storage.

### Cornell page 9 — Part B — 15 scenario-based mock interview questions and model answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M1.** A developer removes Sonatype from YAML but image still publishes | • **Answer:** I would enforce a centralized extends template with Required template checks on the protected service connection and restrict which pipelines can use it.<br>• **Fact:** State the enforcing control and verify the result. |
| **M2.** SonarQube analysis passes but Quality Gate is red | • **Answer:** I would distinguish analysis completion from Quality Gate result, require the publish or wait step to finish evaluation and block CI when Quality Gate fails.<br>• **Fact:** State the enforcing control and verify the result. |
| **M3.** Sonatype reports policy violations but CD continues | • **Answer:** I would configure the appropriate Nexus IQ evaluation stage and failure threshold, ensure the job exits nonzero and make publish depend on this job.<br>• **Fact:** State the enforcing control and verify the result. |
| **M4.** Trivy finds CRITICAL CVE after image built | • **Answer:** I would block publishing via Trivy exit 1, investigate affected package and its actual exploitability, patch or replace dependencies and rescan the exact image.<br>• **Fact:** State the enforcing control and verify the result. |
| **M5.** Credentials printed in an Azure DevOps log | • **Answer:** I would stop affected runs, revoke the credential and inspect logs, caches and artifacts for exposure. I would adopt WIF and protected secrets, then validate a clean build without debug tracing.<br>• **Fact:** State the enforcing control and verify the result. |

**Cornell summary:** I would enforce a centralized extends template with Required template checks on the protected service connection and restrict which pipelines can use it.

### Cornell page 10 — Part B — 15 scenario-based mock interview questions and model answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M6.** A pull request contains malicious Dockerfile RUN | • **Answer:** I would isolate PR builds on disposable unprivileged agents without cloud authorization and restrict outbound access where feasible.<br>• **Fact:** State the enforcing control and verify the result. |
| **M7.** Shared scanner token leaked from self-hosted runner | • **Answer:** I would quarantine the runner and revoke the token, enumerate affected pipelines and replace it with least-privilege tokens.<br>• **Fact:** State the enforcing control and verify the result. |
| **M8.** ACR image has valid signature but high-risk vulnerability | • **Answer:** I would reject promotion because signature authenticity does not imply vulnerability safety. I would require both trusted signer/provenance and the current blocking scan policy tied to the specific digest.<br>• **Fact:** State the enforcing control and verify the result. |
| **M9.** New advisory affects twenty running images | • **Answer:** I would map affected image digests and services, prioritize exposed workloads and rebuild from patched dependencies.<br>• **Fact:** State the enforcing control and verify the result. |
| **M10.** Application team requests permanent waiver for CVE | • **Answer:** I would evaluate exploitability and compensating controls and route temporary acceptance to the designated risk owner.<br>• **Fact:** State the enforcing control and verify the result. |

**Cornell summary:** I would isolate PR builds on disposable unprivileged agents without cloud authorization and restrict outbound access where feasible.

### Cornell page 11 — Part B — 15 scenario-based mock interview questions and model answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M11.** Pipeline reports SAST findings in wrong project | • **Answer:** I would verify project key, branch, token permissions and scan context before trusting the gate. I would rerun the correct analysis and stop publishing while incorrect evidence is unresolved.<br>• **Fact:** State the enforcing control and verify the result. |
| **M12.** Build scans a tag but pushes a different digest | • **Answer:** I would bind scan and release evidence to the exact image manifest digest, prevent mutable-tag overwrite and ensure CD consumes only the approved digest.<br>• **Fact:** State the enforcing control and verify the result. |
| **M13.** Scanner integration fails open during an outage | • **Answer:** I would treat a mandatory security gate unavailable result as failure, not implicit approval.<br>• **Fact:** State the enforcing control and verify the result. |
| **M14.** Developer changes scan severity from CRITICAL to nothing | • **Answer:** I would protect workflow files via CODEOWNERS, use centrally versioned security templates and require template checks on ACR publishing access.<br>• **Fact:** State the enforcing control and verify the result. |
| **M15.** Design DevSecOps governance for fifty teams | • **Answer:** I would provide secure templates, mandatory CI gates, protected GitHub source, least-privilege Azure identities and evidence tied to immutable image digests.<br>• **Fact:** `trivy image --scanners vuln --severity HIGH,CRITICAL --exit-code 1 \` |

**Cornell summary:** I would verify project key, branch, token permissions and scan context before trusting the gate.

## Last-minute Cornell recall

- **Cause:** Name the failing layer, not only the symptom.
- **Control:** State the precise YAML, IAM, Terraform, Docker, Helm or Kubernetes mechanism that enforces the fix.
- **Proof:** Give one command or observable result that confirms success.
- **ReleaseGuard:** Distinguish current Dev implementation from proposed Production and platform governance.

**Coverage:** 55 original question/scenario cues retained (Q: 40, M: 15). The former long prose and large example blocks were deliberately replaced with concise Cornell notes. GitHub PR diff preserves the original for reference.
