# Priority 9 — End-to-End Lead DevOps Architecture Interview Revision Guide

> **40 architecture Q&A + 15 scenario mock questions.** Concise spoken answers and technical decision checks, grounded in ReleaseGuard. Scenarios are sample answers, not scored attempts.
>
> **ReleaseGuard implemented focus:** GitHub source, Azure DevOps WIF service connection `sc-azure-dev-wif`, Terraform modules, ACR `acrdevsecopsdevci`, Dev AKS `aks-devsecops-dev-ci`, Python FastAPI, Node.js/Vite/Nginx, Kubernetes PostgreSQL, static public Standard LB → Azure-managed Istio Gateway → HTTPRoutes `/` and `/api`. Don't claim Production, signed provenance or Backstage implementation without confirmation. **Exclude monitoring, observability and SRE.**

## Part A — 40 architecture questions

## Batch 1 — Questions 1–5

### Q1. How would you design GitHub-to-AKS delivery?

**Spoken answer:** “I would keep application code, Dockerfiles, Terraform and Helm in GitHub under protected PR governance. Azure DevOps would run mandatory tests and scans, push one approved image to ACR and deploy its digest via authorized Helm pipelines. I would keep Dev and Production identities and approvals separate.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `GitHub PR → ADO CI → ACR digest → Helm AKS`

### Q2. What are the ReleaseGuard application components?

**Spoken answer:** “I would identify FastAPI backend, Node.js/Vite frontend served by Nginx, and PostgreSQL in Kubernetes. The `/api` path should route to the backend while `/` routes to the frontend. I would keep minimal application logic because the project focuses on DevSecOps.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `FastAPI :8000 + Nginx frontend + PostgreSQL`

### Q3. Design the Azure infrastructure in Terraform.

**Spoken answer:** “I would use environment-specific Terraform modules for networking, ACR, AKS, identity and related services. I would keep provider constraints and remote-state settings versioned and apply only through approved WIF pipelines. I would validate drift and plan changes before apply.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `terraform fmt -check; terraform validate; terraform plan -out=tfplan`

### Q4. How do you organize Terraform modules?

**Spoken answer:** “I would separate cohesive modules for networking, registry, AKS and identities with explicit inputs and outputs. Environment roots should compose these modules without copying large resources. I would avoid modules that hide unexpected resource creation.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `terraform/modules/networking; terraform/modules/aks; terraform/envs/dev`

### Q5. How do you isolate Terraform state by environment?

**Spoken answer:** “I would use separate state keys or backend configurations and identity scopes for Dev and Production. I would protect state with restricted Blob data permissions and version/recovery controls. I would never migrate an environment by initializing an accidental empty state.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `backend key: dev.tfstate vs prod.tfstate`

## Batch 2 — Questions 6–10

### Q6. How do you prevent concurrent infrastructure applies?

**Spoken answer:** “I would use Terraform's Azure Blob lease lock and pipeline-level single-writer deployment ownership. If multiple CI/CD systems exist, one must lose apply rights during cutover. I would not force-unlock a state without verifying its actual owner.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `terraform plan -lock-timeout=5m`

### Q7. How do you enforce policy on Terraform PRs?

**Spoken answer:** “I would run formatting, validation, static security checks and reviewed plan outputs before merge. I would protect required checks and prevent unauthorized apply identities. I would treat plan artifacts as sensitive.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `terraform fmt -check; terraform validate; trivy config ./terraform`

### Q8. How do you authenticate Azure DevOps to Azure?

**Spoken answer:** “I would use the existing WIF-backed sc-azure-dev-wif service connection with a federated Entra identity. I would restrict pipelines allowed to use it and assign least-privilege Azure roles. I would avoid client secrets.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `AzureCLI@2 azureSubscription: sc-azure-dev-wif`

### Q9. How do you separate CI and CD identities?

**Spoken answer:** “I would grant CI only the ability to publish approved images and CD only the rights needed to deploy to the intended AKS environment. Separate Production scope is required. I would ensure untrusted PR validation has no cloud publishing identity.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `CI ACR push; AKS kubelet pull; CD deploy`

### Q10. How do you enforce secure pipeline templates?

**Spoken answer:** “I would use central Azure DevOps extends templates and Required template checks on protected resources, plus GitHub branch rulesets. I would test that teams cannot remove Sonatype/Trivy and still publish. I would separately restrict WIF service-connection access.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `extends + Required template check + WIF restriction`

## Batch 3 — Questions 11–15

### Q11. How do you build and scan images?

**Spoken answer:** “I would validate FastAPI/Vite, run SonarQube and Sonatype, then build minimal runtime images and scan the exact images with Trivy. Only successful validation would authorize ACR publication. I would store evidence tied to source SHA and image digest.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `trivy image --severity HIGH,CRITICAL --exit-code 1 <image>`

### Q12. Why build once and promote by digest?

**Spoken answer:** “Rebuilding a Git commit can change base layers and package dependencies. I would publish one approved ACR manifest and reuse its SHA256 digest across Dev and Production. I would confirm the live Deployment image reference and Pod resolved image.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `registry/repository@sha256:<approved-digest>`

### Q13. How do you secure ACR?

**Spoken answer:** “I would apply scoped publish versus pull identities, check the registry's RBAC/ABAC mode and protect release manifests against accidental deletion. I would use private connectivity where warranted and retain rollback artifacts. I would avoid shared admin credentials.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `az acr show -n acrdevsecopsdevci --query roleAssignmentMode`

### Q14. What is the current ReleaseGuard ingress?

**Spoken answer:** “Internet traffic reaches a public Standard Load Balancer with static public IP, the Azure-managed Istio Gateway, then HTTPRoute rules for `/` and `/api`. The routes forward to Kubernetes ClusterIP Services and Pods. I would not claim an internal Load Balancer is required in the public traffic path.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `Internet → Public SLB → Istio Gateway → HTTPRoute → Service → Pod`

### Q15. How do you diagnose HTTP 503?

**Spoken answer:** “I would inspect Gateway and HTTPRoute acceptance and backendRefs, then match Service selectors to healthy Pod endpoints. I would verify actual service names and port numbers. I would test the route after an approved Helm fix.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `kubectl get gateway,httproute,svc,endpointslices -A`

## Batch 4 — Questions 16–20

### Q16. How does Azure CNI Overlay affect design?

**Spoken answer:** “AKS nodes use VNet subnet addresses while Pods use overlay Pod CIDR addresses. I would size subnet surge capacity and distinguish DNS from data-plane connectivity. I would troubleshoot node-to-node overlay failures without assuming Pods have regular VNet IPs.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query networkProfile`

### Q17. How do you protect cluster API access?

**Spoken answer:** “I would use private API access where supported by runner/network needs, or carefully restricted authorized IP ranges on a public API endpoint. I would distinguish admin API access from customer application ingress. I would validate WIF CI agent connectivity.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query apiServerAccessProfile`

### Q18. How do you manage Kubernetes secrets?

**Spoken answer:** “I would keep secret credentials out of Docker images and Terraform commits, use restricted Kubernetes Secrets and approved Sealed Secrets manifests. I would limit which service accounts and users may read them. I would rotate leaked credentials promptly.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `releaseguard-postgresql-auth Secret`

### Q19. How do you manage database persistence?

**Spoken answer:** “The current PostgreSQL workload runs in Kubernetes with a managed-csi 5Gi PVC, not as Azure Database for PostgreSQL provisioned by Terraform. I would preserve existing volume data across Helm changes and use appropriate data protection and recovery. I would verify claim and mount status.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `kubectl get pvc,storageclass -n <namespace>`

### Q20. How do you design probes and rollouts?

**Spoken answer:** “I would configure real FastAPI readiness, liveness and startup endpoints and a RollingUpdate strategy that maintains required availability. New replicas should become ready before old ones are removed. I would match surge capacity and PDB constraints.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `maxUnavailable: 0; maxSurge: 2; readinessProbe`

## Batch 5 — Questions 21–25

### Q21. How do you enforce PDB and node upgrade capacity?

**Spoken answer:** “I would set a PDB aligned with healthy replica requirements, validate AKS node surge capacity and ensure subnet/IP/quota headroom. I would not force eviction of the last healthy Pods. I would rehearse in Dev before Production upgrades.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `PDB minAvailable 2 with 3 replicas`

### Q22. How do you handle an OOMKilled backend?

**Spoken answer:** “I would confirm the termination reason and inspect requests, limits and process requirements before changing resource settings. I would distinguish SIGKILL 137 from proven OOMKilled. I would correct memory use or appropriate limits and validate rollout.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `kubectl describe pod <pod> -n <namespace>`

### Q23. How do you enforce Pod runtime security?

**Spoken answer:** “I would set non-root execution, disable privilege escalation, drop capabilities, apply RuntimeDefault seccomp and use read-only root filesystems where supported. I would test application writable paths. I would use Pod Security Standards appropriately.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `securityContext: runAsNonRoot true; allowPrivilegeEscalation false`

### Q24. How do you promote Dev releases to Production?

**Spoken answer:** “I would save the approved image digest and security evidence from the CI run, deploy and test it in Dev, then require authorized Production environment approval. Production CD would deploy that exact digest without rebuilding. I would verify Helm state and endpoint acceptance.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `helm upgrade --install <release> <chart> --atomic --wait`

### Q25. What is a secure Helm rollback strategy?

**Spoken answer:** “I would use Helm 3 --atomic for automatic failed-upgrade recovery and a documented manual rollback to a verified healthy revision when needed. I would check the rollback image still exists in ACR. I would verify actual service recovery and capture failed release evidence.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `helm history; helm rollback <release> <revision> --wait`

## Batch 6 — Questions 26–30

### Q26. How do you prevent concurrent Helm changes?

**Spoken answer:** “I would choose one deployment controller and serialize modifications to a release. I would coordinate Azure DevOps and any experimental GitHub Actions pipelines to prevent cross-system collisions. I would reject stale candidates before deploying.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `Single writer per Helm release`

### Q27. How do you handle emergency Production hotfixes?

**Spoken answer:** “I would branch from the deployed Production commit, not unreleased main, apply the smallest change and preserve mandatory security checks and emergency approvals. I would deploy the newly approved image digest and backmerge via reviewed PR. I would not grant unrestricted bypass.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `git switch -c hotfix/backend-fix <prod-commit>`

### Q28. How do you design the DevSecOps incident response?

**Spoken answer:** “I would classify whether the incident is source compromise, dependency vulnerability, image tampering, identity leak or runtime authorization issue. I would contain exposed credentials or untrusted releases, preserve evidence and restore a known-good artifact. I would address root cause and close bypass paths separately.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `Contain → evidence → restore → remediate → prevent`

### Q29. How does image signing fit the architecture?

**Spoken answer:** “I would sign ACR image digests with trusted identity and verify provenance claims before Production promotion as an optional enterprise enhancement. I would still require vulnerability and source-policy gates. I would not claim these controls exist in ReleaseGuard unless deployed.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `cosign verify --key <trusted-public-key> <image>@sha256:<digest>`

### Q30. What would you do if ACR tags were overwritten?

**Spoken answer:** “I would use immutable digest references and protect approved release manifests from deletion or tag mutations. I would investigate which publish identity overwrote the tag and narrow its permissions. I would ensure CD does not recalculate images from tags.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `ACR release record: image digest + CI run`

## Batch 7 — Questions 31–35

### Q31. How do you migrate Azure DevOps CD to GitHub Actions?

**Spoken answer:** “I would inventory pipeline behavior, Terraform backend, identities, Helm releases and checks. I would migrate CI first, then establish GitHub OIDC and authorized Dev CD while removing Azure DevOps apply permissions. I would not allow two independent writers to operate the same infrastructure or release.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `terraform init; terraform state list; terraform plan`

### Q32. What is the platform engineering layer?

**Spoken answer:** “I would publish tested templates for FastAPI, Vite, Terraform and Helm and document ownership in Backstage. I would make it easy for teams to adopt secure patterns while enforcing cloud policy downstream. Backstage is a proposed portal pattern for this project.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `Backstage Golden Path → protected source/CI`

### Q33. How do you design team ownership?

**Spoken answer:** “I would use GitHub teams, CODEOWNERS, protected rulesets and scoped Azure DevOps connections. I would define which teams own modules, applications, security checks and release approvals. I would limit admin bypass capabilities.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `CODEOWNERS + active ruleset + service connection checks`

### Q34. How do you handle Terraform drift?

**Spoken answer:** “I would compare current managed infrastructure with a reviewed Terraform plan and investigate out-of-band changes. I would avoid immediately applying destructive reconciliation without understanding production impact. Corrective work should return through approved IaC.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `terraform plan -refresh-only`

### Q35. How do you handle disaster recovery for infrastructure?

**Spoken answer:** “I would define recovery of Terraform state, infrastructure config, ACR image artifacts and persistent PostgreSQL data. I would distinguish redeploying stateless services from restoring database state. I would rehearse recovery procedures and their permissions without promising untested recovery objectives.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `Restore state versions + redeploy digest + restore DB data`

## Batch 8 — Questions 36–40

### Q36. How do you design cost optimization?

**Spoken answer:** “I would select suitable AKS node sizes and autoscaling policies, control Dev environment lifecycle, optimize storage and image retention and review Azure resource sizing. I would not remove resilience or mandatory security to reduce cost. I would compare before/after costs using actual bills.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `Node sizing + retained image lifecycle + approved auto-scaling`

### Q37. How would you explain architecture to leadership?

**Spoken answer:** “I would present the delivery path, trust boundaries, major risks, recovery options and measurable outcomes in simple language. I would separate implemented Dev features from the future Production controls. I would make decisions explicit rather than overstate completeness.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `HLD: components, identity, data flow, failure domains`

### Q38. How do you handle architecture decision records?

**Spoken answer:** “I would create short ADRs describing context, alternatives, decision, risks and validation. Examples include choosing Istio Gateway API over an extra ingress layer and using WIF from day one. I would keep ADRs versioned alongside diagrams.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `ADR: context → alternatives → decision → consequences`

### Q39. How do you review a deployment architecture end to end?

**Spoken answer:** “I would trace source PR to security evidence, image digest, Azure identity, Terraform environment, Helm release and public HTTP route. I would run negative tests for skipped scanning, incorrect Service selectors and missing image pull rights. I would ensure each trust boundary has an enforceable control.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `Evidence: Git SHA → CI → digest → Helm → endpoint`

### Q40. Design the enterprise ReleaseGuard platform.

**Spoken answer:** “I would keep GitHub as source, Azure DevOps WIF pipelines for CI/CD, Terraform for networking/AKS/ACR and Helm for FastAPI, Vite/Nginx and PostgreSQL. Security gates would enforce SonarQube, Sonatype and Trivy, publish one approved digest and promote it through protected environments. The public Standard LB would forward through Azure-managed Istio Gateway to HTTPRoutes and Services, while recovery and ownership controls protect each layer.”

**Why/how:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before claiming a working Production implementation.

**Minimal command / architecture checkpoint:** `No monitoring content; no invented Production deployment`

## Part B — 15 Lead DevOps architecture mock scenarios

> **When attempted:** technical 4, practical 3, Lead judgment 3, 10 marks each. Not yet attempted and no score assigned.

### M1. Main branch bypasses required PR checks

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Identify ruleset exemptions; enforce active organization rulesets and narrowly controlled bypass. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M2. Terraform apply runs from ADO and GitHub simultaneously

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Retain Blob lock, stop competing writers and migrate one authorized owner. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M3. OIDC federated credential fails

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Compare issuer/subject/audience, then verify RBAC. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M4. FastAPI security scan fails but image pushed

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Enforce explicit job dependencies and central publishing access. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M5. ACR image digest differs between environments

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Build once; promote exact approved digest and validate runtime identity. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M6. AKS ImagePullBackOff from private registry

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Check image exists, kubelet RBAC/ABAC and network path. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M7. Istio HTTPRoute returns 503

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Check backendRefs, Service selectors and EndpointSlices. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M8. PostgreSQL pod on new node loses PVC

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Validate claim and CSI attach/zone before reusing storage. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M9. Node upgrade stalls with PDB minAvailable

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Restore sufficient healthy replicas and surge capacity before draining. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M10. Canary returns HTTP 500 after 10% traffic

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Set canary weight zero, verify stable and halt promotion. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M11. Untrusted PR builds malicious Dockerfile

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Isolate build runner and remove cloud secrets; enforce protected publish. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M12. Prod release needs immediate hotfix

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Branch from deployed commit, run mandatory gates and backmerge. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M13. Terraform plan proposes deleting AKS

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Stop apply, inspect drift/module refactors and protect state and resources. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M14. Helm upgrade conflict between two pipelines

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Use one writer and concurrency ownership; recover Helm state safely. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

### M15. Design full enterprise delivery for 50 services

**Model spoken answer:** “I would isolate the failed trust or delivery layer before making changes. Versioned source governance, central CI, WIF, digest promotion, IaC and least-privilege AKS. I would preserve the last approved image and infrastructure state, verify safe recovery and then update the standard process to prevent recurrence.”

## Part C — Enterprise HLD and operating reference

### End-to-end logical architecture

```text
GitHub protected source
   ├─ Terraform modules & environment roots
   │    └─ Azure DevOps WIF → Azure resource changes (network, AKS, ACR)
   └─ FastAPI / Vite / Helm source
        └─ Azure DevOps CI
             ├─ Unit & integration tests
             ├─ SonarQube SAST / quality policy
             ├─ Sonatype Lifecycle SCA
             ├─ Docker Build + Trivy image scan
             └─ Approved ACR manifest sha256 digest
                  └─ Azure DevOps CD with approved identity
                       ├─ Dev AKS Helm + acceptance
                       └─ Proposed Prod approval → exact same digest

Application request path (Dev):
Internet → Public Standard Load Balancer (static IP)
         → Azure-managed Istio Gateway
         → HTTPRoute / (frontend) and /api (FastAPI)
         → ClusterIP Services → Pods

State:
Azure Blob Terraform state (locked) / Kubernetes managed-csi PVC for PostgreSQL
```

### Critical failure boundaries

| Failure | Identify | Enforcement |
|---|---|---|
| Security job removed | Pipeline job graph, template and service connection checks | Required template + WIF publish permissions |
| Terraform state conflict | Lock lease, run IDs, alternate CI writer | One authorized apply owner |
| Helm deployment collision | helm status/history, parallel pipeline runs | Serialize all writers to release |
| 503 on gateway | Route status, Service, EndpointSlice | Correct backendRefs and labels |
| Incorrect image running | Deployment image + Pod imageID | Digest-linked release evidence |
| PostgreSQL recreated | PVC binding and volume data | Persistent volume and recovery plan |

### Sample architecture decision record

```markdown
# ADR: Use Azure-managed Istio Gateway API for Dev public ingress
Status: Accepted for Dev
Context: Route / to Vite/Nginx and /api to FastAPI on AKS.
Decision: Public Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute.
Consequences: Keep Gateway/HTTPRoute, Service selectors, backend ports
and public IP configuration aligned; no extra internal load balancer
is required in this public path.
```

### Approval-ready deployment check

```bash
terraform fmt -check
terraform validate
terraform plan -out=tfplan

kubectl get gateway,httproute,svc,endpointslices -A
helm history <release> -n <namespace>
kubectl rollout status deployment/releaseguard-backend -n <namespace> --timeout=300s
```

## References

- [Microsoft Azure Well-Architected Framework](https://learn.microsoft.com/en-us/azure/well-architected/)
- [AKS baseline reference architecture](https://learn.microsoft.com/en-us/azure/architecture/reference-architectures/containers/aks/baseline-aks)
- [Terraform Azure backend](https://developer.hashicorp.com/terraform/language/backend/azurerm)
- [Kubernetes Gateway API](https://gateway-api.sigs.k8s.io/)
- [Azure DevOps protected resources and checks](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/approvals)

After merge: `git switch main && git pull --ff-only origin main && git status && git log -1 --oneline`.
