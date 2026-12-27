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
