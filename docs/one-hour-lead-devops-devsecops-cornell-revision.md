# One-hour Lead DevOps / DevSecOps Interview — Consolidated Cornell Revision

> **Audience:** Lead DevOps / DevSecOps Engineer, Azure-focused. **28 high-value questions** selected from all 12 existing topic revision guides and cross-checked against current public interview experiences, YouTube mock interviews, practitioner discussions and official vendor documentation.
>
> **Method:** Cover **Notes**, answer each **Cue** in ~45–90 seconds, then read the single answer bullet and the single supporting fact. A 60-minute interview could contain fewer deep questions; these 28 are a **revision coverage set**, not a prediction of exact interview counts.
>
> **Reality check:** GitHub source, Azure DevOps WIF, Terraform, ACR, Dev AKS, FastAPI, Vite/Nginx and Kubernetes PostgreSQL are grounded in ReleaseGuard. Production promotion, signing, Backstage platform automation and enterprise enforcement designs are **proposed unless verified**; keep work examples truthful. Monitoring, Observability and SRE excluded.
>
> **Decision rule for spoken answers:** **What failed / what I designed → exact control → how I verified**. Don't narrate an entire tool tutorial.

## 60-minute interview priority allocation

| Focus | Questions | Revision budget |
|---|---:|---:|
| Opening & secure CI/CD | Q1–Q6 | 15 min |
| DevSecOps, credentials & container artifacts | Q7–Q12 | 13 min |
| Terraform & infrastructure security | Q13–Q16 | 10 min |
| AKS troubleshooting, networking & deployment safety | Q17–Q24 | 16 min |
| Leadership, platform engineering & delivery outcomes | Q25–Q28 | 6 min |
| **Total** | **28** | **60 min** |

## Cornell pages — 28 essential questions

### Page 1 — Opening & secure CI/CD

| Cue — cover the Notes column | Notes — two shortest useful bullets |
|---|---|
| **Q1.** Walk me through your DevOps experience and one project you own. | • **Answer:** I work across Azure DevOps, Terraform, AKS and security tooling; I explain my actual CGI work separately from ReleaseGuard's Dev implementation.<br>• **Fact:** Use a real contribution and outcome; do not claim proposed Prod work. |
| **Q2.** Explain ReleaseGuard's GitHub-to-AKS architecture. | • **Answer:** I use GitHub for source, Azure DevOps WIF pipelines for build/deploy, ACR for images, Terraform for Azure and Helm for Dev AKS.<br>• **Fact:** FastAPI + Vite/Nginx + PostgreSQL; public SLB → managed Istio → HTTPRoute. |
| **Q3.** How do you ensure only successful CI can merge into main? | • **Answer:** I require GitHub branch rulesets with approved PR reviews and required CI status checks; Azure DevOps PR validation must report those checks.<br>• **Fact:** YAML `pr:` alone does not enforce GitHub merge protection. |
| **Q4.** How do you pass a generated image tag from Build to DeployDev? | • **Answer:** I emit a named-step output variable and consume it through `stageDependencies`, instead of recalculating a runtime-generated tag.<br>• **Fact:** `##vso[task.setvariable variable=IMAGE_TAG;isOutput=true]...` → `stageDependencies.Build.Job.outputs['Step.IMAGE_TAG']`. |
| **Q5.** What prevents a team from deleting Sonatype or Trivy steps? | • **Answer:** I put blocking gates in approved `extends` templates and enforce Required template checks on protected publishing connections.<br>• **Fact:** Limit WIF service-connection and ACR push access; template reuse alone can be bypassed. |
| **Q6.** How do you prevent two pipelines deploying the same Helm release? | • **Answer:** I assign one deployment owner, serialize release writes and reject stale image digests before upgrade.<br>• **Fact:** ADO exclusive lock only protects participating pipelines; cross-system writers need coordination. |

**Cornell summary:** One secure source-to-AKS path; mandatory checks must be backed by actual identity and approval restrictions.

### Page 2 — DevSecOps, credentials & container artifacts

| Cue — cover the Notes column | Notes — two shortest useful bullets |
|---|---|
| **Q7.** What is the difference between SonarQube, Sonatype and Trivy? | • **Answer:** SonarQube checks code/SAST and quality; Sonatype Lifecycle evaluates third-party dependency policy; Trivy scans the final container image.<br>• **Fact:** Each must return a blocking CI result, not only publish a report. |
| **Q8.** Trivy flags a critical CVE, but release is urgent. What do you do? | • **Answer:** I block promotion, assess exploitability and fix availability, then remediate or seek time-bound risk-owner approval.<br>• **Fact:** `trivy image --severity HIGH,CRITICAL --exit-code 1 &lt;image>`; no silent `continueOnError`. |
| **Q9.** How do you protect secrets and Azure access in CI and AKS? | • **Answer:** I use short-lived Azure DevOps WIF, scoped service connections, protected secrets and Kubernetes/Sealed Secrets for the deployed workload.<br>• **Fact:** BuildKit secret mounts for build credentials; revoke secrets if image layers expose them. |
| **Q10.** How do you prove a Production image came from an approved pipeline? | • **Answer:** I bind the Git commit, trusted CI run, scan decisions and ACR digest to the release, then verify before promotion.<br>• **Fact:** Digest identifies the artifact; signing/provenance verification is an additional proposed control. |
| **Q11.** How would you reduce a slow or oversized Docker build? | • **Answer:** I copy dependency manifests before source, use multi-stage Node/Vite → Nginx builds, approved slim bases and `.dockerignore`.<br>• **Fact:** `COPY requirements.txt` before `COPY . .`; exclude `.env`, `.git`, `.venv`, `node_modules`. |
| **Q12.** Why deploy by SHA256 digest rather than the same tag in Dev and Prod? | • **Answer:** Tags can be overwritten and rebuilds can differ; I build and scan once, then promote the identical approved registry digest.<br>• **Fact:** `acrdevsecopsdevci.azurecr.io/releaseguard-backend@sha256:&lt;digest>`. |

**Cornell summary:** Each scanner has a distinct role; avoid secret exposure and deploy the exact approved image digest.

### Page 3 — Terraform & infrastructure security

| Cue — cover the Notes column | Notes — two shortest useful bullets |
|---|---|
| **Q13.** How do you structure Terraform for multiple environments? | • **Answer:** I compose reusable networking/AKS/ACR modules from separate Dev and Prod roots, with isolated remote state and WIF identities.<br>• **Fact:** Review `terraform plan`; each environment must use its intended backend/state key. |
| **Q14.** What is the difference between `state rm`, `import`, `moved` and `removed`? | • **Answer:** `state rm` forgets tracking; `import` adopts existing infrastructure; `moved` renames an address; `removed` can forget without destroying.<br>• **Fact:** For `removed`, use `lifecycle { destroy = false }` and review the plan. |
| **Q15.** Another apply makes your approved Terraform plan stale. What now? | • **Answer:** I stop the old apply, refresh from current remote state, regenerate and reapprove the plan; I don't force an outdated artifact.<br>• **Fact:** Azure Blob lease locking prevents simultaneous state writes, not stale business approvals. |
| **Q16.** What automated checks protect Terraform changes? | • **Answer:** I require `fmt`, `validate`, IaC security checks and a reviewed plan before restricted apply; I test policy bypass negatively.<br>• **Fact:** `terraform fmt -check`; `terraform validate`; `terraform plan -out=tfplan`; `trivy config`. |

**Cornell summary:** Terraform code, state and saved plans require explicit isolation, review and single-writer controls.

### Page 4 — AKS troubleshooting, networking & deployment safety

| Cue — cover the Notes column | Notes — two shortest useful bullets |
|---|---|
| **Q17.** AKS shows ImagePullBackOff from ACR. First checks? | • **Answer:** I inspect Pod events, verify the exact manifest, then confirm kubelet registry permissions and network/DNS access.<br>• **Fact:** Standard ACR uses `AcrPull`; ABAC mode needs repository Reader; CI push identity is different. |
| **Q18.** `/api` returns HTTP 503 through the Istio Gateway. What do you check? | • **Answer:** I trace Gateway → HTTPRoute backendRefs → Service name/port → EndpointSlices → ready Pod labels.<br>• **Fact:** A selector mismatch creates zero endpoints even when Pods are Running. |
| **Q19.** FastAPI Pod keeps restarting with exit 137. What do you do? | • **Answer:** I inspect previous logs and termination reason, then distinguish OOMKilled, startup errors and failed probes before fixing limits or code.<br>• **Fact:** `kubectl describe pod`; `kubectl logs &lt;pod> --previous`; 137 alone is not proof of OOM. |
| **Q20.** A Pod requests 4 CPUs but nodes have only 2 vCPU. Will autoscaling help? | • **Answer:** No: adding the same undersized node type cannot fit a single Pod requesting 4 CPUs; change request or node SKU.<br>• **Fact:** Scheduler uses requests and per-node allocatable CPU, not cluster-wide sum. |
| **Q21.** How do you ensure three healthy replicas during a rolling upgrade? | • **Answer:** I use `maxUnavailable: 0`, sufficient surge capacity and readiness probes; I check PDB separately for voluntary drains.<br>• **Fact:** Deployment surge differs from AKS node-pool surge; readiness protects traffic eligibility. |
| **Q22.** Helm times out, or a later smoke test fails. How do you recover? | • **Answer:** I inspect history and Pod readiness; Helm 3 `--atomic` handles upgrade failure, but later smoke failure needs explicit rollback.<br>• **Fact:** `helm rollback &lt;release> &lt;healthy-revision> --wait --timeout 5m`; test the endpoint. |
| **Q23.** A WIF-authenticated agent cannot reach private AKS. Why? | • **Answer:** I separate successful identity authentication from API network reachability and choose an approved private-connected runner path.<br>• **Fact:** Public customer ingress and Kubernetes API access are separate network boundaries. |
| **Q24.** How are PostgreSQL passwords and data handled in ReleaseGuard? | • **Answer:** PostgreSQL runs through Helm in Kubernetes, not Terraform-managed Azure DB; Kubernetes/Sealed Secrets provide credentials and PVC provides data persistence.<br>• **Fact:** Secret `releaseguard-postgresql-auth`; managed-csi PVC 5Gi; a PVC is not a backup. |

**Cornell summary:** Diagnose the exact AKS layer and preserve availability through readiness, PDB, safe rollout and rollback.

### Page 5 — Leadership, platform engineering & delivery outcomes

| Cue — cover the Notes column | Notes — two shortest useful bullets |
|---|---|
| **Q25.** How do you recover from a failing 10% canary or emergency hotfix? | • **Answer:** I route canary traffic back to stable, diagnose before promotion; for hotfixes I branch from the deployed commit and keep gates.<br>• **Fact:** HTTPRoute canary weight 0; use immutable approved digest; backmerge hotfix via PR. |
| **Q26.** How would Backstage help 50 teams without weakening security? | • **Answer:** I would provide catalog ownership and Golden Paths for service scaffolding, while GitHub, Azure DevOps and Azure RBAC enforce approvals.<br>• **Fact:** Portal template is convenience; Required template check and ACR permissions enforce security. |
| **Q27.** What DORA metrics would you use to prove improvement? | • **Answer:** I would measure Production deployment frequency, change lead time, change failure rate and deployment recovery time with agreed definitions.<br>• **Fact:** ReleaseGuard Dev work has no verified Production DORA data; do not invent figures. |
| **Q28.** Tell me about a difficult failure or governance change you led. | • **Answer:** I would describe one genuine incident or change: impact → investigation → decision → technical fix → verification → lesson.<br>• **Fact:** Use real CGI SonarQube/Sonatype/onboarding evidence; no fabricated metric or Production incident. |

**Cornell summary:** Scale secure templates, use truthful real examples and evaluate delivery outcomes instead of tool counts.

## If the interviewer goes deeper: 4 reserve prompts

1. **GitHub Actions OIDC or concurrent releases?** Restrict token trust to approved branch/environment/workflow and serialize writes; permissions and environment approval are separate.
2. **Severe secret leak or compromised base image?** Revoke credential or quarantine affected artifact, inventory digests, rebuild from approved inputs and block promotion.
3. **Private endpoint / Azure networking 403 or timeout?** Separate DNS, routing, Azure RBAC and service firewall; validate from the actual pipeline or Pod network.
4. **How do you quantify a real achievement?** Name an outcome you can support with evidence; if no baseline exists, avoid made-up improvement percentages.

## Guide crosswalk — existing notes matched to this shortlist

| Existing revision guide | Main selected cues |
|---|---|
| `terraform-interview-quick-revision.md` | Q13–Q16 |
| `azure-aks-architecture-interview-revision.md` | Q17–Q24 |
| `azure-devops-yaml-cicd-interview-revision.md` | Q2–Q6, Q9 |
| `cicd-testing-deployment-strategies-interview-revision.md` | Q12, Q21–Q22, Q25 |
| `github-enterprise-actions-interview-revision.md` | Q3, Q6, reserve 1 |
| `docker-containerization-interview-revision.md` | Q10–Q12, Q18–Q19 |
| `devsecops-security-interview-revision.md` | Q5, Q7–Q10 |
| `advanced-aks-operations-interview-revision.md` | Q17–Q22, Q24–Q25 |
| `azure-identity-security-networking-interview-revision.md` | Q9, Q17, Q23 |
| `platform-engineering-backstage-interview-revision.md` | Q26 |
| `dora-devops-transformation-interview-revision.md` | Q27 |
| `end-to-end-lead-devops-architecture-interview-revision.md` | Q1–Q2, Q10, Q28 |

## Why these questions were selected (research cross-check)

I grouped overlapping question patterns rather than copying unrelated lists or suggesting every interviewer asks the same questions. Practitioner reports and interview write-ups repeatedly emphasize a real architecture explanation, Terraform/AKS hands-on questions, secure CI/CD, incidents and leadership judgment. The YouTube mock examples emphasize Kubernetes debugging, Helm rollout behavior and delivery metrics; specialist DevSecOps resources emphasize scan enforcement, credentials and image supply chain. **This is a qualitative relevance ranking, not a measured probability distribution.**

- [Azure-focused Senior DevOps interview experience (2025)](https://www.jointaro.com/interviews/companies/ltimindtree/experiences/senior-devops-engineer-hyderabad-telangana-may-1-2025-no-offer-positive-bd3ac91f/)
- [Azure/AKS/Terraform senior interview discussion (LinkedIn)](https://www.linkedin.com/posts/kr-ashwini-jha_devops-azure-aks-activity-7440138195394048001-9OKi)
- [Senior DevOps leadership round: Azure architecture, standards and Terraform (LinkedIn)](https://www.linkedin.com/posts/sudheer94_technical-interview-experience-lead-activity-7445518251192754176-UnQY)
- [DevOps mock — Kubernetes, Helm and DORA discussions (YouTube)](https://www.youtube.com/watch?v=y8wOjnv9wlc)
- [DevOps mock — Terraform and CrashLoopBackOff debugging (YouTube)](https://www.youtube.com/watch?v=PdaHnehivQs)
- [Senior DevOps practical interview discussion (Reddit)](https://www.reddit.com/r/devops/comments/1km7db7)
- [DevSecOps interview scenarios: CI/CD, secrets, supply chain](https://www.golinuxcloud.com/devsecops-interview-questions/)
- [Azure DevOps Required template check (Microsoft)](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/approvals)
- [Azure Container Registry authorization modes (Microsoft)](https://learn.microsoft.com/en-us/azure/container-registry/container-registry-roles)
- [Helm 3 upgrade and `--atomic` (official)](https://helm.sh/docs/v3/helm/helm_upgrade/)

## Final five interview rules

- Answer with **one concrete decision**, **one exact technical control**, and **one verification**.
- State **WIF authentication ≠ Azure RBAC authorization ≠ private API connectivity**.
- State **scan executed ≠ gate enforced**; publishing permissions must also be protected.
- State **Git SHA ≠ image tag ≠ ACR digest**; Dev-to-Prod promotion reuses the digest.
- Separate **your proven CGI experience and implemented ReleaseGuard Dev setup** from proposed enterprise Production scenarios.

**Original detailed Cornell guides remain unchanged.** This consolidated document is an additional, rapid-revision study file. After its PR merges, run `git switch main && git pull --ff-only origin main && git status && git log -1 --oneline`.
