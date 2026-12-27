# Azure DevOps YAML CI/CD — Complete Interview Revision Guide

**Lead DevOps Engineer | Enterprise DevSecOps Azure AKS | December 2026**

**Scope:** 40 original topic questions, 15 mock interview questions, 5 focused retests, 2 final drills and additional enterprise questions. Short interview-ready answers, corrected mistakes, minimal reference code. **Monitoring, Observability and SRE intentionally excluded.** Production is a planned environment, not a claim of implementation.

**Project context:** GitHub `ambhoj10/enterprise-devsecops-azure-aks`; FastAPI Python backend; Node.js/Vite frontend compiled to static Nginx assets; Azure DevOps WIF `sc-azure-dev-wif`; Dev AKS `aks-devsecops-dev-ci` in `rg-devsecops-dev-ci`; ACR `acrdevsecopsdevci.azurecr.io`; Helm charts; application runtime secrets protected through Sealed Secrets. SonarQube + Sonatype Lifecycle SCA + Trivy is the proposed hardened security workflow, not necessarily fully implemented.

**Study method:** Read the spoken answer aloud, then the why/how; practice the minimal examples near the end. The original mock scored **108.5/150**, focused retest **35/50**, final drill **14/20**. Prioritize Helm timeout diagnosis and output-variable syntax.

## A. Original eight batches — Q1–Q40

## Batch 1 (Q1–Q5)

### Q1. Explain end-to-end FastAPI CI/CD on AKS
**Spoken answer:** I connect GitHub to Azure Pipelines with protected PR validation. CI installs Python dependencies, runs pytest, SonarQube and Sonatype Lifecycle, builds a Docker image, scans with Trivy and pushes it to ACR. CD uses the Dev WIF service connection, Helm and rollout checks to deploy the approved image digest.

**Why/how:** Do not describe the Python backend as Node.js. Separate PR validation from main-branch Dev deployments.

### Q2. Stage, job, step and task differences
**Spoken answer:** A stage represents a major phase, like Build or Deploy. A job groups steps on an agent, and steps can be scripts or predefined tasks. I use dependencies and conditions to enforce release ordering.

**Why/how:** Deployment jobs additionally record environment deployment history.

### Q3. Authenticate Azure DevOps to Azure securely
**Spoken answer:** I use an Azure Resource Manager connection based on Workload Identity Federation. Azure DevOps exchanges a short-lived OIDC token through Microsoft Entra instead of storing a client secret. I restrict the pipeline permission and assign only necessary Azure RBAC roles.

**Why/how:** WIF authentication, Azure RBAC authorization and API network reachability are distinct.

### Q4. Multi-environment Dev and Production
**Spoken answer:** I build and scan once and deploy the same immutable digest across environments. Dev and Production have separate service connections, values and deployment permissions. Production uses independently controlled approvals and checks.

**Why/how:** Production is a proposed design for this project, not an already deployed environment.

### Q5. Reusable YAML pipelines
**Spoken answer:** I maintain standard step, job and stage templates in a shared repository. Teams pass typed parameters for app name, Dockerfile and environment. Platform owners version and validate the template changes before reuse.

**Why/how:** Use extends plus Required template checks for mandatory enforcement.
## Batch 2 (Q6–Q10)

### Q6. Types of triggers in Azure Pipelines
**Spoken answer:** I use push CI, PR validation, schedule and pipeline-completion triggers. Branch and path filters determine when the runs start. With GitHub, YAML pr works, but Azure Repos Git PR validation is configured through branch policies.

**Why/how:** Triggering a PR check doesn't enforce merging restrictions.

### Q7. GitHub PR validation enforcement
**Spoken answer:** I connect GitHub to Azure Pipelines and run test and scan validation on pull requests. GitHub rulesets require successful Azure Pipelines status checks and reviewers before allowing merge. I also restrict direct pushes and separate deployment from PR validation.

**Why/how:** Enforce status checks in GitHub, not just YAML.

### Q8. dependsOn versus condition
**Spoken answer:** dependsOn defines the graph of stage and job prerequisites. condition evaluates whether a stage or job should run. I use succeeded() and an explicit main-branch condition for release stages.

**Why/how:** A custom condition can inadvertently bypass the default success requirement.

### Q9. Pipeline Artifacts versus ACR images
**Spoken answer:** Pipeline Artifacts store build files or release metadata for later jobs. ACR stores container images pulled by AKS. For our Nginx-served Vite frontend, separate dist artifact publication is optional because the deployed image contains the built assets.

**Why/how:** Publishing and downloading Pipeline Artifacts are separate actions.

### Q10. Manual approvals and environments
**Spoken answer:** I associate deployment jobs with Dev or Production environments. Resource owners configure approvals, branch checks and authorization outside YAML. Production approval doesn't replace successful CI or trusted image provenance.

**Why/how:** An environment: reference alone does not create an approval check.
## Batch 3 (Q11–Q15)

### Q11. Variable scopes
**Spoken answer:** I use pipeline-scope variables for shared configuration, stage-scope for per-environment values and job-scope for task-local needs. Narrower-scoped definitions generally override a wider-scope name. Protected secrets stay out of ordinary YAML.

**Why/how:** Macro syntax uses $(variableName).

### Q12. Parameters versus variables versus variable groups
**Spoken answer:** Parameters are typed compile-time template inputs and must not contain secrets. Variables support runtime configuration and output values. Variable groups centralize approved common settings and protected secrets across pipelines.

**Why/how:** Use parameters for app and Dockerfile path, not API credentials.

### Q13. Compile-time versus runtime expressions
**Spoken answer:** Template syntax evaluates before execution, runtime expressions evaluate during a run, and macros expand before tasks. I use template expressions for conditional YAML insertion and runtime expressions for dependency outputs. I cannot access values generated by later tasks at template expansion time.

**Why/how:** Remember ${{ }}, $[ ] and $( ) as separate evaluation forms.

### Q14. Protect CI/CD secrets
**Spoken answer:** I use WIF instead of Azure passwords and protected variable groups or Key Vault for other credentials. I authorize only necessary pipelines and map secrets into task environment variables when required. I never commit plaintext secrets or pass them through YAML parameters.

**Why/how:** Kubernetes Sealed Secrets protect application runtime credentials separately.

### Q15. Output variables between stages
**Spoken answer:** I create a named producer step with task.setvariable and isOutput=true. A consumer job in a later stage maps the value using stageDependencies. For the predefined Build.BuildId I don't need an output variable, but for a script-generated date-based tag I do.

**Why/how:** Memorize stageDependencies.Build.BuildImage.outputs['SetTag.imageTag'].
## Batch 4 (Q16–Q20)

### Q16. Step, job, stage and extends templates
**Spoken answer:** Step templates share commands, job templates share job structure and stage templates share delivery phases. Extends templates define a central pipeline contract. I use typed parameters without allowing applications to remove mandatory scans.

**Why/how:** Extends is stronger when coupled to Required template checks.

### Q17. Central repository for templates
**Spoken answer:** I put approved templates into a separate platform-controlled repository. Azure Pipelines references it as a repository resource and uses an alias. Teams pin a version and pass app-specific parameters.

**Why/how:** For Azure Repos use type: git; for GitHub use type: github with an authorized connection.

### Q18. Version and rollback of templates
**Spoken answer:** I pin central templates to a protected release tag or commit. Changes pass review and compatibility tests before staged adoption. If the template causes failures, applications can revert to a previous approved version.

**Why/how:** A moving main ref exposes all consumers to surprise changes.

### Q19. Conditional template execution
**Spoken answer:** I use typed boolean parameters with compile-time if to include permitted optional tasks. I use runtime condition for previous-stage success or branch checks. I prevent application teams from switching off mandatory security controls.

**Why/how:** Compile-time decisions cannot depend on outputs from running scripts.

### Q20. Enforce pipeline standards across the organization
**Spoken answer:** I use centrally controlled extends templates with mandatory scans. Required template checks on protected connections or resources prevent pipelines that do not extend approved templates. GitHub rules and restricted connections prevent alternate bypass paths.

**Why/how:** Checking only optional include templates is insufficient.
## Batch 5 (Q21–Q25)

### Q21. Normal job versus deployment job
**Spoken answer:** A normal job handles general build and test steps. A deployment job targets an Azure DevOps environment and records deployment history with lifecycle hooks. I use deployment jobs for AKS release governance.

**Why/how:** runOnce refers to execution strategy, not one Pod replica.

### Q22. How WIF token exchange works
**Spoken answer:** Azure DevOps presents a short-lived OIDC assertion to Microsoft Entra. Entra matches Issuer, Subject and Audience on the identity's federated credential before issuing access. I use distinct identities and least-privilege permissions per environment.

**Why/how:** AADSTS70021 often indicates mismatch or missing federated credential.

### Q23. AzureCLI and Helm AKS deployment
**Spoken answer:** I run AzureCLI@2 with sc-azure-dev-wif, retrieve AKS credentials and use kubelogin if required. I perform Helm upgrade with Dev values, approved image and readiness checks. I verify the Kubernetes rollout and application endpoint.

**Why/how:** Agent tooling, AKS API access and Kubernetes permissions must all work.

### Q24. Protect Production approval
**Spoken answer:** I configure an independent protected Production environment. Approvals and branch-control checks live outside application-editable YAML. I use a Production-specific service connection and ensure validated immutable image promotion.

**Why/how:** Do not confuse PR approval with deployment approval.

### Q25. Deployment pipeline troubleshooting layers
**Spoken answer:** I separate WIF login, Azure RBAC, network/API access, Kubernetes RBAC, Helm and Pod readiness. I use az account, kubectl describe and Helm status to isolate errors before modifying permissions. If availability is threatened I restore and validate the last healthy revision.

**Why/how:** WIF success does not prove AKS connectivity or Pod health.
## Batch 6 (Q26–Q30)

### Q26. Hosted versus self-hosted agents
**Spoken answer:** Microsoft-hosted agents start as fresh managed VMs for each job. Self-hosted agents allow network placement and custom tools but require patching and isolation. I select network-integrated capacity for a private AKS API rather than assuming WIF provides routing.

**Why/how:** Our Dev project currently uses Microsoft-hosted Ubuntu agents.

### Q27. Agent pools, capabilities and demands
**Spoken answer:** Pools contain agents eligible to run jobs. Self-hosted capabilities describe agent tooling, and demands select matching agents. I diagnose queued jobs by checking online status and requirement matches.

**Why/how:** Demands do not install required software.

### Q28. Parallel jobs and matrix strategy
**Spoken answer:** Independent build and test jobs can run concurrently when entitlement and agents allow it. A matrix runs the same job with different configurations, with maxParallel controlling the concurrency ceiling. Deployments still wait for all mandatory validation gates.

**Why/how:** maxParallel is not an Azure DevOps license or agent purchase.

### Q29. Caching versus workspace cleaning
**Spoken answer:** I cache npm download files with Cache@2 and key it by OS and lockfile. I still run npm ci for a reproducible installation and use Pipeline Artifacts for build outputs. I deliberately clean persistent agent workspaces when necessary.

**Why/how:** Cache is disposable acceleration, not a trusted artifact.

### Q30. Troubleshoot queued or failed agent jobs
**Spoken answer:** I check whether the run is waiting for parallel capacity or a matching online agent. For task failures I check installed tools, PATH, disk, permissions and connectivity. I resolve the underlying failure rather than blindly retrying.

**Why/how:** A self-hosted agent in a VNet is not equivalent to a Microsoft-hosted job.
## Batch 7 (Q31–Q35)

### Q31. Least privilege for pipelines
**Spoken answer:** I restrict who can modify pipeline YAML, use protected variable groups and limit service-connection authorization to approved pipelines. The backing WIF identity receives only its necessary Azure RBAC scope. Production is independently protected and approved.

**Why/how:** Do not grant service connections to all pipelines merely for convenience.

### Q32. SonarQube and Sonatype Lifecycle in CI
**Spoken answer:** I use SonarQube for supported static code analysis and quality gates, and Sonatype Lifecycle for dependency vulnerabilities, license and policy evaluation. I ensure mandatory gate rejections actually fail the CI job. I test a deliberately failing gate before trusting the release controls.

**Why/how:** A published failed quality-gate badge isn't necessarily a failing pipeline.

### Q33. Why add Trivy when using Sonatype
**Spoken answer:** Trivy can check the built container image and installed OS packages. I verify whether the organization's Sonatype Lifecycle has licensed and enabled container-image scanning before duplicating controls. I align gates and exception handling to minimize noisy overlap.

**Why/how:** Our chosen planned combination is SonarQube, Sonatype Lifecycle SCA and Trivy.

### Q34. GitHub branch protection and gated deployment
**Spoken answer:** I require PR checks and reviews for main. Deployment stages require successful upstream validation from main and target protected environments. Required-template checks and narrowly authorized service connections prevent YAML bypass.

**Why/how:** The YAML pr keyword doesn't itself block merges.

### Q35. Scanner reports failed but pipeline succeeds
**Spoken answer:** I verify whether the scanner exits nonzero on rejected policy and whether continueOnError masks failure. I check stage dependencies, branch conditions and protected resource checks. I validate the fix with a test violation that must stop the deployment.

**Why/how:** Displaying results is not equivalent to enforcing a gate.
## Batch 8 (Q36–Q40)

### Q36. Build succeeds but Deploy is skipped
**Spoken answer:** I inspect dependsOn, conditions, branch values and previous stage results. I also distinguish awaiting approval from an actually skipped stage. I fix the specific expression rather than adding always() to deployment.

**Why/how:** PR refs are not the same as refs/heads/main.

### Q37. Immutable image promotion
**Spoken answer:** I build and validate one image and record its ACR SHA256 manifest digest. Dev and Production reference the same digest without rebuilding or relying only on tags. Release metadata links the digest to source commit and validation evidence.

**Why/how:** Charts must support digest-based image references.

### Q38. Concurrent deployments and exclusive lock
**Spoken answer:** I configure an Exclusive lock check on the Dev Azure DevOps environment. For cumulative changes I select runLatest to favor the newest eligible release; sequential processes each eligible run one after another. I set lockBehavior in YAML and enforce the check outside it.

**Why/how:** Setting lockBehavior alone does not enable locking.

### Q39. Helm 3 rollback and troubleshooting
**Spoken answer:** I inspect Kubernetes events for ImagePullBackOff and readiness errors, then logs for startup failures. Helm 3 --atomic --wait --timeout attempts automatic rollback on a failed upgrade. I verify release history, deployed image, rollout and application health, using helm rollback manually if required.

**Why/how:** Helm 4 uses the version-appropriate rollback-on-failure option.

### Q40. 100-application enterprise CI/CD design
**Spoken answer:** I publish versioned secure templates with approved build, testing, scanners and deployment conventions. App teams supply typed inputs while platform owners manage protected connections and mandatory gates. I migrate teams gradually, set exception policies and test shared-template changes.

**Why/how:** Governance must be enforceable and operationally maintainable.

## B. Minimal practical YAML / command references

### Example 1: WIF authentication
```yaml
- task: AzureCLI@2
  inputs:
    azureSubscription: sc-azure-dev-wif
    scriptType: bash
    scriptLocation: inlineScript
    inlineScript: 'az account show --query id -o tsv'
```

### Example 2: CI and GitHub PR triggers
```yaml
trigger:
  branches:
    include: [main]
  paths:
    include: ['app/frontend/**', 'pipelines/**']
pr:
  branches:
    include: [main]
```

### Example 3: Enforce deployment dependencies
```yaml
dependsOn: [Build, SecurityScan]
condition: and(succeeded(), eq(variables['Build.SourceBranch'], 'refs/heads/main'))
```

### Example 4: Cross-stage output producer
```yaml
- bash: |
    IMAGE_TAG="release-$(date +%Y%m%d)-$(Build.BuildId)"
    echo "##vso[task.setvariable variable=imageTag;isOutput=true]$IMAGE_TAG"
  name: SetTag
```

### Example 5: Cross-stage output consumer
```yaml
dependsOn: Build
variables:
  imageTag: $[ stageDependencies.Build.BuildImage.outputs['SetTag.imageTag'] ]
```

### Example 6: External template and version pinning
```yaml
resources:
  repositories:
  - repository: templates
    type: git
    name: Platform/devops-pipeline-templates
    ref: refs/tags/v1.0.0
extends:
  template: pipelines/secure-ci.yml@templates
  parameters:
    applicationName: releaseguard-backend
```

### Example 7: Exclusive lock
```yaml
- stage: DeployDev
  lockBehavior: runLatest
  jobs:
  - deployment: Deploy
    environment: dev
    strategy:
      runOnce:
        deploy:
          steps:
          - bash: echo 'Approved deployment'
```

### Example 8: Helm 3 auto-rollback
```bash
helm upgrade --install releaseguard-backend ./helm/releaseguard-backend \
  -f ./helm/releaseguard-backend/values-aks-dev.yaml \
  --atomic --wait --timeout 5m
```

### Example 9: Helm diagnosis / manual recovery
```bash
kubectl get pods -n <namespace>
kubectl describe pod <pod> -n <namespace>
kubectl logs <pod> -n <namespace> --previous
helm status releaseguard-backend -n <namespace>
helm history releaseguard-backend -n <namespace>
helm rollback releaseguard-backend <healthy-revision> -n <namespace> --wait
```

### Example 10: Trivy fail-enforcing check
```bash
trivy image --severity HIGH,CRITICAL --exit-code 1 <acr-image>:<tag>
```

### Example 11: Cache npm dependencies
```yaml
variables:
  npm_config_cache: $(Pipeline.Workspace)/.npm
steps:
- task: Cache@2
  inputs:
    key: 'npm | "$(Agent.OS)" | app/frontend/package-lock.json'
    path: $(npm_config_cache)
- bash: |
    cd app/frontend
    npm ci
    npm run build
```

## C. Original strict mock interview — all 15 scored scenarios

**Original mock score: 108.5/150 (72.3%).** Corrected answers below are the ideal answers, not verbatim transcripts.

### M1. End-to-end GitHub FastAPI-to-AKS CI/CD
**Spoken answer:** I connect GitHub to Azure DevOps and protect PR validation with required checks. CI installs Python dependencies, runs pytest, SonarQube and Sonatype Lifecycle, builds an image, checks it with Trivy and pushes it to ACR. CD deploys the approved digest through sc-azure-dev-wif and Helm, then verifies AKS readiness.

**Why/how and corrections:** Score 7.5/10. Do not confuse the Python FastAPI backend with Node.js/Vite frontend. Explicitly describe security gates, CD and image digest.

### M2. SecurityScan fails but deployment continues
**Spoken answer:** I first confirm Sonatype reports a nonzero CI task result for a blocked policy rather than only a warning. I inspect continueOnError and any scanner-specific evaluation/failure options. DeployDev must depend on the SecurityScan stage and require succeeded(); I test this with a controlled failing security gate.

**Why/how and corrections:** Score 7/10. Dependency logic cannot block a policy violation if the scanner still exits successfully.

```text
dependsOn: [Build, SecurityScan]
condition: succeeded()
```

### M3. WIF AADSTS70021 mismatched federation
**Spoken answer:** AADSTS70021 indicates the presented OIDC assertion does not match a federated credential in Microsoft Entra ID. I compare issuer, subject and audience in the Azure DevOps WIF connection with the credential on the correct identity. I check project/organization/connection renames or deleted credentials, repair the trust and verify authentication without adding a secret.

**Why/how and corrections:** Score 8.5/10. Correctly identified Issuer-Subject-Audience and possible renames; add exact comparison and identity selection.

```text
Issuer | Subject | Audience
```

### M4. Promote Dev image to Production without rebuild
**Spoken answer:** I reject rebuilding because even the same source can produce different image contents. I record the ACR digest after validating the image and deploy that exact digest in Dev and Production. Production has separately controlled WIF identity, required approval, Helm deployment and readiness verification.

**Why/how and corrections:** Score 8/10. A numeric tag alone is mutable; refer to an immutable SHA256 registry digest.

```text
acrdevsecopsdevci.azurecr.io/releaseguard-backend@sha256:<approved-digest>
```

### M5. Two simultaneous DeployDev Helm releases
**Spoken answer:** I configure an Exclusive lock check on the Dev Azure DevOps environment so only one protected deployment uses the release at a time. I select runLatest for cumulative Dev builds so newer eligible runs can supersede older competing runs. Sequential processes each eligible release in order and can be appropriate for releases needing every revision.

**Why/how and corrections:** Score 5.5/10 originally; improved to 9/10 in retest. Specify external Exclusive lock check AND YAML lockBehavior.

```text
Pipelines → Environments → dev → Approvals and checks → Exclusive lock
lockBehavior: runLatest
```

### M6. Publish frontend dist Pipeline Artifact or push ACR image
**Spoken answer:** Pipeline Artifacts share files such as dist or deployment metadata across pipeline stages; ACR stores deployable container images. In our project, the Vite dist output is packaged into an Nginx image and pushed to ACR. I would deploy that image by digest and publish dist separately only if some other consumer needs it.

**Why/how and corrections:** Score 7/10. Publishing is separate from downloading, and the image is not automatically a Pipeline Artifact.

```text
- publish: app/frontend/dist
  artifact: frontend-dist  # optional
```

### M7. Pass Build image tag to DeployDev
**Spoken answer:** Build.BuildId is predefined and available in both stages, so a predictable BuildId-only tag need not use outputs. For a dynamically generated tag, I emit it from a named Bash step using isOutput=true. DeployDev maps it using stageDependencies and deploys the exact generated image tag.

**Why/how and corrections:** Score 7/10; then 6/10 in focused retest. Explicitly show named producer and stageDependencies path.

```text
echo '##vso[task.setvariable variable=imageTag;isOutput=true]release-120'
imageTag: $[ stageDependencies.Build.BuildImage.outputs['SetTag.imageTag'] ]
```

### M8. New pipeline not authorized to use sc-azure-dev-wif
**Spoken answer:** The new pipeline is missing permission to use the existing protected service connection, even though another pipeline has access. I authorize just that pipeline under Project settings > Service connections > sc-azure-dev-wif > Pipeline permissions. I do not grant all pipelines access and I treat Azure RBAC as a separate limit on resource actions.

**Why/how and corrections:** Score 6/10; retest 7/10. Know the difference among connection access, WIF authentication and RBAC authorization.

### M9. Improve 20-minute frontend CI without losing security
**Spoken answer:** I first profile slow steps and cache npm downloads using Cache@2 keyed on OS and lockfile. I continue running npm ci for reproducibility and optimize Docker build layers and permitted external cache. Independent lint, tests and scans can run in parallel if agent capacity exists; promotion must still await all required gates.

**Why/how and corrections:** Score 8/10. Mention npm cache, multi-stage Docker, agent parallel capacity and gating.

```text
Cache@2 → npm ci → lint/test → Vite build → Docker → Trivy → push
```

### M10. Helm failed rollout while previous release healthy
**Spoken answer:** I inspect Pods, Kubernetes events and application logs to distinguish image-pull, readiness and crash problems. I use Helm 3 --atomic --wait --timeout 5m for automatic rollback on upgrade failure. I verify the restored release using helm status/history, kubectl rollout status and the application endpoint.

**Why/how and corrections:** Score 7/10. Do not invent a configured timeout or call manual helm rollback an automatic flag.

```text
helm upgrade --install releaseguard-backend ./helm/releaseguard-backend --atomic --wait --timeout 5m
```

### M11. Parameters, variable groups and API tokens
**Spoken answer:** I use typed YAML parameters for app name, Dockerfile path and environment, but not sensitive API tokens. Non-sensitive configuration can be variables; secrets are secured in authorized variable groups or Key Vault and mapped only to necessary tasks. AKS runtime secrets are separately managed by Sealed Secrets in our project.

**Why/how and corrections:** Score 8/10. Clarify that the Sealed Secrets controller decrypts inside AKS, not inside Azure Pipelines.

```text
env:
  API_TOKEN: $(externalApiToken)
```

### M12. GitHub YAML pr trigger does not block failed merges
**Spoken answer:** The YAML pr trigger starts validation but does not enforce the merge policy. I require Azure Pipelines CI status checks and reviewers through GitHub branch rules, with restricted direct pushes or bypass. I deploy only successful validated main-branch builds through protected environments.

**Why/how and corrections:** Score 8/10. Configure GitHub Rulesets/Branch Protection as well as YAML triggers.

```text
pr:
  branches:
    include: [main]
```

### M13. Central templates for 50 development teams
**Spoken answer:** I build reviewed templates for standardized builds, tests, SonarQube, Sonatype and Trivy scans. Teams pass safe parameters while pinning protected template versions. I enforce mandatory controls with extends and Required template checks on protected resources; GitHub and service permissions reduce bypass.

**Why/how and corrections:** Score 7/10. Centralized templates alone are optional unless protected-resource checks enforce use.

```text
extends:
  template: pipelines/secure-ci.yml@templates
```

### M14. Frontend commit does not trigger CI
**Spoken answer:** The trigger path filters list backend and pipelines but omit app/frontend. I add app/frontend/** and verify that the main branch filter remains correct. If execution still fails, I inspect trigger UI overrides, GitHub integration, YAML location, case sensitivity and skip-ci directives.

**Why/how and corrections:** Score 8/10. Correct root cause; supply nested path pattern.

```text
paths:
  include:
  - app/frontend/**
  - pipelines/**
```

### M15. WIF succeeds; Helm context deadline exceeded
**Spoken answer:** I treat context deadline exceeded as a timeout symptom and examine helm status/history, Kubernetes Pod statuses, events, readiness probes and logs. If Helm automatic rollback is configured I verify it; otherwise I manually roll back to the last healthy revision. I confirm deployed image and health endpoint, and retry only after root-cause correction.

**Why/how and corrections:** Score 6/10. Add troubleshooting commands and avoid assuming Helm rollback always occurs.

```text
kubectl get pods -n <namespace>
kubectl describe pod <pod> -n <namespace>
kubectl logs <pod> -n <namespace> --previous
```


## D. Five-question focused retest — all questions

**Retest: 35/50.** Most improved: exclusive lock from 5.5 to 9. Priority weak points: Helm troubleshooting and output variable syntax.

### R1. Exclusive lock and runLatest versus sequential
**Spoken answer:** I configure the Dev environment Exclusive lock check and set stage lockBehavior: runLatest. This keeps simultaneous pipelines from modifying the same Helm release and favors the newest eligible cumulative Dev run. Sequential is for processing eligible releases one after another.

**Why/how and corrections:** Score 9/10, up from original 5.5/10. Cite Azure DevOps Environments > dev > Approvals and checks for actual check.

### R2. Helm 3 automatic rollback and root cause
**Spoken answer:** I use kubectl get pods and describe pod for image-pull/readiness status and events; I inspect logs for app startup. Helm 3 upgrade --atomic --wait --timeout 5m attempts rollback after a failed upgrade. I verify helm status, rollout and application health, and use helm rollback only as a manual recovery action.

**Why/how and corrections:** Score 5/10. Original response confused helm rollback (manual) with --atomic (automatic).

### R3. Service connection pipeline authorization
**Spoken answer:** The new pipeline is unauthorized to use sc-azure-dev-wif. I authorize that specific pipeline under Service connections > Pipeline permissions rather than allowing all pipelines. WIF is authentication; pipeline permissions control connection use; Azure RBAC controls Azure resources.

**Why/how and corrections:** Score 7/10. Avoid 'Grant access permission to all pipelines' on sensitive connections.

### R4. Predictable versus dynamic output variable
**Spoken answer:** A predictable release-$(Build.BuildId) can be reconstructed in the same pipeline run. A dynamically generated tag must be set using a named producer step and task.setvariable with isOutput=true. The dependent stage reads stageDependencies to deploy exactly the same pushed image.

**Why/how and corrections:** Score 6/10. Memorize both the producer command and consumer path.

```text
echo "##vso[task.setvariable variable=imageTag;isOutput=true]$IMAGE_TAG"
$[ stageDependencies.Build.BuildImage.outputs['SetTag.imageTag'] ]
```

### R5. Enterprise mandatory security enforcement
**Spoken answer:** I use a centrally owned extends template with mandatory SonarQube, Sonatype Lifecycle and Trivy gates. I enforce its usage through Required template checks on the relevant protected Azure DevOps resources. I add GitHub required checks, restricted service connections and environment approvals.

**Why/how and corrections:** Score 8/10. A protected-resource check only protects use of that resource; review alternate release paths.


## E. Final two-question drill

**Drill: 14/20.** Helm recovery 8/10; dynamic stage output 6/10.

### D1. Helm 3 timeout diagnosis, automatic rollback and recovery verification
**Spoken answer:** I check Pod status and events with kubectl get/describe, then application logs for startup failures. I run Helm 3 with --atomic --wait --timeout 5m and confirm the prior revision via helm history/status. Finally I verify the Kubernetes rollout, deployed image and application health endpoint.

**Why/how and corrections:** Score 8/10. Improved on earlier Helm weak spot. Do not rely on helm status alone.

```text
kubectl get pods -n <namespace>
kubectl describe pod <pod> -n <namespace>
kubectl logs <pod> -n <namespace> --previous
helm upgrade --install releaseguard-backend ./helm/releaseguard-backend --atomic --wait --timeout 5m
helm history releaseguard-backend
kubectl rollout status deployment/releaseguard-backend
```

### D2. Runtime date + BuildId tag using stageDependencies
**Spoken answer:** I compute the unique tag in Build once and publish it with task.setvariable isOutput=true in a named step. DeployDev maps the output from stageDependencies to a local variable and deploys that exact tag. This avoids recalculating a new date or choosing a different image after the CI stage.

**Why/how and corrections:** Score 6/10. This is the highest-priority syntax weak area.

```text
# stage Build / job BuildImage
- bash: |
    IMAGE_TAG="release-$(date +%Y%m%d)-$(Build.BuildId)"
    echo "##vso[task.setvariable variable=imageTag;isOutput=true]$IMAGE_TAG"
  name: SetTag
# stage DeployDev / dependent job variables:
imageTag: $[ stageDependencies.Build.BuildImage.outputs['SetTag.imageTag'] ]
```


## F. Additional Azure DevOps and enterprise CI/CD interview questions

These 29 supplementary questions expand the guide beyond the original interviews, without introducing the excluded monitoring domain.

### E1. GitHub versus Azure Repos PR validation
**Spoken answer:** For GitHub source, YAML pr triggers initiate PR builds, and GitHub branch protection requires their success. Azure Repos Git uses build-validation branch policies for PRs instead of relying on YAML pr triggers. I verify the repository provider before choosing configuration.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E2. Path filter glob patterns and case
**Spoken answer:** I check that trigger filters match both the correct branch and the changed file paths. I use a nested path pattern like app/frontend/** when needed and check case sensitivity. If no run starts I inspect pipeline UI overrides, GitHub integration and skip-ci directives.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E3. Pipeline-completion triggers between separate CI and CD
**Spoken answer:** I use resources.pipelines to start CD when an approved source pipeline completes. CD consumes a specific run's metadata and immutable ACR digest, not a mutable latest tag. I still enforce release branch restrictions, approvals and environment checks.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E4. Runtime execution outputs across jobs
**Spoken answer:** For jobs in the same stage, I map outputs with dependencies.Job.outputs['Step.variable']. I use named steps and isOutput=true and make the consumer depend on the producer. For different stages, the consumer uses stageDependencies.Stage.Job.outputs['Step.variable'].

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E5. Secret outputs and protected variables
**Spoken answer:** I minimize passing secrets as pipeline output variables. I prefer an authorized secret variable group or Key Vault and map the secret only to the consuming task's environment. I avoid echoing credentials and protect pipeline logs and artifacts.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E6. Azure Key Vault versus Sealed Secrets
**Spoken answer:** Key Vault can supply pipeline secrets through approved integrations and permissions. Sealed Secrets protects encrypted Kubernetes manifests that can be kept in Git; its controller decrypts them into Kubernetes Secrets in the cluster. Our application uses Sealed Secrets while Key Vault integration is not yet implemented.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E7. SonarQube gate failure still green
**Spoken answer:** I verify scanner extension compatibility and whether the task actually enforces a rejected quality gate. I inspect task result and any continueOnError. I test a deliberate rejection and ensure downstream deployment depends on successful validation.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E8. Sonatype Lifecycle policy enforcement
**Spoken answer:** I configure the organization-approved Lifecycle application ID, evaluation stage and policy actions. I ensure a blocking violation causes a nonzero CI task status. I verify the installed Azure DevOps extension's actual task schema rather than assuming a task name.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E9. Trivy scan severity and failure behavior
**Spoken answer:** I scan the built image using an approved pinned Trivy version and set a failing exit code for policy-defined severities. I differentiate a vulnerability from inability to update the vulnerability database. I evaluate overlap with enabled Sonatype container scanning.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E10. Docker build and Vite npm build distinction
**Spoken answer:** npm ci installs pinned frontend dependencies, npm run build generates Vite static assets, and docker build creates an OCI image. Our frontend image serves static files from Nginx, while the backend is FastAPI. I ensure the Docker build context contains the expected dist files or build them in a multi-stage Dockerfile.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E11. Agent private network access to AKS
**Spoken answer:** WIF gives Azure identity, not a private network route. For a private API, I use a suitably connected self-hosted or managed pool. For a restricted public API, I investigate authorized IP ranges and the hosted agent's actual egress path.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E12. ACL/RBAC for ACR push versus AKS pull
**Spoken answer:** The pipeline build identity needs suitable ACR push authorization. AKS node/kubelet identity separately needs registry pull permission, and the reference must exist. An ImagePullBackOff after a successful push is not automatically a CI authentication problem.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E13. Container image digest and reproducibility
**Spoken answer:** I record the image's registry digest, source commit and scan results. Dev and Production consume that digest, not a rebuilt artifact. A tag may move while a digest identifies the actual manifest content.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E14. Multiple Helm releases and cross-pipeline locking
**Spoken answer:** I ensure all pipelines sharing the same environment's Helm release pass through the protected environment lock. An Exclusive lock configured for only one pipeline is insufficient if another can deploy independently. I restrict service connections and alternate deployment routes.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E15. Helm upgrade readiness, probes and failed rollout
**Spoken answer:** I use kubectl describe to inspect readiness errors and Pod events and logs for startup failures. Helm --wait and timeout define deployment waiting, while --atomic in Helm 3 controls automatic rollback. I verify the recovered release rather than assuming a successful rollback.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E16. Manual Helm rollback constraints
**Spoken answer:** I inspect helm history and select a known healthy revision for helm rollback. I check Kubernetes rollout and application smoke tests after executing it. I recognize that Helm rollback may not reverse external data migrations or side effects.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E17. Agent demands and stalled queue
**Spoken answer:** I check organization parallel-job entitlement, pool authorization, online agents and demands/capabilities matches. I do not assume a matching agent exists merely because the pool has an online agent. I check agent logs and tool PATH only after scheduling succeeds.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E18. Cache npm safely
**Spoken answer:** I use Cache@2 to cache npm's download directory based on OS and lockfile and still execute npm ci. A cache miss must not alter correctness. I avoid treating cached node_modules as a trusted final build result.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E19. Parallel matrix testing and promotion gating
**Spoken answer:** I run independent lint, test and SCA checks in parallel where it shortens the critical path. The image is promoted only after all mandatory jobs pass, and matrix maxParallel does not grant extra parallel capacity. I prevent a fastest-completing job from prematurely triggering deployment.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E20. Template release governance
**Spoken answer:** I pin central templates to protected tags or SHAs and validate changes with representative application pipelines. I document deprecation and migration steps for consumers. I restrict who can approve or push template releases.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E21. Required template checks boundary
**Spoken answer:** I combine a central extends template with Required template checks on protected service connections or other supported resources. The check does not protect unrelated unguarded resources. I review all possible deployment identities and resource paths for bypass.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E22. Conditions to run diagnostic cleanup
**Spoken answer:** I may use always() for safe cleanup and diagnostics after failures but never for regular deployments that must require successful security checks. I examine the graph and dependency outcomes rather than forcing all tasks to run. I distinguish condition behavior at stage, job and step level.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E23. Deployment job strategy versus Kubernetes rolling update
**Spoken answer:** Azure DevOps deployment runOnce/rolling/canary strategies govern pipeline execution behavior. Kubernetes Deployment rolling-update surge/readiness settings govern Pod replacement. I do not treat them as interchangeable controls.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E24. Validate AKS application after Helm deploy
**Spoken answer:** I run helm status, kubectl rollout status and a smoke test to a relevant approved endpoint. I confirm the deployed digest and ensure readiness is meaningful. I mark the CD release failed if mandatory post-deploy checks fail.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E25. Terraform validation and plan in pipeline
**Spoken answer:** I separate terraform fmt/validate/plan from authorized apply, saving the reviewed plan when appropriate. WIF authenticates, while the backend state key selects the environment state. I never apply a Dev state/plan to Production simply because a service connection authenticates.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E26. Secure untrusted pull requests
**Spoken answer:** I avoid exposing protected service connections, secrets and privileged self-hosted agents to untrusted PR code. I run safe validation separately and only permit privileged deployment from trusted main-branch builds. Required checks and branch protections are configured outside PR-controlled YAML.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E27. Incident response to failed production release
**Spoken answer:** I preserve the last known-good image digest and release metadata. I diagnose the failure in the appropriate layer, choose a rollback or retry based on the evidence and verify readiness and health afterward. I document the fix and improve release checks so the same failure is caught earlier.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E28. Enterprise pipeline exception management
**Spoken answer:** I document and review exceptions to standard gates with an accountable owner and limited scope. I avoid allowing app teams to disable mandatory security tasks through boolean parameters. I regularly validate that protected resources and required checks still cover deployment paths.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.

### E29. Secrets in command arguments and logs
**Spoken answer:** I don't echo secret variable values or place them in plain YAML parameters. I map secrets through env for only the task needing access and protect the pipeline's permissions. I understand that masking reduces accidental exposure but is not proof against malicious code.

**Why/how and corrections:** Apply this scenario to the project's GitHub → Azure DevOps → ACR → AKS workflow; distinguish verified Dev configuration from proposed Production or security-hardening controls.


## G. Critical memory card — practice until fluent

| Area | Exact key idea |
|---|---|
| Helm 3 auto rollback | `helm upgrade --install ... --atomic --wait --timeout 5m` |
| Helm manual rollback | `helm history RELEASE`; `helm rollback RELEASE REVISION --wait` |
| Diagnose image pull | `kubectl get pods`; `kubectl describe pod` (Events) |
| Diagnose crash | `kubectl logs POD --previous` when previous container exists |
| Verify recovery | `helm status`, `kubectl rollout status`, actual image and health endpoint |
| Set dynamic output | `echo "##vso[task.setvariable variable=imageTag;isOutput=true]$IMAGE_TAG"` |
| Cross-stage output | `$[ stageDependencies.Build.BuildImage.outputs['SetTag.imageTag'] ]` |
| Predictable tag | `release-$(Build.BuildId)` is reconstructible inside same run |
| Dev deployment lock | Environment Exclusive lock check + `lockBehavior: runLatest` |
| Protect service connection | Authorize specific pipeline; avoid blanket permissions |
| WIF mismatch | Issuer + Subject + Audience, correct identity |
| Sonatype/quality gate | Failure must yield failing job and block Deploy |
| PR validation | YAML `pr` starts checks; GitHub rules require them |
| Immutable promotion | ACR digest, not only tag; build once, deploy many |

### Complete example: output variable between Build and DeployDev

```yaml
stages:
- stage: Build
  jobs:
  - job: BuildImage
    steps:
    - bash: |
        IMAGE_TAG="release-$(date +%Y%m%d)-$(Build.BuildId)"
        echo "##vso[task.setvariable variable=imageTag;isOutput=true]$IMAGE_TAG"
      name: SetTag

- stage: DeployDev
  dependsOn: Build
  jobs:
  - job: Deploy
    variables:
      imageTag: $[ stageDependencies.Build.BuildImage.outputs['SetTag.imageTag'] ]
    steps:
    - bash: echo "Deploy exact pushed image $(imageTag)"
```

This is a minimal metadata-flow example, not a complete deploy job. A real release must push that tag, capture the digest and use authorized WIF authentication to deploy the exact image.

### Reference documentation

- [Azure Pipelines variables and output variables](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/set-variables-scripts)
- [Azure Pipelines expressions](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/expressions)
- [Azure Pipelines templates](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/templates)
- [Azure Pipelines approvals and checks](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/approvals)
- [Azure Pipelines YAML triggers](https://learn.microsoft.com/en-us/azure/devops/pipelines/yaml-schema/trigger)
- [Helm upgrade](https://helm.sh/docs/helm/helm_upgrade/)
- [Helm rollback](https://helm.sh/docs/helm/helm_rollback/)

**Implementation status note:** Examples are intended for interview revision. They are not evidence that Production, Key Vault integration, or the proposed SonarQube + Sonatype Lifecycle + Trivy hardening has already been deployed.
