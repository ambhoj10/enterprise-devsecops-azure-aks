# CI/CD Testing & Deployment Strategies — Lead DevOps Interview Revision Guide

> **Cornell quick-revision format:** The **Cue** column is the interview question. **Notes** contain only two short bullets: the answer and one supporting fact or command. Review the cues without looking at the notes, then summarize each group aloud.
> **Experience boundary:** ReleaseGuard currently uses GitHub, Azure DevOps WIF, Terraform, ACR and Dev AKS for FastAPI, Vite/Nginx and PostgreSQL. Production and advanced enterprise controls are proposed unless verified. **Do not claim unimplemented work.**
> **Scope:** Interview prep only; no Monitoring / Observability / SRE. Existing mock grades are retained when recorded in question headings; unattempted mocks are not graded.

**Original guide context:** Scope: ReleaseGuard / enterprise-devsecops-azure-aks · Azure DevOps YAML · GitHub · FastAPI · Vite · PostgreSQL · Docker · ACR · AKS · Helm · Gateway API. Experience boundary: This handbook documents interview-ready patterns. Do not claim the planned Production environment, advanced automated test suite, full security gating, or Canary/Blue-Green routing have already been implemented.

## Cornell cue-and-notes pages

### Cornell page 1 — Part A — The 40 topic questions (eight batches)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **1.** What tests belong in enterprise CI/CD? | • **Answer:** I would build a layered test strategy rather than relying on a single check. I would run fast unit tests first, then database integration and API contract tests, followed by image security validation.<br>• **Fact:** Test individual behavior, dependencies, interfaces, image safety, and the deployed system at different stages. |
| **2.** How do you automate unit tests in Azure DevOps? | • **Answer:** I would execute FastAPI pytest tests automatically for pull requests and changes to main. I would produce JUnit XML and publish it through Azure DevOps even when tests fail.<br>• **Fact:** Publishing results is diagnostic; the pytest exit status enforces the release gate. |
| **3.** Difference between unit and integration testing? | • **Answer:** I use unit tests to validate functions independently with controlled dependencies. I use integration tests to validate real interactions such as FastAPI talking to PostgreSQL.<br>• **Fact:** Unit tests are fast and isolated; integration tests exercise component boundaries. |
| **4.** What is smoke testing after AKS deployment? | • **Answer:** I use smoke tests to validate a few essential application functions from the deployed endpoint. For ReleaseGuard, I would exercise the API through the Istio Gateway after Helm completes.<br>• **Fact:** Helm readiness does not establish end-user functionality. |
| **5.** Compare Rolling, Blue-Green, and Canary. | • **Answer:** I would use RollingUpdate as the basic AKS deployment strategy for low-complexity changes. I would use Blue-Green when I need a controlled traffic switch between full versions.<br>• **Fact:** Rolling replaces Pods; Blue-Green switches destinations; Canary weights traffic. |

**Cornell summary:** I would build a layered test strategy rather than relying on a single check.

### Cornell page 2 — Part A — The 40 topic questions (eight batches)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **6.** How would you implement low-downtime rolling updates? | • **Answer:** I would maintain multiple replicas and set maxUnavailable to zero with a positive maxSurge.<br>• **Fact:** Pod Ready alone depends on a correctly implemented readiness probe; capacity and graceful termination remain necessary. |
| **7.** How would you implement Blue-Green on AKS? | • **Answer:** I would deploy stable Blue and candidate Green workloads behind distinct Kubernetes Services. I would validate Green before changing the /api HTTPRoute backend to Green.<br>• **Fact:** Switching HTTPRoute destinations changes routing without rebuilding the image. |
| **8.** How would you implement Canary with Istio Gateway? | • **Answer:** I would keep stable and candidate backend versions deployed simultaneously. I would configure an HTTPRoute to send 90 percent of traffic to stable and 10 percent to canary.<br>• **Fact:** The Gateway API weight is a relative request split, not an exact user count. |
| **9.** How do you verify a release before pipeline success? | • **Answer:** I would check the Helm status, Kubernetes rollout, and deployed image identity. I would then test the real application endpoint and critical frontend-to-backend functionality.<br>• **Fact:** Kubernetes rollout is infrastructure readiness; smoke tests exercise the application. |
| **10.** Automatic versus manual Helm rollback? | • **Answer:** I would use Helm 3 --atomic for failures within the upgrade operation. If Helm succeeds but a later smoke test fails, I would invoke a separate approved rollback to the last known healthy revision.<br>• **Fact:** --atomic does not cover an independent post-Helm test task. |

**Cornell summary:** I would maintain multiple replicas and set maxUnavailable to zero with a positive maxSurge. I would deploy stable Blue and candidate Green workloads behind distinct Kubernetes Services.

### Cornell page 3 — Part A — The 40 topic questions (eight batches)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **11.** How do you automate FastAPI/PostgreSQL integration tests? | • **Answer:** I would start a disposable PostgreSQL service container in a dedicated Azure DevOps test job. I would wait for database readiness, initialize synthetic data, and run pytest integration tests.<br>• **Fact:** Do not point CI integration tests at a shared Dev database. |
| **12.** How does FastAPI API contract testing work? | • **Answer:** I would treat the OpenAPI schema as an agreed interface between the Vite frontend and FastAPI backend. I would validate the schema and compare it against the approved baseline for breaking changes.<br>• **Fact:** OpenAPI linting alone does not detect breaking contract changes. |
| **13.** How would you automate browser E2E testing? | • **Answer:** I would run a small Playwright suite against an isolated ReleaseGuard deployment. It would open the Vite interface, exercise a critical workflow, and validate calls through the Gateway to FastAPI.<br>• **Fact:** E2E tests cover integrated user workflows, not just a healthy landing page. |
| **14.** How do you manage CI test data? | • **Answer:** I would provision temporary PostgreSQL instances or unique databases for each test job. I would seed predictable synthetic data and clean up resources after tests finish.<br>• **Fact:** Parallel execution is only reliable when tests cannot mutate each other's data. |
| **15.** How do you enforce quality gates? | • **Answer:** I would make required test and policy stages return a failing result on violations. I would configure image publishing and deployments to depend on all mandatory checks succeeding.<br>• **Fact:** A scanner report with continueOnError does not provide an effective gate. |

**Cornell summary:** I would start a disposable PostgreSQL service container in a dedicated Azure DevOps test job.

### Cornell page 4 — Part A — The 40 topic questions (eight batches)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **16.** How do you publish test results? | • **Answer:** I would generate JUnit XML from pytest and publish it using PublishTestResults@2. I would run publishing even after a failed test so developers receive meaningful diagnostics.<br>• **Fact:** Reporting a failure and enforcing a failure are different operations. |
| **17.** How would you enforce 80 percent code coverage? | • **Answer:** I would use pytest-cov to measure backend coverage and enforce the agreed minimum in the test command. I would configure --cov-fail-under=80 so insufficient coverage returns a nonzero exit code.<br>• **Fact:** PublishCodeCoverageResults@2 shows the report; it does not set an 80% threshold. |
| **18.** How would you parallelize independent tests? | • **Answer:** I would split backend unit tests, frontend validation, integration tests, and eligible security checks into independent Azure DevOps jobs.<br>• **Fact:** Parallel execution needs sufficient hosted agent concurrency and clear dependencies. |
| **19.** How would you handle flaky tests? | • **Answer:** I would not enable continueOnError for a mandatory test suite. I would investigate database readiness, timing, shared data, and test cleanup, then make the test deterministic.<br>• **Fact:** Retries are diagnostic; suppressing all integration failures is unsafe. |
| **20.** How would you reduce slow CI duration? | • **Answer:** I would find the actual critical path before changing pipeline behavior. I would cache Python and npm downloads, parallelize independent validations, and improve Docker layer reuse.<br>• **Fact:** Parallelization and caching accelerate unchanged work without eliminating evidence. |

**Cornell summary:** I would generate JUnit XML from pytest and publish it using PublishTestResults@2. I would run publishing even after a failed test so developers receive meaningful diagnostics.

### Cornell page 5 — Part A — The 40 topic questions (eight batches)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **21.** How do you design Production approvals? | • **Answer:** I would define an Azure DevOps Production environment and restrict who can approve changes. I would configure approvals and branch-control checks on protected resources, not just YAML.<br>• **Fact:** An approval on an environment only runs when a job uses that environment. |
| **22.** How do you promote the same image to Production? | • **Answer:** I would build and scan the image once and store the approved image digest in release metadata. I would deploy the exact repository@sha256 reference to Dev and validate it.<br>• **Fact:** A matching image tag or Git commit does not guarantee identical bytes after rebuilding. |
| **23.** How do you prove artifact integrity and traceability? | • **Answer:** I would record the commit SHA, Azure DevOps run, test results, security evaluations, and ACR digest for each release.<br>• **Fact:** Git SHA is source identity; container SHA256 digest is built artifact identity. |
| **24.** How do feature flags reduce deployment risk? | • **Answer:** I would ask the application team to gate risky functionality behind an approved feature flag. I would deploy the tested image with the feature disabled and enable it gradually after validation.<br>• **Fact:** Runtime flags need application support; Helm-only flags may require a rollout. |
| **25.** How can PostgreSQL schema changes stay backward-compatible? | • **Answer:** I would use Expand-and-Contract for changes shared by old and new FastAPI Pods.<br>• **Fact:** Schema compatibility is essential during rolling and Blue-Green cutovers. |

**Cornell summary:** I would define an Azure DevOps Production environment and restrict who can approve changes. I would configure approvals and branch-control checks on protected resources, not just YAML.

### Cornell page 6 — Part A — The 40 topic questions (eight batches)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **26.** A Helm upgrade times out: how do you recover? | • **Answer:** I would inspect Pods, events, startup logs, and Helm history to identify whether readiness, image pulling, scheduling or storage caused the timeout.<br>• **Fact:** A timeout is a symptom; get the underlying Pod failure first. |
| **27.** Rollback versus roll-forward? | • **Answer:** I would roll back when the previous release is healthy and compatible with the current schema and configuration.<br>• **Fact:** A rollback is not guaranteed to undo side effects outside Helm. |
| **28.** What if Production approval is rejected? | • **Answer:** I would keep Production blocked and inspect the stated rejection or failed check. I would correct the underlying issue and follow the approved request process rather than bypassing controls.<br>• **Fact:** Approval gates are protected resource configuration, not ordinary shell steps. |
| **29.** How do you prevent concurrent Helm upgrades? | • **Answer:** I would configure an Exclusive lock check on the Azure DevOps environment referenced by all ReleaseGuard deployments.<br>• **Fact:** lockBehavior controls an existing lock; it does not create one. |
| **30.** How do you plan release disaster recovery? | • **Answer:** I would retain Git-managed Terraform and Helm definitions, approved container digests, and the necessary configuration.<br>• **Fact:** Recovery procedures must be tested with the real artifact and data dependencies. |

**Cornell summary:** I would inspect Pods, events, startup logs, and Helm history to identify whether readiness, image pulling, scheduling or storage caused the timeout.

### Cornell page 7 — Part A — The 40 topic questions (eight batches)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **31.** Concurrent PostgreSQL tests collide: what changes? | • **Answer:** I would confirm the two CI runs share mutable test records or database state. I would provision a separate ephemeral PostgreSQL service per run and initialize deterministic data.<br>• **Fact:** Isolation solves data collisions without serializing unrelated builds. |
| **32.** Sonatype reports a critical issue but deploy proceeds: why? | • **Answer:** I would check whether the Sonatype policy evaluation returns a failing task result and whether continueOnError suppresses it.<br>• **Fact:** The scan must fail a job; a warning alone cannot block downstream stages. |
| **33.** Frontend healthy but backend CrashLoopBackOff: recovery? | • **Answer:** I would treat the release as failed rather than assuming the healthy frontend proves success. I would inspect backend events and previous logs, then restore its last approved Helm revision when safe.<br>• **Fact:** Separate Helm releases can have different recovery scopes. |
| **34.** Frontend depends on a backend field not yet deployed: fix? | • **Answer:** I would identify this as an API compatibility and deployment ordering problem. I would deploy a backward-compatible backend first, verify the interface, and only then deploy the new Vite frontend.<br>• **Fact:** Readiness success does not validate a two-component API contract. |
| **35.** Helm succeeds but later smoke test returns 500: action? | • **Answer:** I would fail release validation even though Helm completed. I would inspect the failing FastAPI route, logs, configuration, and PostgreSQL connectivity while assessing safe recovery.<br>• **Fact:** A post-Helm validation failure requires its own recovery orchestration. |

**Cornell summary:** I would confirm the two CI runs share mutable test records or database state. I would provision a separate ephemeral PostgreSQL service per run and initialize deterministic data.

### Cornell page 8 — Part A — The 40 topic questions (eight batches)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **36.** How do you enforce enterprise release governance? | • **Answer:** I would standardize Azure DevOps pipelines with centrally owned extends templates and quality gates.<br>• **Fact:** A shared template alone can be omitted unless protected resource checks require it. |
| **37.** How do you promote exactly the approved Dev image? | • **Answer:** I would capture the registry digest from the image that passed CI tests and scanning. I would deploy it by digest to Dev AKS and preserve the approved reference as a pipeline artifact.<br>• **Fact:** Dev and Prod can have different Helm values but must share image identity. |
| **38.** Canary gets HTTP 500: how do you respond? | • **Answer:** I would stop the Canary rollout immediately and return traffic to Stable by changing HTTPRoute weights to 100 and zero.<br>• **Fact:** Traffic rollback is faster than rebuilding but cannot undo shared database changes. |
| **39.** How would you run a secure emergency hotfix? | • **Answer:** I would branch from the exact Production commit, not a main branch containing unreleased changes.<br>• **Fact:** Emergency speed should reduce change scope, not remove security controls. |
| **40.** Design the complete enterprise ReleaseGuard delivery system. | • **Answer:** I would govern GitHub pull requests and Azure DevOps YAML with reusable secure templates.<br>• **Fact:** Release success means tested artifact identity plus verified application functionality plus authorized promotion. |

**Cornell summary:** I would standardize Azure DevOps pipelines with centrally owned extends templates and quality gates.

### Cornell page 9 — Part B — Strict mock interview: all 15 scenarios

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **41.** Mock 1 — Team wants to remove slow integration tests. | • **Answer:** I would first determine whether integration tests are really the pipeline bottleneck.<br>• **Fact:** Original score 7/10. Prefer parallel jobs within one gated pipeline over loosely connected standalone pipelines. |
| **42.** Mock 2 — --atomic Helm upgrade succeeds; smoke test fails. | • **Answer:** I would explain that Helm --atomic only rolls back when Helm itself fails. I would inspect FastAPI logs and PostgreSQL connectivity while assessing whether the previous version is safe.<br>• **Fact:** Original score 6/10. The smoke test is outside an already completed Helm command. |
| **43.** Mock 3 — Two pipelines deploy same Helm release. | • **Answer:** I would configure an Exclusive lock check on the Azure DevOps environment used by both deployment jobs. I would use runLatest for the latest eligible run or sequential if every run is required.<br>• **Fact:** Original score 8/10. runLatest does not necessarily cancel a run that already holds the lock. |
| **44.** Mock 4 — Critical Sonatype vulnerability still deploys. | • **Answer:** I would remove continueOnError and ensure the Lifecycle task returns failure on a blocking policy violation.<br>• **Fact:** Original score 8/10. Setting continueOnError false alone is insufficient if the scanner returns success. |
| **45.** Mock 5 — Same tag rebuilt for Production. | • **Answer:** I would explain that the same commit and tag can still produce different image bytes due to changing base images or dependencies.<br>• **Fact:** Original score 7/10. ACR, not AWS ECR; Git commit SHA differs from container digest. |

**Cornell summary:** I would first determine whether integration tests are really the pipeline bottleneck. I would explain that Helm --atomic only rolls back when Helm itself fails.

### Cornell page 10 — Part B — Strict mock interview: all 15 scenarios

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **46.** Mock 6 — Failing 10% Canary. | • **Answer:** I would immediately reduce the Canary HTTPRoute backend weight to zero and restore 100 percent to Stable.<br>• **Fact:** Original score 8/10. State actual stable/canary weights and verification. |
| **47.** Mock 7 — Developer bypasses Production Environment approval. | • **Answer:** I would explain that removing the environment reference bypasses checks attached solely to that environment.<br>• **Fact:** Original score 7/10. Secure credentials and authorization as well as the environment. |
| **48.** Mock 8 — Rolling deploy causes HTTP 503. | • **Answer:** I would recognize that maxUnavailable one allows a replica to be unavailable and a missing readiness probe can send traffic to a not-ready application.<br>• **Fact:** Original score 5/10. Zero downtime still requires capacity and correct readiness behavior. |
| **49.** Mock 9 — Coverage 65%, required 80%, pipeline passes. | • **Answer:** I would point out that generating and publishing coverage XML does not enforce a minimum percentage. I would add pytest-cov --cov-fail-under=80 so the job fails below the threshold.<br>• **Fact:** Original score 6/10. Exact pytest option is essential. |
| **50.** Mock 10 — Database column renamed, rollback requested. | • **Answer:** I would refuse an immediate blind Helm rollback because v150 still expects the old column and Helm cannot reverse the schema change.<br>• **Fact:** Original score 6/10. Expand-and-Contract is the preventive strategy; roll-forward is a recovery option. |

**Cornell summary:** I would immediately reduce the Canary HTTPRoute backend weight to zero and restore 100 percent to Stable.

### Cornell page 11 — Part B — Strict mock interview: all 15 scenarios

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **51.** Mock 11 — Intermittent integration failures; team asks continueOnError. | • **Answer:** I would reject continueOnError for the full mandatory suite because it hides genuine regressions.<br>• **Fact:** Original score 3/10. This was the highest-priority safety correction. |
| **52.** Mock 12 — Emergency fix; main has unreleased changes. | • **Answer:** I would branch from the currently deployed Production commit rather than main.<br>• **Fact:** Original score 7/10. Never publish an emergency release rebuilt from unrelated newer main content. |
| **53.** Mock 13 — New frontend deployed before compatible backend. | • **Answer:** I would identify an API contract mismatch, not a successful overall application release.<br>• **Fact:** Original score 7/10. Require automated contract tests, not only informal developer review. |
| **54.** Mock 14 — Cut 30-minute CI to 15 without losing security. | • **Answer:** I would measure the actual critical path and cache pip and npm dependency downloads. I would parallelize independent unit, integration, frontend and eligible scan jobs and reuse Docker layers.<br>• **Fact:** Original score 8/10. Approval protects CD but is not itself a CI runtime optimization. |
| **55.** Mock 15 — Design complete ReleaseGuard CI/CD. | • **Answer:** I would use GitHub review and Azure DevOps governed templates for CI and CD.<br>• **Fact:** Original score 8/10. Describe the whole lifecycle in a memorable sequence. |

**Cornell summary:** I would reject continueOnError for the full mandatory suite because it hides genuine regressions. I would branch from the currently deployed Production commit rather than main.

## Last-minute Cornell recall

- **Cause:** Name the failing layer, not only the symptom.
- **Control:** State the precise YAML, IAM, Terraform, Docker, Helm or Kubernetes mechanism that enforces the fix.
- **Proof:** Give one command or observable result that confirms success.
- **ReleaseGuard:** Distinguish current Dev implementation from proposed Production and platform governance.

**Coverage:** 55 original question/scenario cues retained (Q: 55). The former long prose and large example blocks were deliberately replaced with concise Cornell notes. GitHub PR diff preserves the original for reference.
