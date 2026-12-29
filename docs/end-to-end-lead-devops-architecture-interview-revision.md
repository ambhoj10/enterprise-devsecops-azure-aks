# Priority 9 — End-to-End Lead DevOps Architecture Interview Revision Guide

> **Cornell quick notes:** Cover the Notes column, recall each Cue, then review the one-line answer and one fact. Original question numbering is preserved. Mock answers are study examples, not graded attempts.
> **ReleaseGuard:** Actual Dev GitHub/Azure DevOps WIF/Terraform/ACR/AKS; Production and advanced governance are proposed unless verified. No Monitoring, Observability or SRE.

### Cornell page 1 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q1.** How would you design GitHub-to-AKS delivery? | • **Answer:** I would keep application code, Dockerfiles, Terraform and Helm in GitHub under protected PR governance.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q2.** What are the ReleaseGuard application components? | • **Answer:** I would identify FastAPI backend, Node.js/Vite frontend served by Nginx, and PostgreSQL in Kubernetes.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q3.** Design the Azure infrastructure in Terraform. | • **Answer:** I would use environment-specific Terraform modules for networking, ACR, AKS, identity and related services.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q4.** How do you organize Terraform modules? | • **Answer:** I would separate cohesive modules for networking, registry, AKS and identities with explicit inputs and outputs.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q5.** How do you isolate Terraform state by environment? | • **Answer:** I would use separate state keys or backend configurations and identity scopes for Dev and Production.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |

**Summary:** I would keep application code, Dockerfiles, Terraform and Helm in GitHub under protected PR governance.

### Cornell page 2 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q6.** How do you prevent concurrent infrastructure applies? | • **Answer:** I would use Terraform's Azure Blob lease lock and pipeline-level single-writer deployment ownership.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q7.** How do you enforce policy on Terraform PRs? | • **Answer:** I would run formatting, validation, static security checks and reviewed plan outputs before merge.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q8.** How do you authenticate Azure DevOps to Azure? | • **Answer:** I would use the existing WIF-backed sc-azure-dev-wif service connection with a federated Entra identity.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q9.** How do you separate CI and CD identities? | • **Answer:** I would grant CI only the ability to publish approved images and CD only the rights needed to deploy to the intended AKS environment.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q10.** How do you enforce secure pipeline templates? | • **Answer:** I would use central Azure DevOps extends templates and Required template checks on protected resources, plus GitHub branch rulesets.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |

**Summary:** I would use Terraform's Azure Blob lease lock and pipeline-level single-writer deployment ownership.

### Cornell page 3 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q11.** How do you build and scan images? | • **Answer:** I would validate FastAPI/Vite, run SonarQube and Sonatype, then build minimal runtime images and scan the exact images with Trivy.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q12.** Why build once and promote by digest? | • **Answer:** Rebuilding a Git commit can change base layers and package dependencies. I would publish one approved ACR manifest and reuse its SHA256 digest across Dev and Production.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q13.** How do you secure ACR? | • **Answer:** I would apply scoped publish versus pull identities, check the registry's RBAC/ABAC mode and protect release manifests against accidental deletion.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q14.** What is the current ReleaseGuard ingress? | • **Answer:** Internet traffic reaches a public Standard Load Balancer with static public IP, the Azure-managed Istio Gateway, then HTTPRoute rules for `/` and `/api`.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q15.** How do you diagnose HTTP 503? | • **Answer:** I would inspect Gateway and HTTPRoute acceptance and backendRefs, then match Service selectors to healthy Pod endpoints.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |

**Summary:** I would validate FastAPI/Vite, run SonarQube and Sonatype, then build minimal runtime images and scan the exact images with Trivy.

### Cornell page 4 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q16.** How does Azure CNI Overlay affect design? | • **Answer:** AKS nodes use VNet subnet addresses while Pods use overlay Pod CIDR addresses. I would size subnet surge capacity and distinguish DNS from data-plane connectivity.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q17.** How do you protect cluster API access? | • **Answer:** I would use private API access where supported by runner/network needs, or carefully restricted authorized IP ranges on a public API endpoint.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q18.** How do you manage Kubernetes secrets? | • **Answer:** I would keep secret credentials out of Docker images and Terraform commits, use restricted Kubernetes Secrets and approved Sealed Secrets manifests.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q19.** How do you manage database persistence? | • **Answer:** The current PostgreSQL workload runs in Kubernetes with a managed-csi 5Gi PVC, not as Azure Database for PostgreSQL provisioned by Terraform.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q20.** How do you design probes and rollouts? | • **Answer:** I would configure real FastAPI readiness, liveness and startup endpoints and a RollingUpdate strategy that maintains required availability.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |

**Summary:** AKS nodes use VNet subnet addresses while Pods use overlay Pod CIDR addresses. I would size subnet surge capacity and distinguish DNS from data-plane connectivity.

### Cornell page 5 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q21.** How do you enforce PDB and node upgrade capacity? | • **Answer:** I would set a PDB aligned with healthy replica requirements, validate AKS node surge capacity and ensure subnet/IP/quota headroom.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q22.** How do you handle an OOMKilled backend? | • **Answer:** I would confirm the termination reason and inspect requests, limits and process requirements before changing resource settings.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q23.** How do you enforce Pod runtime security? | • **Answer:** I would set non-root execution, disable privilege escalation, drop capabilities, apply RuntimeDefault seccomp and use read-only root filesystems where supported.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q24.** How do you promote Dev releases to Production? | • **Answer:** I would save the approved image digest and security evidence from the CI run, deploy and test it in Dev, then require authorized Production environment approval.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q25.** What is a secure Helm rollback strategy? | • **Answer:** I would use Helm 3 --atomic for automatic failed-upgrade recovery and a documented manual rollback to a verified healthy revision when needed.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |

**Summary:** I would set a PDB aligned with healthy replica requirements, validate AKS node surge capacity and ensure subnet/IP/quota headroom.

### Cornell page 6 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q26.** How do you prevent concurrent Helm changes? | • **Answer:** I would choose one deployment controller and serialize modifications to a release.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q27.** How do you handle emergency Production hotfixes? | • **Answer:** I would branch from the deployed Production commit, not unreleased main, apply the smallest change and preserve mandatory security checks and emergency approvals.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q28.** How do you design the DevSecOps incident response? | • **Answer:** I would classify whether the incident is source compromise, dependency vulnerability, image tampering, identity leak or runtime authorization issue.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q29.** How does image signing fit the architecture? | • **Answer:** I would sign ACR image digests with trusted identity and verify provenance claims before Production promotion as an optional enterprise enhancement.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q30.** What would you do if ACR tags were overwritten? | • **Answer:** I would use immutable digest references and protect approved release manifests from deletion or tag mutations.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |

**Summary:** I would choose one deployment controller and serialize modifications to a release.

### Cornell page 7 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q31.** How do you migrate Azure DevOps CD to GitHub Actions? | • **Answer:** I would inventory pipeline behavior, Terraform backend, identities, Helm releases and checks.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q32.** What is the platform engineering layer? | • **Answer:** I would publish tested templates for FastAPI, Vite, Terraform and Helm and document ownership in Backstage.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q33.** How do you design team ownership? | • **Answer:** I would use GitHub teams, CODEOWNERS, protected rulesets and scoped Azure DevOps connections.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q34.** How do you handle Terraform drift? | • **Answer:** I would compare current managed infrastructure with a reviewed Terraform plan and investigate out-of-band changes.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q35.** How do you handle disaster recovery for infrastructure? | • **Answer:** I would define recovery of Terraform state, infrastructure config, ACR image artifacts and persistent PostgreSQL data.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |

**Summary:** I would inventory pipeline behavior, Terraform backend, identities, Helm releases and checks.

### Cornell page 8 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q36.** How do you design cost optimization? | • **Answer:** I would select suitable AKS node sizes and autoscaling policies, control Dev environment lifecycle, optimize storage and image retention and review Azure resource sizing.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q37.** How would you explain architecture to leadership? | • **Answer:** I would present the delivery path, trust boundaries, major risks, recovery options and measurable outcomes in simple language.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q38.** How do you handle architecture decision records? | • **Answer:** I would create short ADRs describing context, alternatives, decision, risks and validation.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q39.** How do you review a deployment architecture end to end? | • **Answer:** I would trace source PR to security evidence, image digest, Azure identity, Terraform environment, Helm release and public HTTP route.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |
| **Q40.** Design the enterprise ReleaseGuard platform. | • **Answer:** I would keep GitHub as source, Azure DevOps WIF pipelines for CI/CD, Terraform for networking/AKS/ACR and Helm for FastAPI, Vite/Nginx and PostgreSQL.<br>• **Fact:** Design for independently enforced source, pipeline, identity, infrastructure and artifact controls; verify the intended state before… |

**Summary:** I would select suitable AKS node sizes and autoscaling policies, control Dev environment lifecycle, optimize storage and image retention and review Azure resource sizing.

### Cornell page 9 — Mock scenarios

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **M1.** Main branch bypasses required PR checks | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Identify ruleset exemptions; enforce active organization rulesets and narrowly controlled bypass.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M2.** Terraform apply runs from ADO and GitHub simultaneously | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Retain Blob lock, stop competing writers and migrate one authorized owner.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M3.** OIDC federated credential fails | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Compare issuer/subject/audience, then verify RBAC.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M4.** FastAPI security scan fails but image pushed | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Enforce explicit job dependencies and central publishing access.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M5.** ACR image digest differs between environments | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Build once; promote exact approved digest and validate runtime identity.<br>• **Fact:** Check approved source, identity and verified outcome. |

**Summary:** I would isolate the failed trust or delivery layer before making changes. Identify ruleset exemptions; enforce active organization rulesets and narrowly controlled bypass.

### Cornell page 10 — Mock scenarios

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **M6.** AKS ImagePullBackOff from private registry | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Check image exists, kubelet RBAC/ABAC and network path.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M7.** Istio HTTPRoute returns 503 | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Check backendRefs, Service selectors and EndpointSlices.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M8.** PostgreSQL pod on new node loses PVC | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Validate claim and CSI attach/zone before reusing storage.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M9.** Node upgrade stalls with PDB minAvailable | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Restore sufficient healthy replicas and surge capacity before draining.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M10.** Canary returns HTTP 500 after 10% traffic | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Set canary weight zero, verify stable and halt promotion.<br>• **Fact:** Check approved source, identity and verified outcome. |

**Summary:** I would isolate the failed trust or delivery layer before making changes. Check image exists, kubelet RBAC/ABAC and network path.

### Cornell page 11 — Mock scenarios

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **M11.** Untrusted PR builds malicious Dockerfile | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Isolate build runner and remove cloud secrets; enforce protected publish.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M12.** Prod release needs immediate hotfix | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Branch from deployed commit, run mandatory gates and backmerge.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M13.** Terraform plan proposes deleting AKS | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Stop apply, inspect drift/module refactors and protect state and resources.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M14.** Helm upgrade conflict between two pipelines | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Use one writer and concurrency ownership; recover Helm state safely.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M15.** Design full enterprise delivery for 50 services | • **Answer:** I would isolate the failed trust or delivery layer before making changes. Versioned source governance, central CI, WIF, digest promotion, IaC and least-privilege AKS.<br>• **Fact:** Check approved source, identity and verified outcome. |

**Summary:** I would isolate the failed trust or delivery layer before making changes. Isolate build runner and remove cloud secrets; enforce protected publish.

## Final Cornell recall

- **What?** Identify the expected mechanism.
- **How?** Name one enforcing control or command.
- **Proof?** Verify an observable result.
- **Truth boundary:** Distinguish implemented Dev features from proposed Production controls.

**Coverage:** 55 original questions/scenarios preserved as cues.
