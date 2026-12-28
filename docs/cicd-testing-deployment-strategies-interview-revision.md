# CI/CD Testing & Deployment Strategies — Lead DevOps Interview Revision Guide

> **Scope:** ReleaseGuard / enterprise-devsecops-azure-aks · Azure DevOps YAML · GitHub · FastAPI · Vite · PostgreSQL · Docker · ACR · AKS · Helm · Gateway API.  
> **Learning format:** concise natural first-person **Spoken answer** → **Why/how** → minimal implementation example.  
> **Experience boundary:** This handbook documents interview-ready patterns. Do **not** claim the planned Production environment, advanced automated test suite, full security gating, or Canary/Blue-Green routing have already been implemented.

## Fast review: key distinctions

| Concept | Remember |
|---|---|
| Helm 3 failed upgrade | `--atomic --wait --timeout 5m` attempts rollback on upgrade failure |
| Helm succeeds, later smoke test fails | Separate pipeline rollback handler; `--atomic` cannot see later test failures |
| Integration tests | Isolated temporary PostgreSQL per job; still mandatory |
| Code coverage gate | `--cov-fail-under=80`; publishing XML alone is not enforcement |
| Security gate | Scanner must fail on blocking policy; no `continueOnError: true` |
| Immutable promotion | ACR `repository@sha256:digest` is artifact identity, not Git commit SHA |
| Rolling update | `maxUnavailable: 0`, `maxSurge: 1`, readiness and graceful shutdown |
| Canary | Gateway API `HTTPRoute` weights; Stable 100/Canary 0 on failure |
| Helm release concurrency | Environment Exclusive lock + `lockBehavior`; all release writers participate |
| Unsafe schema rollback | Preserve data, assess compatibility, Expand-and-Contract for prevention |
| Production controls | Protected Environment **and** protected Production WIF service connection |
| Required templates | `extends` plus Required template check, not shared YAML alone |

## Part A — The 40 topic questions (eight batches)

### 1. What tests belong in enterprise CI/CD?

**Spoken answer:** I would build a layered test strategy rather than relying on a single check. I would run fast unit tests first, then database integration and API contract tests, followed by image security validation. After deploying to AKS, I would run smoke tests and a small critical E2E suite before promotion.

**Why/how:** Test individual behavior, dependencies, interfaces, image safety, and the deployed system at different stages.

**Minimal YAML / commands:**

```text
python -m pytest app/backend/tests -q
```

### 2. How do you automate unit tests in Azure DevOps?

**Spoken answer:** I would execute FastAPI pytest tests automatically for pull requests and changes to main. I would produce JUnit XML and publish it through Azure DevOps even when tests fail. I would make the test failure block dependent image publication.

**Why/how:** Publishing results is diagnostic; the pytest exit status enforces the release gate.

**Minimal YAML / commands:**

```text
python -m pytest app/backend/tests --junitxml=test-results.xml
# Publish using PublishTestResults@2; condition: succeededOrFailed()
```

### 3. Difference between unit and integration testing?

**Spoken answer:** I use unit tests to validate functions independently with controlled dependencies. I use integration tests to validate real interactions such as FastAPI talking to PostgreSQL. I would isolate the integration database and require both test levels before promotion.

**Why/how:** Unit tests are fast and isolated; integration tests exercise component boundaries.

**Minimal YAML / commands:**

```text
python -m pytest tests/unit -q
python -m pytest tests/integration -q
```

### 4. What is smoke testing after AKS deployment?

**Spoken answer:** I use smoke tests to validate a few essential application functions from the deployed endpoint. For ReleaseGuard, I would exercise the API through the Istio Gateway after Helm completes. If it fails, I would fail release validation and follow a separate controlled recovery process.

**Why/how:** Helm readiness does not establish end-user functionality.

**Minimal YAML / commands:**

```text
curl -fsS https://<dev-host>/api/health
```

### 5. Compare Rolling, Blue-Green, and Canary.

**Spoken answer:** I would use RollingUpdate as the basic AKS deployment strategy for low-complexity changes. I would use Blue-Green when I need a controlled traffic switch between full versions. I would use Canary to expose a small traffic fraction before expansion, with explicit rollback conditions.

**Why/how:** Rolling replaces Pods; Blue-Green switches destinations; Canary weights traffic.

**Minimal YAML / commands:**

```text
# Rolling: maxSurge: 1; maxUnavailable: 0
# Canary HTTPRoute backendRefs weights: stable 90, canary 10
```

### 6. How would you implement low-downtime rolling updates?

**Spoken answer:** I would maintain multiple replicas and set maxUnavailable to zero with a positive maxSurge. I would configure accurate readiness probes and graceful termination so Kubernetes removes Pods only when replacements can serve traffic. I would verify rollout status and perform an API smoke test.

**Why/how:** Pod Ready alone depends on a correctly implemented readiness probe; capacity and graceful termination remain necessary.

**Minimal YAML / commands:**

```text
maxSurge: 1
maxUnavailable: 0
# kubectl rollout status deployment/releaseguard-backend -n <namespace>
```

### 7. How would you implement Blue-Green on AKS?

**Spoken answer:** I would deploy stable Blue and candidate Green workloads behind distinct Kubernetes Services. I would validate Green before changing the /api HTTPRoute backend to Green. I would retain Blue for rapid traffic switchback, while checking PostgreSQL compatibility before relying on rollback.

**Why/how:** Switching HTTPRoute destinations changes routing without rebuilding the image.

**Minimal YAML / commands:**

```text
# /api HTTPRoute backendRefs:
- name: releaseguard-backend-green
  port: 80
  weight: 100
```

### 8. How would you implement Canary with Istio Gateway?

**Spoken answer:** I would keep stable and candidate backend versions deployed simultaneously. I would configure an HTTPRoute to send 90 percent of traffic to stable and 10 percent to canary. I would validate the candidate and progressively raise its weight or set it to zero on failure.

**Why/how:** The Gateway API weight is a relative request split, not an exact user count.

**Minimal YAML / commands:**

```text
backendRefs:
- {name: releaseguard-backend-stable, port: 80, weight: 90}
- {name: releaseguard-backend-canary, port: 80, weight: 10}
```

### 9. How do you verify a release before pipeline success?

**Spoken answer:** I would check the Helm status, Kubernetes rollout, and deployed image identity. I would then test the real application endpoint and critical frontend-to-backend functionality. I would allow promotion only when these mandatory checks pass.

**Why/how:** Kubernetes rollout is infrastructure readiness; smoke tests exercise the application.

**Minimal YAML / commands:**

```text
kubectl rollout status deployment/releaseguard-backend -n <namespace>
curl -fsS https://<dev-host>/api/health
```

### 10. Automatic versus manual Helm rollback?

**Spoken answer:** I would use Helm 3 --atomic for failures within the upgrade operation. If Helm succeeds but a later smoke test fails, I would invoke a separate approved rollback to the last known healthy revision. I would verify rollout, image identity, and application behavior after recovery.

**Why/how:** --atomic does not cover an independent post-Helm test task.

**Minimal YAML / commands:**

```text
helm upgrade --install releaseguard-backend ./helm/releaseguard-backend --atomic --wait --timeout 5m
helm rollback releaseguard-backend <healthy-revision> -n <namespace> --wait
```

### 11. How do you automate FastAPI/PostgreSQL integration tests?

**Spoken answer:** I would start a disposable PostgreSQL service container in a dedicated Azure DevOps test job. I would wait for database readiness, initialize synthetic data, and run pytest integration tests. I would fail validation and block downstream publishing if the tests fail.

**Why/how:** Do not point CI integration tests at a shared Dev database.

**Minimal YAML / commands:**

```text
python -m pytest app/backend/tests/integration -q
```

### 12. How does FastAPI API contract testing work?

**Spoken answer:** I would treat the OpenAPI schema as an agreed interface between the Vite frontend and FastAPI backend. I would validate the schema and compare it against the approved baseline for breaking changes. I would also run consumer or API tests for response fields and HTTP behavior.

**Why/how:** OpenAPI linting alone does not detect breaking contract changes.

**Minimal YAML / commands:**

```text
# Export and validate OpenAPI; compare with approved baseline
# Assert expected fields and types in pytest API tests
```

### 13. How would you automate browser E2E testing?

**Spoken answer:** I would run a small Playwright suite against an isolated ReleaseGuard deployment. It would open the Vite interface, exercise a critical workflow, and validate calls through the Gateway to FastAPI. I would publish failures and block promotion when critical E2E scenarios fail.

**Why/how:** E2E tests cover integrated user workflows, not just a healthy landing page.

**Minimal YAML / commands:**

```text
npm ci
npx playwright install --with-deps chromium
npx playwright test --project=chromium
```

### 14. How do you manage CI test data?

**Spoken answer:** I would provision temporary PostgreSQL instances or unique databases for each test job. I would seed predictable synthetic data and clean up resources after tests finish. I would never use Production data or shared mutable application databases for destructive CI checks.

**Why/how:** Parallel execution is only reliable when tests cannot mutate each other's data.

**Minimal YAML / commands:**

```text
# Azure DevOps jobs: services: {postgres: postgres}
# Supply DATABASE_URL via environment variable
```

### 15. How do you enforce quality gates?

**Spoken answer:** I would make required test and policy stages return a failing result on violations. I would configure image publishing and deployments to depend on all mandatory checks succeeding. I would reinforce these rules with protected connections and centrally enforced templates.

**Why/how:** A scanner report with continueOnError does not provide an effective gate.

**Minimal YAML / commands:**

```text
- stage: DeployDev
  dependsOn: [UnitTests, IntegrationTests, SecurityScan, PublishImage]
  condition: succeeded()
```

### 16. How do you publish test results?

**Spoken answer:** I would generate JUnit XML from pytest and publish it using PublishTestResults@2. I would run publishing even after a failed test so developers receive meaningful diagnostics. I would still rely on the pytest result to fail the validation job.

**Why/how:** Reporting a failure and enforcing a failure are different operations.

**Minimal YAML / commands:**

```text
python -m pytest app/backend/tests --junitxml=test-results.xml
# PublishTestResults@2 condition: succeededOrFailed()
```

### 17. How would you enforce 80 percent code coverage?

**Spoken answer:** I would use pytest-cov to measure backend coverage and enforce the agreed minimum in the test command. I would configure --cov-fail-under=80 so insufficient coverage returns a nonzero exit code. I would publish the XML report even if the gate fails.

**Why/how:** PublishCodeCoverageResults@2 shows the report; it does not set an 80% threshold.

**Minimal YAML / commands:**

```text
python -m pytest app/backend/tests --cov=app/backend --cov-report=xml:coverage.xml --cov-fail-under=80
```

### 18. How would you parallelize independent tests?

**Spoken answer:** I would split backend unit tests, frontend validation, integration tests, and eligible security checks into independent Azure DevOps jobs. I would give each integration job its own PostgreSQL test service and data. I would make image promotion wait until every mandatory job succeeds.

**Why/how:** Parallel execution needs sufficient hosted agent concurrency and clear dependencies.

**Minimal YAML / commands:**

```text
jobs:
- job: BackendTests
  steps: [...]
- job: IntegrationTests
  steps: [...]
- job: FrontendTests
  steps: [...]
```

### 19. How would you handle flaky tests?

**Spoken answer:** I would not enable continueOnError for a mandatory test suite. I would investigate database readiness, timing, shared data, and test cleanup, then make the test deterministic. If necessary, I would quarantine only an individually approved test for a short period with an owner and remediation plan.

**Why/how:** Retries are diagnostic; suppressing all integration failures is unsafe.

**Minimal YAML / commands:**

```text
# Keep continueOnError: false
python -m pytest tests/integration -q
```

### 20. How would you reduce slow CI duration?

**Spoken answer:** I would find the actual critical path before changing pipeline behavior. I would cache Python and npm downloads, parallelize independent validations, and improve Docker layer reuse. I would preserve all blocking quality and security gates and compare the pipeline duration afterward.

**Why/how:** Parallelization and caching accelerate unchanged work without eliminating evidence.

**Minimal YAML / commands:**

```text
# Cache@2 for npm cache keyed on package-lock.json
# Build once; test and scan before promotion
```

### 21. How do you design Production approvals?

**Spoken answer:** I would define an Azure DevOps Production environment and restrict who can approve changes. I would configure approvals and branch-control checks on protected resources, not just YAML. I would also protect the Production WIF service connection so alternate jobs cannot bypass the environment gate.

**Why/how:** An approval on an environment only runs when a job uses that environment.

**Minimal YAML / commands:**

```text
# Project settings > Service connections > Production connection
# Approvals and checks; Pipeline permissions
```

### 22. How do you promote the same image to Production?

**Spoken answer:** I would build and scan the image once and store the approved image digest in release metadata. I would deploy the exact repository@sha256 reference to Dev and validate it. I would reuse that same digest for Production with environment-specific Helm values.

**Why/how:** A matching image tag or Git commit does not guarantee identical bytes after rebuilding.

**Minimal YAML / commands:**

```text
helm upgrade --install releaseguard-backend ./helm/releaseguard-backend --set-string image.digest='sha256:<approved>'
```

### 23. How do you prove artifact integrity and traceability?

**Spoken answer:** I would record the commit SHA, Azure DevOps run, test results, security evaluations, and ACR digest for each release. I would bind deployment authorization to the approved digest rather than a mutable tag. I would verify the actual Deployment image identity against that approval record.

**Why/how:** Git SHA is source identity; container SHA256 digest is built artifact identity.

**Minimal YAML / commands:**

```text
kubectl get deploy releaseguard-backend -n <namespace> -o jsonpath='{.spec.template.spec.containers[*].image}'
```

### 24. How do feature flags reduce deployment risk?

**Spoken answer:** I would ask the application team to gate risky functionality behind an approved feature flag. I would deploy the tested image with the feature disabled and enable it gradually after validation. I would make sure the flag can be reversed promptly and obsolete flags are retired.

**Why/how:** Runtime flags need application support; Helm-only flags may require a rollout.

**Minimal YAML / commands:**

```text
# Example application config: featureFlags.newDashboard: false
```

### 25. How can PostgreSQL schema changes stay backward-compatible?

**Spoken answer:** I would use Expand-and-Contract for changes shared by old and new FastAPI Pods. I would add compatible fields first, deploy code that safely supports both versions, then remove old fields only after all consumers migrate. I would test both version combinations and avoid assuming Helm rollback reverses schema changes.

**Why/how:** Schema compatibility is essential during rolling and Blue-Green cutovers.

**Minimal YAML / commands:**

```text
ALTER TABLE release_requests ADD COLUMN request_status TEXT;
-- Backfill and coordinate writes before eventual cleanup
```

### 26. A Helm upgrade times out: how do you recover?

**Spoken answer:** I would inspect Pods, events, startup logs, and Helm history to identify whether readiness, image pulling, scheduling or storage caused the timeout. I would verify whether --atomic restored the previous healthy release. If recovery is incomplete, I would restore the known-good revision safely and test the endpoint.

**Why/how:** A timeout is a symptom; get the underlying Pod failure first.

**Minimal YAML / commands:**

```text
kubectl describe pod <pod> -n <namespace>
kubectl logs <pod> -n <namespace> --previous
helm history releaseguard-backend -n <namespace>
```

### 27. Rollback versus roll-forward?

**Spoken answer:** I would roll back when the previous release is healthy and compatible with the current schema and configuration. I would roll forward when a database or external state change makes older binaries unsafe. I would validate the chosen recovery with the application team and preserve data before potentially destructive steps.

**Why/how:** A rollback is not guaranteed to undo side effects outside Helm.

**Minimal YAML / commands:**

```text
helm rollback releaseguard-backend <healthy-revision> -n <namespace> --wait
```

### 28. What if Production approval is rejected?

**Spoken answer:** I would keep Production blocked and inspect the stated rejection or failed check. I would correct the underlying issue and follow the approved request process rather than bypassing controls. I would ensure that the Production WIF connection and permissions also prevent an alternate route to deploy.

**Why/how:** Approval gates are protected resource configuration, not ordinary shell steps.

**Minimal YAML / commands:**

```text
# production Environment > Approvals and checks
# Service connection > Pipeline permissions
```

### 29. How do you prevent concurrent Helm upgrades?

**Spoken answer:** I would configure an Exclusive lock check on the Azure DevOps environment referenced by all ReleaseGuard deployments. I would use runLatest to favor the newest eligible run or sequential when every release must execute. I would ensure no alternate pipeline can bypass the locked resource.

**Why/how:** lockBehavior controls an existing lock; it does not create one.

**Minimal YAML / commands:**

```text
- stage: DeployDev
  lockBehavior: runLatest
# dev Environment > Approvals and checks > Exclusive lock
```

### 30. How do you plan release disaster recovery?

**Spoken answer:** I would retain Git-managed Terraform and Helm definitions, approved container digests, and the necessary configuration. I would separate a simple bad-release rollback from cluster or data recovery. I would require a verified PostgreSQL backup and restore process because a PVC and Terraform do not restore lost database content.

**Why/how:** Recovery procedures must be tested with the real artifact and data dependencies.

**Minimal YAML / commands:**

```text
helm history releaseguard-backend -n <namespace>
helm rollback releaseguard-backend <healthy-revision> -n <namespace> --wait
```

### 31. Concurrent PostgreSQL tests collide: what changes?

**Spoken answer:** I would confirm the two CI runs share mutable test records or database state. I would provision a separate ephemeral PostgreSQL service per run and initialize deterministic data. I would then retain parallelism and verify that failures no longer correlate with concurrent runs.

**Why/how:** Isolation solves data collisions without serializing unrelated builds.

**Minimal YAML / commands:**

```text
# Each Azure DevOps job gets its own service container
```

### 32. Sonatype reports a critical issue but deploy proceeds: why?

**Spoken answer:** I would check whether the Sonatype policy evaluation returns a failing task result and whether continueOnError suppresses it. I would enforce policy failure, then make build or image promotion depend on successful security validation. I would protect mandatory scanning through centrally governed templates and protected connection checks.

**Why/how:** The scan must fail a job; a warning alone cannot block downstream stages.

**Minimal YAML / commands:**

```text
continueOnError: false
# Enforce blocking policy within Sonatype task configuration
```

### 33. Frontend healthy but backend CrashLoopBackOff: recovery?

**Spoken answer:** I would treat the release as failed rather than assuming the healthy frontend proves success. I would inspect backend events and previous logs, then restore its last approved Helm revision when safe. I would verify frontend-to-backend compatibility and run end-to-end functionality checks.

**Why/how:** Separate Helm releases can have different recovery scopes.

**Minimal YAML / commands:**

```text
kubectl logs <backend-pod> -n <namespace> --previous
helm rollback releaseguard-backend <healthy-revision> -n <namespace> --wait
```

### 34. Frontend depends on a backend field not yet deployed: fix?

**Spoken answer:** I would identify this as an API compatibility and deployment ordering problem. I would deploy a backward-compatible backend first, verify the interface, and only then deploy the new Vite frontend. If users are already affected, I would restore the last compatible frontend while correcting the contract.

**Why/how:** Readiness success does not validate a two-component API contract.

**Minimal YAML / commands:**

```text
# DeployBackend succeeds and passes contract tests before DeployFrontend
```

### 35. Helm succeeds but later smoke test returns 500: action?

**Spoken answer:** I would fail release validation even though Helm completed. I would inspect the failing FastAPI route, logs, configuration, and PostgreSQL connectivity while assessing safe recovery. I would invoke an approved rollback handler and re-run smoke tests, since Helm --atomic cannot reverse an unrelated later task failure.

**Why/how:** A post-Helm validation failure requires its own recovery orchestration.

**Minimal YAML / commands:**

```text
curl -fsS https://<dev-host>/api/health
helm rollback releaseguard-backend <healthy-revision> -n <namespace> --wait
```

### 36. How do you enforce enterprise release governance?

**Spoken answer:** I would standardize Azure DevOps pipelines with centrally owned extends templates and quality gates. I would enforce Required template checks on protected service connections and use restricted pipeline permissions. I would protect GitHub branches and preserve traceability from commit to approved image digest.

**Why/how:** A shared template alone can be omitted unless protected resource checks require it.

**Minimal YAML / commands:**

```text
extends:
  template: pipelines/templates/secure-ci.yml@platform
```

### 37. How do you promote exactly the approved Dev image?

**Spoken answer:** I would capture the registry digest from the image that passed CI tests and scanning. I would deploy it by digest to Dev AKS and preserve the approved reference as a pipeline artifact. I would use the same digest for Production after checks and approvals, without rebuilding.

**Why/how:** Dev and Prod can have different Helm values but must share image identity.

**Minimal YAML / commands:**

```text
# image.repository@sha256:<approved-image-digest>
```

### 38. Canary gets HTTP 500: how do you respond?

**Spoken answer:** I would stop the Canary rollout immediately and return traffic to Stable by changing HTTPRoute weights to 100 and zero. I would verify route acceptance and functional calls against the stable backend. I would prevent further promotion of the failing digest and diagnose its logs and dependencies separately.

**Why/how:** Traffic rollback is faster than rebuilding but cannot undo shared database changes.

**Minimal YAML / commands:**

```text
backendRefs:
- {name: releaseguard-backend-stable, port: 80, weight: 100}
- {name: releaseguard-backend-canary, port: 80, weight: 0}
```

### 39. How would you run a secure emergency hotfix?

**Spoken answer:** I would branch from the exact Production commit, not a main branch containing unreleased changes. I would run necessary tests and security scans, obtain expedited authorized approval, and deploy the vetted hotfix image digest. I would verify the fix and then merge or cherry-pick it back to main through the normal review process.

**Why/how:** Emergency speed should reduce change scope, not remove security controls.

**Minimal YAML / commands:**

```text
git switch -c hotfix/backend-api-fix <prod-commit-sha>
git push -u origin hotfix/backend-api-fix
```

### 40. Design the complete enterprise ReleaseGuard delivery system.

**Spoken answer:** I would govern GitHub pull requests and Azure DevOps YAML with reusable secure templates. I would run unit, integration, frontend, API contract, SonarQube and Sonatype validation, then build and scan images before accepting immutable digests in ACR. I would validate Helm deployment and real application workflows on Dev AKS, reuse approved digests with Production approvals, and define separate recovery paths for failed Helm upgrades and failed post-deploy tests.

**Why/how:** Release success means tested artifact identity plus verified application functionality plus authorized promotion.

**Minimal YAML / commands:**

```text
Validate → Security → Build/Trivy → ACR digest → DeployDev/Smoke → Approval → DeployProd
```


## Part B — Strict mock interview: all 15 scenarios

**Original mock total:** 101/150 (67.3%). Rubric per question: technical 4, practical 3, clarity/Lead judgment 3.

### 41. Mock 1 — Team wants to remove slow integration tests.

**Spoken answer:** I would first determine whether integration tests are really the pipeline bottleneck. I would use dependency caching and parallel unit, integration, and frontend jobs, with an isolated PostgreSQL service for integration tests. I would keep integration tests mandatory before image promotion instead of removing them.

**Why/how:** Original score 7/10. Prefer parallel jobs within one gated pipeline over loosely connected standalone pipelines.

**Minimal YAML / commands:**

```text
# Independent jobs + common dependent BuildAndPush stage
```

### 42. Mock 2 — --atomic Helm upgrade succeeds; smoke test fails.

**Spoken answer:** I would explain that Helm --atomic only rolls back when Helm itself fails. I would inspect FastAPI logs and PostgreSQL connectivity while assessing whether the previous version is safe. I would design a separate post-smoke-test rollback handler using the approved healthy Helm revision and revalidate the API.

**Why/how:** Original score 6/10. The smoke test is outside an already completed Helm command.

**Minimal YAML / commands:**

```text
helm history releaseguard-backend -n <namespace>
helm rollback releaseguard-backend <healthy-revision> -n <namespace> --wait
```

### 43. Mock 3 — Two pipelines deploy same Helm release.

**Spoken answer:** I would configure an Exclusive lock check on the Azure DevOps environment used by both deployment jobs. I would use runLatest for the latest eligible run or sequential if every run is required. I would verify all write paths use the protected environment, because lockBehavior alone cannot create or enforce a lock.

**Why/how:** Original score 8/10. runLatest does not necessarily cancel a run that already holds the lock.

**Minimal YAML / commands:**

```text
# Environment > Approvals and checks > Exclusive lock
lockBehavior: runLatest
```

### 44. Mock 4 — Critical Sonatype vulnerability still deploys.

**Spoken answer:** I would remove continueOnError and ensure the Lifecycle task returns failure on a blocking policy violation. I would require the image publishing and deployment stages to depend on the successful scan. I would enforce the corporate extends template using a Required template check on protected deployment connections.

**Why/how:** Original score 8/10. Setting continueOnError false alone is insufficient if the scanner returns success.

**Minimal YAML / commands:**

```text
continueOnError: false
# Configure Sonatype blocking policy and dependent stages
```

### 45. Mock 5 — Same tag rebuilt for Production.

**Spoken answer:** I would explain that the same commit and tag can still produce different image bytes due to changing base images or dependencies. I would build once, test and scan, then record the immutable ACR digest. I would deploy that digest to Dev and Production and compare the live image identity against the approved artifact.

**Why/how:** Original score 7/10. ACR, not AWS ECR; Git commit SHA differs from container digest.

**Minimal YAML / commands:**

```text
kubectl get deploy releaseguard-backend -n <namespace> -o jsonpath='{.spec.template.spec.containers[*].image}'
```

### 46. Mock 6 — Failing 10% Canary.

**Spoken answer:** I would immediately reduce the Canary HTTPRoute backend weight to zero and restore 100 percent to Stable. I would confirm route reconciliation and test the stable API. I would quarantine the failed digest from promotion and investigate the candidate independently.

**Why/how:** Original score 8/10. State actual stable/canary weights and verification.

**Minimal YAML / commands:**

```text
# Stable weight: 100; Canary weight: 0
```

### 47. Mock 7 — Developer bypasses Production Environment approval.

**Spoken answer:** I would explain that removing the environment reference bypasses checks attached solely to that environment. I would also protect the Production WIF service connection with approvals and Required template checks. I would restrict its pipeline permissions and underlying Azure RBAC so alternative jobs cannot bypass governed deployment paths.

**Why/how:** Original score 7/10. Secure credentials and authorization as well as the environment.

**Minimal YAML / commands:**

```text
# Service connections > Production > Approvals and checks
# Pipeline permissions: selected pipelines only
```

### 48. Mock 8 — Rolling deploy causes HTTP 503.

**Spoken answer:** I would recognize that maxUnavailable one allows a replica to be unavailable and a missing readiness probe can send traffic to a not-ready application. I would use three replicas, maxUnavailable zero, maxSurge one, readiness probes, and graceful termination. I would verify rollout status and run an API smoke test before accepting deployment.

**Why/how:** Original score 5/10. Zero downtime still requires capacity and correct readiness behavior.

**Minimal YAML / commands:**

```text
maxUnavailable: 0
maxSurge: 1
# readinessProbe: HTTP GET /ready on 8000
```

### 49. Mock 9 — Coverage 65%, required 80%, pipeline passes.

**Spoken answer:** I would point out that generating and publishing coverage XML does not enforce a minimum percentage. I would add pytest-cov --cov-fail-under=80 so the job fails below the threshold. I would still publish the report on failure and make image publishing dependent on successful validation.

**Why/how:** Original score 6/10. Exact pytest option is essential.

**Minimal YAML / commands:**

```text
python -m pytest app/backend/tests --cov=app/backend --cov-fail-under=80
```

### 50. Mock 10 — Database column renamed, rollback requested.

**Spoken answer:** I would refuse an immediate blind Helm rollback because v150 still expects the old column and Helm cannot reverse the schema change. I would preserve database state and coordinate a tested compatible roll-forward fix. I would prevent recurrence with Expand-and-Contract and compatibility testing across both versions.

**Why/how:** Original score 6/10. Expand-and-Contract is the preventive strategy; roll-forward is a recovery option.

**Minimal YAML / commands:**

```text
ALTER TABLE release_requests ADD COLUMN request_status TEXT;
```

### 51. Mock 11 — Intermittent integration failures; team asks continueOnError.

**Spoken answer:** I would reject continueOnError for the full mandatory suite because it hides genuine regressions. I would investigate PostgreSQL readiness, data isolation, timing, and cleanup and make the tests deterministic. I would permit only time-limited, individually approved quarantine with ownership, not a blanket bypass.

**Why/how:** Original score 3/10. This was the highest-priority safety correction.

**Minimal YAML / commands:**

```text
continueOnError: false
# Diagnose individual flaky tests; retain mandatory suite
```

### 52. Mock 12 — Emergency fix; main has unreleased changes.

**Spoken answer:** I would branch from the currently deployed Production commit rather than main. I would build and test the smallest hotfix, run Sonatype checks and secure expedited approval, then deploy its approved digest. I would validate the release and incorporate the change back into main via review.

**Why/how:** Original score 7/10. Never publish an emergency release rebuilt from unrelated newer main content.

**Minimal YAML / commands:**

```text
git switch -c hotfix/backend-api-fix <prod-commit-sha>
```

### 53. Mock 13 — New frontend deployed before compatible backend.

**Spoken answer:** I would identify an API contract mismatch, not a successful overall application release. I would deploy a backward-compatible FastAPI version first, check response contracts, and only then deploy the new frontend. If users were affected, I would roll the frontend back to a known compatible revision.

**Why/how:** Original score 7/10. Require automated contract tests, not only informal developer review.

**Minimal YAML / commands:**

```text
# DeployBackend + API contract tests precede DeployFrontend
```

### 54. Mock 14 — Cut 30-minute CI to 15 without losing security.

**Spoken answer:** I would measure the actual critical path and cache pip and npm dependency downloads. I would parallelize independent unit, integration, frontend and eligible scan jobs and reuse Docker layers. I would keep mandatory security and tests as promotion dependencies and assess real execution improvement.

**Why/how:** Original score 8/10. Approval protects CD but is not itself a CI runtime optimization.

**Minimal YAML / commands:**

```text
# Cache@2; independent jobs; BuildAndScan dependsOn all gates
```

### 55. Mock 15 — Design complete ReleaseGuard CI/CD.

**Spoken answer:** I would use GitHub review and Azure DevOps governed templates for CI and CD. I would validate FastAPI, Vite and PostgreSQL interactions with tests, apply SonarQube and Sonatype gates, then Trivy-scan approved Docker images and record ACR digests. I would deploy to Dev AKS with Helm, smoke-test the app, promote exact digests with Production approval, and enforce distinct Helm and post-deploy recovery logic.

**Why/how:** Original score 8/10. Describe the whole lifecycle in a memorable sequence.

**Minimal YAML / commands:**

```text
Validate → Secure → Build → Scan → ACR → Dev/Smoke → Approve → Prod
```


## Part C — Focused review of weak answers

1. **Flaky tests (original Q11, 3/10):** Never accept `continueOnError: true` for all integration tests. Debug readiness, timing, isolation and cleanup; quarantine only a specific test under a controlled exception.
2. **Rolling update availability (original Q8, 5/10):** Say **maxUnavailable 0 + maxSurge 1 + readiness probe + graceful termination + capacity**. Verify `kubectl rollout status` and real API calls.
3. **Database compatibility (original Q10, 6/10):** Helm rollback cannot reverse PostgreSQL schema changes. Prefer **Expand → Transition → Deploy → Contract**, and choose roll-forward only if a tested safe fix exists.
4. **Post-deploy smoke failure (original Q2, 6/10):** Separate `--atomic` upgrade recovery from **explicit rollback after smoke-test failure**, using a known healthy revision and confirming API health.
5. **Coverage enforcement (original Q9, 6/10):** `--cov-report=xml` generates a report; `--cov-fail-under=80` enforces the policy; publish coverage on failure for diagnostics.

### Practical recovery drill

```bash
# Investigate
kubectl get pods -n <namespace>
kubectl describe pod <pod> -n <namespace>
kubectl logs <pod> -n <namespace> --previous
helm history releaseguard-backend -n <namespace>

# If rollback is approved AND database-compatible
helm rollback releaseguard-backend <healthy-revision> \
  -n <namespace> --wait --timeout 5m
kubectl rollout status deployment/releaseguard-backend \
  -n <namespace> --timeout=5m
curl -fsS https://<dev-host>/api/health
```

### Precise Azure DevOps gate patterns

```yaml
# Unit-test gate with published failure evidence
- bash: |
    python -m pytest app/backend/tests \
      --junitxml=test-results.xml \
      --cov=app/backend \
      --cov-report=xml:coverage.xml \
      --cov-fail-under=80
  displayName: Enforce backend tests and coverage

- task: PublishTestResults@2
  condition: succeededOrFailed()
  inputs:
    testResultsFormat: JUnit
    testResultsFiles: test-results.xml
    failTaskOnFailedTests: true
    failTaskOnMissingResultsFile: true
```

```yaml
# Separate policy: configure a real Exclusive lock check on Environment dev.
- stage: DeployDev
  lockBehavior: runLatest
  dependsOn: [Validate, Security, PublishImages]
  condition: succeeded()
  jobs:
  - deployment: DeployReleaseGuard
    environment: dev
    strategy:
      runOnce:
        deploy:
          steps:
          - bash: echo "Replace with approved WIF + Helm deployment"
```

**Cautions:** Placeholders and abbreviated YAML in this revision guide illustrate interview concepts, not ready-to-run repository configuration. Real stages need service container declarations, installed test tools, enforced scanner policy return codes, environment authorizations, accurate paths, and chart support for digest-based image references.

## Part D — Final spoken interview framework

> "I would first identify the release risk and define mandatory automated tests and security checks. I would build and scan each container image once, then record its immutable ACR digest. I would deploy the approved digest to Dev AKS using Helm, validate the workload and real application functionality, and promote the identical digest through protected Production approvals. I would enforce centrally managed templates through protected connections and Required template checks, prevent conflicting Helm releases with Exclusive locks, and maintain explicit recovery procedures for both Helm failures and post-deployment validation failures."

**Suggested next step:** Move to **GitHub Enterprise & GitHub Actions** after reviewing the five weak areas above. Monitoring, Observability and SRE are deliberately excluded.
