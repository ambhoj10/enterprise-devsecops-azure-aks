# Azure DevOps YAML CI/CD — Complete Interview Revision Guide

> **Cornell quick-revision format:** The **Cue** column is the interview question. **Notes** contain only two short bullets: the answer and one supporting fact or command. Review the cues without looking at the notes, then summarize each group aloud.
> **Experience boundary:** ReleaseGuard currently uses GitHub, Azure DevOps WIF, Terraform, ACR and Dev AKS for FastAPI, Vite/Nginx and PostgreSQL. Production and advanced enterprise controls are proposed unless verified. **Do not claim unimplemented work.**
> **Scope:** Interview prep only; no Monitoring / Observability / SRE. Existing mock grades are retained when recorded in question headings; unattempted mocks are not graded.

**Original guide context:** Scope: 40 original topic questions, 15 mock interview questions, 5 focused retests, 2 final drills and additional enterprise questions. Project context: GitHub `ambhoj10/enterprise-devsecops-azure-aks`; FastAPI Python backend; Node.js/Vite frontend compiled to static Nginx assets; Azure DevOps WIF `sc-azure-dev-wif`; Dev AKS `aks-devsecops-dev-ci` in `rg-devsecops-dev-ci`… Study method: Read the spoken answer aloud, then the why/how; practice the minimal examples near the end.

## Cornell cue-and-notes pages

### Cornell page 1 — Batch 1 (Q1–Q5)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q1.** Explain end-to-end FastAPI CI/CD on AKS | • **Answer:** I connect GitHub to Azure Pipelines with protected PR validation.<br>• **Fact:** Do not describe the Python backend as Node.js. Separate PR validation from main-branch Dev deployments. |
| **Q2.** Stage, job, step and task differences | • **Answer:** A stage represents a major phase, like Build or Deploy. A job groups steps on an agent, and steps can be scripts or predefined tasks.<br>• **Fact:** Deployment jobs additionally record environment deployment history. |
| **Q3.** Authenticate Azure DevOps to Azure securely | • **Answer:** I use an Azure Resource Manager connection based on Workload Identity Federation. Azure DevOps exchanges a short-lived OIDC token through Microsoft Entra instead of storing a client secret.<br>• **Fact:** WIF authentication, Azure RBAC authorization and API network reachability are distinct. |
| **Q4.** Multi-environment Dev and Production | • **Answer:** I build and scan once and deploy the same immutable digest across environments. Dev and Production have separate service connections, values and deployment permissions.<br>• **Fact:** Production is a proposed design for this project, not an already deployed environment. |
| **Q5.** Reusable YAML pipelines | • **Answer:** I maintain standard step, job and stage templates in a shared repository. Teams pass typed parameters for app name, Dockerfile and environment.<br>• **Fact:** Use extends plus Required template checks for mandatory enforcement. |

**Cornell summary:** I connect GitHub to Azure Pipelines with protected PR validation. A stage represents a major phase, like Build or Deploy.

### Cornell page 2 — Batch 2 (Q6–Q10)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q6.** Types of triggers in Azure Pipelines | • **Answer:** I use push CI, PR validation, schedule and pipeline-completion triggers. Branch and path filters determine when the runs start.<br>• **Fact:** Triggering a PR check doesn't enforce merging restrictions. |
| **Q7.** GitHub PR validation enforcement | • **Answer:** I connect GitHub to Azure Pipelines and run test and scan validation on pull requests. GitHub rulesets require successful Azure Pipelines status checks and reviewers before allowing merge.<br>• **Fact:** Enforce status checks in GitHub, not just YAML. |
| **Q8.** dependsOn versus condition | • **Answer:** dependsOn defines the graph of stage and job prerequisites. condition evaluates whether a stage or job should run.<br>• **Fact:** A custom condition can inadvertently bypass the default success requirement. |
| **Q9.** Pipeline Artifacts versus ACR images | • **Answer:** Pipeline Artifacts store build files or release metadata for later jobs. ACR stores container images pulled by AKS.<br>• **Fact:** Publishing and downloading Pipeline Artifacts are separate actions. |
| **Q10.** Manual approvals and environments | • **Answer:** I associate deployment jobs with Dev or Production environments. Resource owners configure approvals, branch checks and authorization outside YAML.<br>• **Fact:** An environment: reference alone does not create an approval check. |

**Cornell summary:** I use push CI, PR validation, schedule and pipeline-completion triggers. Branch and path filters determine when the runs start.

### Cornell page 3 — Batch 3 (Q11–Q15)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q11.** Variable scopes | • **Answer:** I use pipeline-scope variables for shared configuration, stage-scope for per-environment values and job-scope for task-local needs.<br>• **Fact:** Macro syntax uses $(variableName). |
| **Q12.** Parameters versus variables versus variable groups | • **Answer:** Parameters are typed compile-time template inputs and must not contain secrets. Variables support runtime configuration and output values.<br>• **Fact:** Use parameters for app and Dockerfile path, not API credentials. |
| **Q13.** Compile-time versus runtime expressions | • **Answer:** Template syntax evaluates before execution, runtime expressions evaluate during a run, and macros expand before tasks.<br>• **Fact:** Remember ${{ }}, $[ ] and $( ) as separate evaluation forms. |
| **Q14.** Protect CI/CD secrets | • **Answer:** I use WIF instead of Azure passwords and protected variable groups or Key Vault for other credentials. I authorize only necessary pipelines and map secrets into task environment variables when required.<br>• **Fact:** Kubernetes Sealed Secrets protect application runtime credentials separately. |
| **Q15.** Output variables between stages | • **Answer:** I create a named producer step with task.setvariable and isOutput=true. A consumer job in a later stage maps the value using stageDependencies.<br>• **Fact:** Memorize stageDependencies.Build.BuildImage.outputs['SetTag.imageTag']. |

**Cornell summary:** I use pipeline-scope variables for shared configuration, stage-scope for per-environment values and job-scope for task-local needs.

### Cornell page 4 — Batch 4 (Q16–Q20)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q16.** Step, job, stage and extends templates | • **Answer:** Step templates share commands, job templates share job structure and stage templates share delivery phases.<br>• **Fact:** Extends is stronger when coupled to Required template checks. |
| **Q17.** Central repository for templates | • **Answer:** I put approved templates into a separate platform-controlled repository. Azure Pipelines references it as a repository resource and uses an alias.<br>• **Fact:** For Azure Repos use type: git; for GitHub use type: github with an authorized connection. |
| **Q18.** Version and rollback of templates | • **Answer:** I pin central templates to a protected release tag or commit. Changes pass review and compatibility tests before staged adoption.<br>• **Fact:** A moving main ref exposes all consumers to surprise changes. |
| **Q19.** Conditional template execution | • **Answer:** I use typed boolean parameters with compile-time if to include permitted optional tasks. I use runtime condition for previous-stage success or branch checks.<br>• **Fact:** Compile-time decisions cannot depend on outputs from running scripts. |
| **Q20.** Enforce pipeline standards across the organization | • **Answer:** I use centrally controlled extends templates with mandatory scans. Required template checks on protected connections or resources prevent pipelines that do not extend approved templates.<br>• **Fact:** Checking only optional include templates is insufficient. |

**Cornell summary:** Step templates share commands, job templates share job structure and stage templates share delivery phases.

### Cornell page 5 — Batch 5 (Q21–Q25)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q21.** Normal job versus deployment job | • **Answer:** A normal job handles general build and test steps. A deployment job targets an Azure DevOps environment and records deployment history with lifecycle hooks.<br>• **Fact:** runOnce refers to execution strategy, not one Pod replica. |
| **Q22.** How WIF token exchange works | • **Answer:** Azure DevOps presents a short-lived OIDC assertion to Microsoft Entra. Entra matches Issuer, Subject and Audience on the identity's federated credential before issuing access.<br>• **Fact:** AADSTS70021 often indicates mismatch or missing federated credential. |
| **Q23.** AzureCLI and Helm AKS deployment | • **Answer:** I run AzureCLI@2 with sc-azure-dev-wif, retrieve AKS credentials and use kubelogin if required. I perform Helm upgrade with Dev values, approved image and readiness checks.<br>• **Fact:** Agent tooling, AKS API access and Kubernetes permissions must all work. |
| **Q24.** Protect Production approval | • **Answer:** I configure an independent protected Production environment. Approvals and branch-control checks live outside application-editable YAML.<br>• **Fact:** Do not confuse PR approval with deployment approval. |
| **Q25.** Deployment pipeline troubleshooting layers | • **Answer:** I separate WIF login, Azure RBAC, network/API access, Kubernetes RBAC, Helm and Pod readiness. I use az account, kubectl describe and Helm status to isolate errors before modifying permissions.<br>• **Fact:** WIF success does not prove AKS connectivity or Pod health. |

**Cornell summary:** A normal job handles general build and test steps. A deployment job targets an Azure DevOps environment and records deployment history with lifecycle hooks.

### Cornell page 6 — Batch 6 (Q26–Q30)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q26.** Hosted versus self-hosted agents | • **Answer:** Microsoft-hosted agents start as fresh managed VMs for each job. Self-hosted agents allow network placement and custom tools but require patching and isolation.<br>• **Fact:** Our Dev project currently uses Microsoft-hosted Ubuntu agents. |
| **Q27.** Agent pools, capabilities and demands | • **Answer:** Pools contain agents eligible to run jobs. Self-hosted capabilities describe agent tooling, and demands select matching agents.<br>• **Fact:** Demands do not install required software. |
| **Q28.** Parallel jobs and matrix strategy | • **Answer:** Independent build and test jobs can run concurrently when entitlement and agents allow it. A matrix runs the same job with different configurations, with maxParallel controlling the concurrency ceiling.<br>• **Fact:** maxParallel is not an Azure DevOps license or agent purchase. |
| **Q29.** Caching versus workspace cleaning | • **Answer:** I cache npm download files with Cache@2 and key it by OS and lockfile. I still run npm ci for a reproducible installation and use Pipeline Artifacts for build outputs.<br>• **Fact:** Cache is disposable acceleration, not a trusted artifact. |
| **Q30.** Troubleshoot queued or failed agent jobs | • **Answer:** I check whether the run is waiting for parallel capacity or a matching online agent. For task failures I check installed tools, PATH, disk, permissions and connectivity.<br>• **Fact:** A self-hosted agent in a VNet is not equivalent to a Microsoft-hosted job. |

**Cornell summary:** Microsoft-hosted agents start as fresh managed VMs for each job. Self-hosted agents allow network placement and custom tools but require patching and isolation.

### Cornell page 7 — Batch 7 (Q31–Q35)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q31.** Least privilege for pipelines | • **Answer:** I restrict who can modify pipeline YAML, use protected variable groups and limit service-connection authorization to approved pipelines.<br>• **Fact:** Do not grant service connections to all pipelines merely for convenience. |
| **Q32.** SonarQube and Sonatype Lifecycle in CI | • **Answer:** I use SonarQube for supported static code analysis and quality gates, and Sonatype Lifecycle for dependency vulnerabilities, license and policy evaluation.<br>• **Fact:** A published failed quality-gate badge isn't necessarily a failing pipeline. |
| **Q33.** Why add Trivy when using Sonatype | • **Answer:** Trivy can check the built container image and installed OS packages. I verify whether the organization's Sonatype Lifecycle has licensed and enabled container-image scanning before duplicating controls.<br>• **Fact:** Our chosen planned combination is SonarQube, Sonatype Lifecycle SCA and Trivy. |
| **Q34.** GitHub branch protection and gated deployment | • **Answer:** I require PR checks and reviews for main. Deployment stages require successful upstream validation from main and target protected environments.<br>• **Fact:** The YAML pr keyword doesn't itself block merges. |
| **Q35.** Scanner reports failed but pipeline succeeds | • **Answer:** I verify whether the scanner exits nonzero on rejected policy and whether continueOnError masks failure. I check stage dependencies, branch conditions and protected resource checks.<br>• **Fact:** Displaying results is not equivalent to enforcing a gate. |

**Cornell summary:** I restrict who can modify pipeline YAML, use protected variable groups and limit service-connection authorization to approved pipelines.

### Cornell page 8 — Batch 8 (Q36–Q40)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q36.** Build succeeds but Deploy is skipped | • **Answer:** I inspect dependsOn, conditions, branch values and previous stage results. I also distinguish awaiting approval from an actually skipped stage.<br>• **Fact:** PR refs are not the same as refs/heads/main. |
| **Q37.** Immutable image promotion | • **Answer:** I build and validate one image and record its ACR SHA256 manifest digest. Dev and Production reference the same digest without rebuilding or relying only on tags.<br>• **Fact:** Charts must support digest-based image references. |
| **Q38.** Concurrent deployments and exclusive lock | • **Answer:** I configure an Exclusive lock check on the Dev Azure DevOps environment.<br>• **Fact:** Setting lockBehavior alone does not enable locking. |
| **Q39.** Helm 3 rollback and troubleshooting | • **Answer:** I inspect Kubernetes events for ImagePullBackOff and readiness errors, then logs for startup failures. Helm 3 --atomic --wait --timeout attempts automatic rollback on a failed upgrade.<br>• **Fact:** Helm 4 uses the version-appropriate rollback-on-failure option. |
| **Q40.** 100-application enterprise CI/CD design | • **Answer:** I publish versioned secure templates with approved build, testing, scanners and deployment conventions. App teams supply typed inputs while platform owners manage protected connections and mandatory gates.<br>• **Fact:** Governance must be enforceable and operationally maintainable. |

**Cornell summary:** I inspect dependsOn, conditions, branch values and previous stage results. I also distinguish awaiting approval from an actually skipped stage.

### Cornell page 9 — Original strict mock interview — all 15 scored scenarios

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M1.** End-to-end GitHub FastAPI-to-AKS CI/CD | • **Answer:** I connect GitHub to Azure DevOps and protect PR validation with required checks.<br>• **Fact:** State the enforcing control and verify the result. |
| **M2.** SecurityScan fails but deployment continues | • **Answer:** I first confirm Sonatype reports a nonzero CI task result for a blocked policy rather than only a warning.<br>• **Fact:** `dependsOn: [Build, SecurityScan]` |
| **M3.** WIF AADSTS70021 mismatched federation | • **Answer:** AADSTS70021 indicates the presented OIDC assertion does not match a federated credential in Microsoft Entra ID.<br>• **Fact:** `Issuer &#124; Subject &#124; Audience` |
| **M4.** Promote Dev image to Production without rebuild | • **Answer:** I reject rebuilding because even the same source can produce different image contents. I record the ACR digest after validating the image and deploy that exact digest in Dev and Production.<br>• **Fact:** `acrdevsecopsdevci.azurecr.io/releaseguard-backend@sha256:&lt;approved-digest&gt;` |
| **M5.** Two simultaneous DeployDev Helm releases | • **Answer:** I configure an Exclusive lock check on the Dev Azure DevOps environment so only one protected deployment uses the release at a time.<br>• **Fact:** `Pipelines → Environments → dev → Approvals and checks → Exclusive lock` |

**Cornell summary:** I connect GitHub to Azure DevOps and protect PR validation with required checks.

### Cornell page 10 — Original strict mock interview — all 15 scored scenarios

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M6.** Publish frontend dist Pipeline Artifact or push ACR image | • **Answer:** Pipeline Artifacts share files such as dist or deployment metadata across pipeline stages; ACR stores deployable container images.<br>• **Fact:** `- publish: app/frontend/dist` |
| **M7.** Pass Build image tag to DeployDev | • **Answer:** Build.BuildId is predefined and available in both stages, so a predictable BuildId-only tag need not use outputs.<br>• **Fact:** `echo '##vso[task.setvariable variable=imageTag;isOutput=true]release-120'` |
| **M8.** New pipeline not authorized to use sc-azure-dev-wif | • **Answer:** The new pipeline is missing permission to use the existing protected service connection, even though another pipeline has access.<br>• **Fact:** State the enforcing control and verify the result. |
| **M9.** Improve 20-minute frontend CI without losing security | • **Answer:** I first profile slow steps and cache npm downloads using Cache@2 keyed on OS and lockfile. I continue running npm ci for reproducibility and optimize Docker build layers and permitted external cache.<br>• **Fact:** `Cache@2 → npm ci → lint/test → Vite build → Docker → Trivy → push` |
| **M10.** Helm failed rollout while previous release healthy | • **Answer:** I inspect Pods, Kubernetes events and application logs to distinguish image-pull, readiness and crash problems.<br>• **Fact:** `helm upgrade --install releaseguard-backend ./helm/releaseguard-backend --atomic --wait --timeout 5m` |

**Cornell summary:** Pipeline Artifacts share files such as dist or deployment metadata across pipeline stages; ACR stores deployable container images.

### Cornell page 11 — Original strict mock interview — all 15 scored scenarios

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M11.** Parameters, variable groups and API tokens | • **Answer:** I use typed YAML parameters for app name, Dockerfile path and environment, but not sensitive API tokens.<br>• **Fact:** `env:` |
| **M12.** GitHub YAML pr trigger does not block failed merges | • **Answer:** The YAML pr trigger starts validation but does not enforce the merge policy. I require Azure Pipelines CI status checks and reviewers through GitHub branch rules, with restricted direct pushes or bypass.<br>• **Fact:** `pr:` |
| **M13.** Central templates for 50 development teams | • **Answer:** I build reviewed templates for standardized builds, tests, SonarQube, Sonatype and Trivy scans. Teams pass safe parameters while pinning protected template versions.<br>• **Fact:** `extends:` |
| **M14.** Frontend commit does not trigger CI | • **Answer:** The trigger path filters list backend and pipelines but omit app/frontend. I add app/frontend/ and verify that the main branch filter remains correct.<br>• **Fact:** `paths:` |
| **M15.** WIF succeeds; Helm context deadline exceeded | • **Answer:** I treat context deadline exceeded as a timeout symptom and examine helm status/history, Kubernetes Pod statuses, events, readiness probes and logs.<br>• **Fact:** `kubectl get pods -n &lt;namespace&gt;` |

**Cornell summary:** I use typed YAML parameters for app name, Dockerfile path and environment, but not sensitive API tokens. The YAML pr trigger starts validation but does not enforce the merge policy.

### Cornell page 12 — Five-question focused retest — all questions

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **R1.** Exclusive lock and runLatest versus sequential | • **Answer:** I configure the Dev environment Exclusive lock check and set stage lockBehavior: runLatest.<br>• **Fact:** State the enforcing control and verify the result. |
| **R2.** Helm 3 automatic rollback and root cause | • **Answer:** I use kubectl get pods and describe pod for image-pull/readiness status and events; I inspect logs for app startup.<br>• **Fact:** State the enforcing control and verify the result. |
| **R3.** Service connection pipeline authorization | • **Answer:** The new pipeline is unauthorized to use sc-azure-dev-wif. I authorize that specific pipeline under Service connections &gt; Pipeline permissions rather than allowing all pipelines.<br>• **Fact:** State the enforcing control and verify the result. |
| **R4.** Predictable versus dynamic output variable | • **Answer:** A predictable release-$(Build.BuildId) can be reconstructed in the same pipeline run. A dynamically generated tag must be set using a named producer step and task.setvariable with isOutput=true.<br>• **Fact:** `echo "##vso[task.setvariable variable=imageTag;isOutput=true]$IMAGETAG"` |
| **R5.** Enterprise mandatory security enforcement | • **Answer:** I use a centrally owned extends template with mandatory SonarQube, Sonatype Lifecycle and Trivy gates. I enforce its usage through Required template checks on the relevant protected Azure DevOps resources.<br>• **Fact:** State the enforcing control and verify the result. |

**Cornell summary:** I configure the Dev environment Exclusive lock check and set stage lockBehavior: runLatest.

### Cornell page 13 — Final two-question drill

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **D1.** Helm 3 timeout diagnosis, automatic rollback and recovery verification | • **Answer:** I check Pod status and events with kubectl get/describe, then application logs for startup failures. I run Helm 3 with --atomic --wait --timeout 5m and confirm the prior revision via helm history/status.<br>• **Fact:** `kubectl get pods -n &lt;namespace&gt;` |
| **D2.** Runtime date + BuildId tag using stageDependencies | • **Answer:** I compute the unique tag in Build once and publish it with task.setvariable isOutput=true in a named step.<br>• **Fact:** `- bash: &#124;` |

**Cornell summary:** I check Pod status and events with kubectl get/describe, then application logs for startup failures.

### Cornell page 14 — Additional Azure DevOps and enterprise CI/CD interview questions

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **E1.** GitHub versus Azure Repos PR validation | • **Answer:** For GitHub source, YAML pr triggers initiate PR builds, and GitHub branch protection requires their success.<br>• **Fact:** State the enforcing control and verify the result. |
| **E2.** Path filter glob patterns and case | • **Answer:** I check that trigger filters match both the correct branch and the changed file paths. I use a nested path pattern like app/frontend/ when needed and check case sensitivity.<br>• **Fact:** State the enforcing control and verify the result. |
| **E3.** Pipeline-completion triggers between separate CI and CD | • **Answer:** I use resources.pipelines to start CD when an approved source pipeline completes. CD consumes a specific run's metadata and immutable ACR digest, not a mutable latest tag.<br>• **Fact:** State the enforcing control and verify the result. |
| **E4.** Runtime execution outputs across jobs | • **Answer:** For jobs in the same stage, I map outputs with dependencies.Job.outputs['Step.variable']. I use named steps and isOutput=true and make the consumer depend on the producer.<br>• **Fact:** State the enforcing control and verify the result. |
| **E5.** Secret outputs and protected variables | • **Answer:** I minimize passing secrets as pipeline output variables. I prefer an authorized secret variable group or Key Vault and map the secret only to the consuming task's environment.<br>• **Fact:** State the enforcing control and verify the result. |

**Cornell summary:** For GitHub source, YAML pr triggers initiate PR builds, and GitHub branch protection requires their success.

### Cornell page 15 — Additional Azure DevOps and enterprise CI/CD interview questions

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **E6.** Azure Key Vault versus Sealed Secrets | • **Answer:** Key Vault can supply pipeline secrets through approved integrations and permissions.<br>• **Fact:** State the enforcing control and verify the result. |
| **E7.** SonarQube gate failure still green | • **Answer:** I verify scanner extension compatibility and whether the task actually enforces a rejected quality gate. I inspect task result and any continueOnError.<br>• **Fact:** State the enforcing control and verify the result. |
| **E8.** Sonatype Lifecycle policy enforcement | • **Answer:** I configure the organization-approved Lifecycle application ID, evaluation stage and policy actions. I ensure a blocking violation causes a nonzero CI task status.<br>• **Fact:** State the enforcing control and verify the result. |
| **E9.** Trivy scan severity and failure behavior | • **Answer:** I scan the built image using an approved pinned Trivy version and set a failing exit code for policy-defined severities.<br>• **Fact:** State the enforcing control and verify the result. |
| **E10.** Docker build and Vite npm build distinction | • **Answer:** npm ci installs pinned frontend dependencies, npm run build generates Vite static assets, and docker build creates an OCI image.<br>• **Fact:** State the enforcing control and verify the result. |

**Cornell summary:** Key Vault can supply pipeline secrets through approved integrations and permissions.

### Cornell page 16 — Additional Azure DevOps and enterprise CI/CD interview questions

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **E11.** Agent private network access to AKS | • **Answer:** WIF gives Azure identity, not a private network route. For a private API, I use a suitably connected self-hosted or managed pool.<br>• **Fact:** State the enforcing control and verify the result. |
| **E12.** ACL/RBAC for ACR push versus AKS pull | • **Answer:** The pipeline build identity needs suitable ACR push authorization. AKS node/kubelet identity separately needs registry pull permission, and the reference must exist.<br>• **Fact:** State the enforcing control and verify the result. |
| **E13.** Container image digest and reproducibility | • **Answer:** I record the image's registry digest, source commit and scan results. Dev and Production consume that digest, not a rebuilt artifact.<br>• **Fact:** State the enforcing control and verify the result. |
| **E14.** Multiple Helm releases and cross-pipeline locking | • **Answer:** I ensure all pipelines sharing the same environment's Helm release pass through the protected environment lock.<br>• **Fact:** State the enforcing control and verify the result. |
| **E15.** Helm upgrade readiness, probes and failed rollout | • **Answer:** I use kubectl describe to inspect readiness errors and Pod events and logs for startup failures. Helm --wait and timeout define deployment waiting, while --atomic in Helm 3 controls automatic rollback.<br>• **Fact:** State the enforcing control and verify the result. |

**Cornell summary:** WIF gives Azure identity, not a private network route. For a private API, I use a suitably connected self-hosted or managed pool.

### Cornell page 17 — Additional Azure DevOps and enterprise CI/CD interview questions

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **E16.** Manual Helm rollback constraints | • **Answer:** I inspect helm history and select a known healthy revision for helm rollback. I check Kubernetes rollout and application smoke tests after executing it.<br>• **Fact:** State the enforcing control and verify the result. |
| **E17.** Agent demands and stalled queue | • **Answer:** I check organization parallel-job entitlement, pool authorization, online agents and demands/capabilities matches.<br>• **Fact:** State the enforcing control and verify the result. |
| **E18.** Cache npm safely | • **Answer:** I use Cache@2 to cache npm's download directory based on OS and lockfile and still execute npm ci. A cache miss must not alter correctness.<br>• **Fact:** State the enforcing control and verify the result. |
| **E19.** Parallel matrix testing and promotion gating | • **Answer:** I run independent lint, test and SCA checks in parallel where it shortens the critical path.<br>• **Fact:** State the enforcing control and verify the result. |
| **E20.** Template release governance | • **Answer:** I pin central templates to protected tags or SHAs and validate changes with representative application pipelines.<br>• **Fact:** State the enforcing control and verify the result. |

**Cornell summary:** I inspect helm history and select a known healthy revision for helm rollback. I check Kubernetes rollout and application smoke tests after executing it.

### Cornell page 18 — Additional Azure DevOps and enterprise CI/CD interview questions

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **E21.** Required template checks boundary | • **Answer:** I combine a central extends template with Required template checks on protected service connections or other supported resources.<br>• **Fact:** State the enforcing control and verify the result. |
| **E22.** Conditions to run diagnostic cleanup | • **Answer:** I may use always() for safe cleanup and diagnostics after failures but never for regular deployments that must require successful security checks.<br>• **Fact:** State the enforcing control and verify the result. |
| **E23.** Deployment job strategy versus Kubernetes rolling update | • **Answer:** Azure DevOps deployment runOnce/rolling/canary strategies govern pipeline execution behavior. Kubernetes Deployment rolling-update surge/readiness settings govern Pod replacement.<br>• **Fact:** State the enforcing control and verify the result. |
| **E24.** Validate AKS application after Helm deploy | • **Answer:** I run helm status, kubectl rollout status and a smoke test to a relevant approved endpoint. I confirm the deployed digest and ensure readiness is meaningful.<br>• **Fact:** State the enforcing control and verify the result. |
| **E25.** Terraform validation and plan in pipeline | • **Answer:** I separate terraform fmt/validate/plan from authorized apply, saving the reviewed plan when appropriate. WIF authenticates, while the backend state key selects the environment state.<br>• **Fact:** State the enforcing control and verify the result. |

**Cornell summary:** I combine a central extends template with Required template checks on protected service connections or other supported resources.

### Cornell page 19 — Additional Azure DevOps and enterprise CI/CD interview questions

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **E26.** Secure untrusted pull requests | • **Answer:** I avoid exposing protected service connections, secrets and privileged self-hosted agents to untrusted PR code.<br>• **Fact:** State the enforcing control and verify the result. |
| **E27.** Incident response to failed production release | • **Answer:** I preserve the last known-good image digest and release metadata.<br>• **Fact:** State the enforcing control and verify the result. |
| **E28.** Enterprise pipeline exception management | • **Answer:** I document and review exceptions to standard gates with an accountable owner and limited scope. I avoid allowing app teams to disable mandatory security tasks through boolean parameters.<br>• **Fact:** State the enforcing control and verify the result. |
| **E29.** Secrets in command arguments and logs | • **Answer:** I don't echo secret variable values or place them in plain YAML parameters. I map secrets through env for only the task needing access and protect the pipeline's permissions.<br>• **Fact:** `stages:` |

**Cornell summary:** I avoid exposing protected service connections, secrets and privileged self-hosted agents to untrusted PR code.

## Last-minute Cornell recall

- **Cause:** Name the failing layer, not only the symptom.
- **Control:** State the precise YAML, IAM, Terraform, Docker, Helm or Kubernetes mechanism that enforces the fix.
- **Proof:** Give one command or observable result that confirms success.
- **ReleaseGuard:** Distinguish current Dev implementation from proposed Production and platform governance.

**Coverage:** 91 original question/scenario cues retained (Q: 40, M: 15, R: 5, D: 2, E: 29). The former long prose and large example blocks were deliberately replaced with concise Cornell notes. GitHub PR diff preserves the original for reference.
