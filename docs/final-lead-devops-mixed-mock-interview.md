# Priority 10 — Final Mixed Lead DevOps Mock Interview Pack

> **30 scenario-based questions across Terraform, Azure DevOps CI/CD, GitHub Enterprise/Actions, Docker, DevSecOps, AKS, Azure identity/networking, Backstage and DORA.** Each includes a scenario, a concise first-person model answer and a precision command/checkpoint. The user has **not attempted this mixed mock**, so **no scores** are assigned.
>
> **Scoring when attempted:** technical accuracy 4 / practical implementation 3 / clarity and Lead judgment 3 = 10 points per question. A 30-question version totals 300; for a shorter final interview, use the first 25 (250 points). Do not claim Production features or enterprise controls are implemented merely because they appear in answers.
>
> **Project baseline:** GitHub + Azure DevOps WIF `sc-azure-dev-wif`, FastAPI/Vite/Nginx/PostgreSQL, ACR `acrdevsecopsdevci`, Dev AKS `aks-devsecops-dev-ci`, Terraform, Helm, public Standard LB → Azure-managed Istio Gateway → HTTPRoutes. Exclude monitoring, observability and SRE topics.

## Part A — 30 strict scenarios with model answers

### M1. Terraform plan changes after approval

**Interviewer scenario:** A Terraform plan was approved yesterday; main changed and someone attempts apply of the old saved plan.

**Spoken answer:** “I would reject an obsolete or untrusted plan. I would ensure apply references the exact approved plan artifact, state lineage and source commit, and regenerate/reapprove if source or state changed. I would restrict apply to one deployment owner.”

**Precision checkpoint:**

```text
terraform plan -out=tfplan; terraform show tfplan
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M2. Azure DevOps WIF AADSTS700213

**Interviewer scenario:** The approved AzureCLI task fails with no matching federated identity.

**Spoken answer:** “I would inspect the real issuer, subject and audience against Entra federated credentials and determine whether the service connection or identity changed. Then I would verify Azure RBAC as a separate step. I would not fall back to a long-lived secret.”

**Precision checkpoint:**

```text
az account show -o json
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M3. Developers remove Sonatype from CI

**Interviewer scenario:** After editing YAML, an application team successfully publishes an unscanned image to ACR.

**Spoken answer:** “I would enforce an approved extends template and Required template check on protected publishing resources, plus GitHub required checks for YAML changes. I would restrict which pipelines can use the WIF connection and prove a negative test blocks publication.”

**Precision checkpoint:**

```text
extends: {template: templates/secure-container-ci.yml@platform}
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M4. Trivy finds a critical vulnerability after image build

**Interviewer scenario:** Docker image is built but vulnerability policy fails before push.

**Spoken answer:** “I would fail the CI job using Trivy exit code 1, investigate the affected package, patch or replace it, then rebuild and rescan the exact artifact. I would allow only risk-owner approved, time-bound exceptions.”

**Precision checkpoint:**

```text
trivy image --severity HIGH,CRITICAL --exit-code 1 <image>
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M5. FastAPI container gets OOMKilled

**Interviewer scenario:** A backend Pod requests 256Mi and has 512Mi limit; process exits with 137.

**Spoken answer:** “I would confirm terminated.reason OOMKilled and inspect actual memory consumption and application behavior. I would fix memory usage or adjust requests/limits based on evidence, not blindly raise every Pod's limit.”

**Precision checkpoint:**

```text
kubectl describe pod <pod> -n <ns>
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M6. Pending Pod cannot schedule despite Cluster Autoscaler

**Interviewer scenario:** New Pod requests 4 CPUs, but every possible node type provides 2 vCPU.

**Spoken answer:** “I would check Events and allocatable node resources; adding more undersized nodes cannot make this Pod schedulable. I would right-size the Pod or update the approved node pool architecture through Terraform.”

**Precision checkpoint:**

```text
kubectl describe pod <pod> -n <ns>
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M7. AKS Gateway returns 503

**Interviewer scenario:** Gateway is reachable but FastAPI endpoint responds 503.

**Spoken answer:** “I would check HTTPRoute backendRefs, Service name and port, and EndpointSlices. I would verify selectors match Pod labels and backend Pods are ready before blaming the public load balancer.”

**Precision checkpoint:**

```text
kubectl get gateway,httproute,svc,endpointslices -A
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M8. Backend Service selector mismatch

**Interviewer scenario:** Service uses app: backend but Pods use app: releaseguard-backend.

**Spoken answer:** “I would confirm the Service's EndpointSlice is empty, then fix the selector through the Helm chart to match Pod labels. I would verify the route and service after rollout.”

**Precision checkpoint:**

```text
kubectl get pods --show-labels -n <ns>; kubectl get endpointslices -n <ns>
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M9. HTTPRoute points at wrong port

**Interviewer scenario:** HTTPRoute points to orders-api:8080; actual Service is releaseguard-backend:8000.

**Spoken answer:** “I would inspect HTTPRoute conditions and Service ports, update backendRefs to the existing Service/port and retest /api. I would keep service names and route configuration versioned in Helm.”

**Precision checkpoint:**

```text
kubectl describe httproute <name> -n <ns>
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M10. Node upgrade fails due to PDB

**Interviewer scenario:** Three Pods with PDB minAvailable 2; only two ready before drain.

**Spoken answer:** “I would preserve the PDB and investigate readiness before permitting node eviction. I would validate AKS surge node capacity, increase healthy replicas as appropriate and retry the supported upgrade path.”

**Precision checkpoint:**

```text
kubectl get pdb -n <ns>; kubectl describe pod <pod> -n <ns>
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M11. Two Helm deployments conflict

**Interviewer scenario:** Two pipeline runs mutate the same Helm release and one reports another operation in progress.

**Spoken answer:** “I would enforce one authorized writer and per-release concurrency controls, preserving an active Helm upgrade until it resolves. I would use helm status/history to recover safely and prevent older candidate versions from overwriting newer releases.”

**Precision checkpoint:**

```text
helm status <release> -n <ns>; helm history <release> -n <ns>
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M12. Dev and Production image digests mismatch

**Interviewer scenario:** Both environments rebuilt the same Git commit but base tags changed.

**Spoken answer:** “I would build, scan and push the image once, record the ACR manifest digest and deploy the identical digest in Dev and Production. I would verify the Deployment spec and Pod image identity against approved release metadata.”

**Precision checkpoint:**

```text
kubectl get deployment <deploy> -n <ns> -o jsonpath='{.spec.template.spec.containers[*].image}'
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M13. GitHub Actions workflow lacks required write permission

**Interviewer scenario:** GitHub Release creation fails with Resource not accessible by integration.

**Spoken answer:** “I would grant contents:write only to the authorized release job and restrict it to approved branches and protected environment approval. I would never grant write-all as a quick fix.”

**Precision checkpoint:**

```text
permissions: {contents: write}
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M14. GitHub Actions required check remains Pending

**Interviewer scenario:** Backend test workflow has paths filter and a docs-only PR leaves branch protection Pending.

**Spoken answer:** “I would run the workflow for all PRs, use conditional expensive jobs and an always-running final required status that validates required test outcomes. I would test both docs-only and backend changes.”

**Precision checkpoint:**

```text
required-gate: if: always()
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M15. Untrusted PR uses private AKS-connected self-hosted runner

**Interviewer scenario:** A forked PR script attempts access to internal services.

**Spoken answer:** “I would contain and rebuild the runner and inspect any exposed credentials. I would run untrusted PR validation on isolated GitHub-hosted or disposable unprivileged runners, keeping privileged AKS network access exclusive to trusted CD.”

**Precision checkpoint:**

```text
runs-on: ubuntu-latest # untrusted CI
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M16. GitHub reusable workflow bypass

**Interviewer scenario:** An application team removes central security workflow and publishes an image.

**Spoken answer:** “I would combine enforceable rulesets requiring approved workflows, protected YAML ownership and restrictive registry publishing identity. I would verify security evidence tied to the approved digest before AKS promotion.”

**Precision checkpoint:**

```text
GitHub required workflow + ACR identity boundary
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M17. Production OIDC trust authorizes another workflow

**Interviewer scenario:** Unapproved workflow shares the same GitHub production environment token subject.

**Spoken answer:** “I would inspect OIDC claims and restrict federated trust to the approved workflow identity with supported job_workflow_ref/subject policies. I would also protect environment approvals and Azure RBAC.”

**Precision checkpoint:**

```text
Issuer + subject + audience + job_workflow_ref
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M18. AKS cannot pull from ABAC ACR

**Interviewer scenario:** kubelet identity has legacy AcrPull but registry uses ABAC repository permissions.

**Spoken answer:** “I would inspect ACR roleAssignmentMode, then grant the correct repository Reader role and verify the kubelet can retrieve the approved digest. I would manage roles with Terraform instead of manual drift.”

**Precision checkpoint:**

```text
az acr show -n acrdevsecopsdevci --query roleAssignmentMode
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M19. PostgreSQL loses data after Pod recreation

**Interviewer scenario:** Database writes to ephemeral filesystem instead of PVC.

**Spoken answer:** “I would confirm PVC and volumeMounts, move durable database files to supported managed-csi storage and validate data survives restart. I would not delete existing volumes or treat PVC as a backup.”

**Precision checkpoint:**

```text
kubectl get pvc,pv -n <ns>
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M20. Azure Key Vault private endpoint DNS failure

**Interviewer scenario:** AKS Pod resolves Key Vault to public address despite intended private networking.

**Spoken answer:** “I would inspect private DNS zone, VNet links, resolver forwarding and resolved address from the workload network. I would then test connectivity and role access separately, fixing Terraform config.”

**Precision checkpoint:**

```text
nslookup <vault-fqdn>
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M21. Backstage template bypasses mandatory CI

**Interviewer scenario:** A Scaffolder template generates repo without Sonatype stage.

**Spoken answer:** “I would correct the template, but independently require Azure DevOps centralized checks and protect the cloud publishing identity. I would pilot the repaired Golden Path and test bypass attempts.”

**Precision checkpoint:**

```text
Scaffolder → approved GitHub PR → ADO required template
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M22. DORA CFR appears 50% due to failed builds

**Interviewer scenario:** Delivery dashboard counts failed CI validation as failed Production changes.

**Spoken answer:** “I would correct the event classification and denominator to qualifying Production deployments and their attributable failures. I would disclose the corrected metric definition and compare trends using consistent source data.”

**Precision checkpoint:**

```text
CFR = failed Production changes / Production changes
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M23. Terraform state lock held after interrupted apply

**Interviewer scenario:** Another pipeline sees state locked and developer proposes force-unlock.

**Spoken answer:** “I would investigate the owner and active operation before touching the lock. I would not force-unlock while another apply may still be running; any recovery would be approved and audited.”

**Precision checkpoint:**

```text
terraform force-unlock <lock-id> # only if confirmed stale
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M24. Canary sends HTTP 500 at 10%

**Interviewer scenario:** Stable works, canary v151 produces errors under weighted routing.

**Spoken answer:** “I would set canary HTTPRoute traffic to zero, confirm stable receives normal traffic and stop promotion. I would inspect the canary image, endpoints and application compatibility before retrying.”

**Precision checkpoint:**

```text
HTTPRoute canary weight: 0
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M25. Emergency hotfix while main contains unreleased features

**Interviewer scenario:** Production needs a critical fix but main has five untested features.

**Spoken answer:** “I would branch from the actual Production commit, apply the minimal fix, keep security checks and expedited approved change controls, then deploy a new approved digest. I would merge or cherry-pick the fix back into main via PR.”

**Precision checkpoint:**

```text
git switch -c hotfix/backend-fix <prod-commit>
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M26. Dockerfile copies .env into a layer

**Interviewer scenario:** A developer deletes .env later in the Dockerfile and thinks the secret is gone.

**Spoken answer:** “I would revoke the exposed credential, restrict the image, inspect distribution and rebuild from a clean context with .dockerignore and BuildKit secret mounts. Deleting in a later layer is insufficient.”

**Precision checkpoint:**

```text
docker history --no-trunc <image>
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M27. ARM Mac image fails on AMD64 AKS

**Interviewer scenario:** Pod reports exec format error after an arm64-only local image was pushed.

**Spoken answer:** “I would compare node architecture and image manifest, then publish and test linux/amd64 or a multi-platform image. I would check script shebang if architecture matches.”

**Precision checkpoint:**

```text
docker buildx imagetools inspect <image>
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M28. Defender recommendations conflict with manual approvals

**Interviewer scenario:** A team treats platform security recommendation as proof CI gate can be removed.

**Spoken answer:** “I would distinguish platform posture recommendations from release-time SAST/SCA/image policy enforcement. I would align controls where possible but preserve independent CI authorization and security evidence.”

**Precision checkpoint:**

```text
Security posture ≠ blocking release gate
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M29. Production deployment identity has subscription Contributor

**Interviewer scenario:** One pipeline can modify unrelated resource groups.

**Spoken answer:** “I would reduce privilege to the specific resource scope and actions required for ACR publishing and AKS deployment, separate Dev and Production identities and test denied operations. I would inspect inherited role assignments.”

**Precision checkpoint:**

```text
az role assignment list --assignee <principal> --all
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

### M30. Design enterprise Lead DevOps architecture

**Interviewer scenario:** Fifty teams need centralized CI, Terraform, ACR and AKS governance.

**Spoken answer:** “I would create protected GitHub repositories, centrally enforced Azure DevOps pipelines, WIF-based least-privilege Azure identities and immutable ACR image promotion. Terraform controls infrastructure, Helm controls AKS releases, and independent approval/rollback controls protect Production. I would pilot standards before applying them to fifty teams.”

**Precision checkpoint:**

```text
GitHub → ADO tests/security → ACR digest → approved AKS
```

**Scoring rubric:** Technical accuracy /4, implementation specificity /3, clarity and safe Lead-level judgment /3. Ask the candidate to give a real enforcement mechanism, not merely a concept.

## Part B — Scoring worksheet

| Area | Scenarios | Max points |
|---|---|---:|
| Terraform & Azure identity | M1–M2, M23, M29 | 40 |
| CI/CD & security gates | M3–M4, M16, M28 | 40 |
| AKS operations, ingress and rollout | M5–M11, M18–M20, M24 | 110 |
| GitHub Actions security | M13–M15, M17 | 40 |
| Image integrity and container supply chain | M12, M26–M27 | 30 |
| Backstage, DORA & architecture | M21–M22, M25, M30 | 40 |
| **Total** | **30 scenarios** | **300** |

**Interviewer evaluation notes:** Record the answer verbatim, score 4/3/3, cite one missing enforcing detail, then give a 4–6 sentence improved natural answer. Never fabricate completed hands-on enterprise controls or claim a mock grade before the user answers.

## Part C — Last-hour quick reference

### Terraform

```bash
terraform fmt -check
terraform init -input=false
terraform validate
terraform plan -out=tfplan
terraform show tfplan
terraform state list
```

### Azure DevOps & security

```yaml
- task: AzureCLI@2
  inputs:
    azureSubscription: sc-azure-dev-wif
    scriptType: bash
    scriptLocation: inlineScript
    inlineScript: az account show -o table
```

```bash
trivy image --scanners vuln --severity HIGH,CRITICAL --exit-code 1 <image>
```

Mandatory SonarQube Quality Gate and Sonatype Lifecycle blocking evaluation should precede any authorized ACR push. Protected service connections require independent Required template checks where appropriate.

### Container identity and Kubernetes

```bash
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query identityProfile.kubeletidentity.objectId -o tsv
az acr show -n acrdevsecopsdevci --query roleAssignmentMode
kubectl get gateway,httproute,svc,endpointslices -A
kubectl describe pod <pod> -n <ns>
kubectl logs <pod> -n <ns> --previous
helm history <release> -n <ns>
helm rollback <release> <healthy-revision> -n <ns> --wait --timeout 5m
```

### Critical verbal contrasts

| Don't say | Say instead |
|---|---|
| CODEOWNERS stops developers editing files | Required code-owner reviews in active rulesets gate merging |
| Trivy step exists, so security is enforced | Blocking exit code, actual dependency gate and protected registry identity |
| Same Git SHA means identical Docker image | Promote the exact approved SHA256 manifest digest |
| Terraform locking prevents all competing releases | Locking prevents simultaneous state writes, but deployment ownership and order still need controls |
| A public app needs a public Kubernetes API | Application ingress and cluster API exposure are separate |
| Docker secret deleted in later layer is safe | Revoke credential and rebuild; earlier layers can retain it |
| Readiness failure always restarts Pod | Readiness removes traffic; liveness can cause restarts |
| Backend Service has no endpoints because Gateway is broken | Check Service selector and Pod labels directly |

## Part D — Recommended retest order

1. Required CI security enforcement and bypass attempts.
2. Azure OIDC trust and RBAC separation.
3. Terraform state/plan concurrency and drift controls.
4. AKS 503 and Pod readiness/scheduling problems.
5. Image digest promotion, Helm rollback and release freshness.
6. Enterprise platform architecture and practical tradeoffs.

**No model scores have been generated.** Use this pack for a real timed mock and add grades only after actual responses.

After GitHub PR merge: `git switch main && git pull --ff-only origin main && git status && git log -1 --oneline`.
