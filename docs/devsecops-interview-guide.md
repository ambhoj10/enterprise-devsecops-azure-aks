# Enterprise DevSecOps — Interview Guide

**Architecture companion:** [Enterprise DevSecOps Architecture & Operations Handbook](architecture-operations-handbook.md). Consult that for diagrams, exact resource names, source paths, release flows, operational evidence and current limitations; use this guide for questions and scenario answers.

**Version 0.5 | Lead DevSecOps Engineer preparation | Current status: 23 December 2026**

Use these as interview talking points, not memorized scripts. Structure answers as **decision → implementation → evidence → limitation / trade-off**. This is a personal Azure DevSecOps lab, **not employment production experience**. The Dev AKS infrastructure, backend/frontend pipelines, ACR integration, Helm-based application delivery and public ingress have been implemented and checked. Security gate enforcement and controlled recovery scenarios are next. Azure Monitor was removed, self-hosted monitoring is paused, and Prod is not deployed. Earlier phase Q&A below records what was true at that phase; use this current snapshot when answering today.


## Current Lead DevSecOps interview narrative — evidence-based

**Two-minute answer:** "I built a personal Azure DevSecOps lab to model enterprise delivery workflows. GitHub holds the application and Terraform code; Azure DevOps pipelines authenticate to Azure with Workload Identity Federation. Terraform plans run from `main` and require an environment approval before applying the saved plan. I deployed AKS with restricted public API ranges, Azure CNI Overlay/Cilium, Azure RBAC and identities; Helm delivers a FastAPI backend, Vite-built frontend and PostgreSQL. ACR holds build-ID-tagged images, and separate CD pipelines validate and deploy those images. I verified the application pods and public gateway. I am now auditing the existing CI security controls, strengthening the gates and running controlled rollback and incident scenarios. This is a Dev lab, not a production organization migration." Adapt only after verifying individual details.

**What I can substantiate now:** Azure DevOps WIF and Terraform approval pipeline; AKS, ACR and ingress; Sealed Secrets controller; backend and frontend CI; independent Helm-based CD; live pod-status and resource-usage checks. **What I cannot yet claim:** organization-wide security ownership, fully enforced SAST/SCA/secret and image gates, signed artifact promotion, automated remediation, completed rollback drills, monitoring dashboards, or a deployed Prod environment.

### Scenario questions for the next practical exercises

**Q: How would you decide whether a security scan should block a release?** Identify finding source and confidence, severity, exploitability, reachability and business risk. Define the PR/main gate separately, handle false positives with time-bound reviewed exceptions, and demonstrate a failing plus a corrected build. **Current truth:** committed backend/frontend Trivy image scans use `--severity HIGH,CRITICAL --exit-code 0`, which produces a report without failing the job. A blocker is planned, not implemented.

**Q: How do you trace a vulnerability to a production-like deployment?** Start with Git commit and Azure DevOps build ID, scan report, container image tag/digest in ACR, CD run parameters, Helm release history and Pod image ID. Compare a fixed rebuild and deployed result. **Exercise pending:** capture a complete, reproducible trace with sanitized links and logs.

**Q: An AKS rollout fails readiness. What do you do?** Review `kubectl rollout status`, `describe pod`, events, container logs, readiness probe, Service selectors, DNS, dependencies and database connectivity; determine whether to fix forward or revert to the last known-good Helm revision. Preserve evidence of user impact and recovery time. **Exercise pending:** induce a controlled failure in Dev and verify rollback.

**Q: Explain AKS authorized IP range management.** Dev `main.tf` passes `var.aks_authorized_ip_ranges` into the AKS module; the Azure DevOps Terraform pipeline reads `AKS_AUTHORIZED_IP_RANGES` from `vg-terraform-dev-common`. A separate literal `allowed_ip_ranges` under the Key Vault module is **not** the AKS API setting. The local plan can differ if variable inputs differ; the CI saved plan is the review point.

**Q: Why did you remove Azure Monitor?** We deployed the Log Analytics Workspace, Container Insights and a DCR/DCRA, then observed healthy agents without confirmed ingestion. For this cost-conscious Dev lab we chose not to extend Azure monitoring and removed it through approved Terraform PR #59. Live checks confirmed `omsagent.enabled=false`, DCR/DCRA and workspace absent, and `ama-logs` Pods gone. Open-source Prometheus/Grafana were considered but explicitly paused. **Trade-off:** we currently lack a persistent metrics/log dashboard; `kubectl top`, Pod status, logs and events are still available for on-demand diagnostics.

**Q: What would you standardize as a Lead DevSecOps Engineer?** Shared templates for quality and security controls, policy severity thresholds, immutable artifact provenance, WIF rather than persistent client secrets, environment approvals, audited exceptions, rollback runbooks, measurable DORA delivery indicators and cross-team ownership. Separate your **proposed operating model** from controls actually deployed in this lab.

### Required evidence before making stronger claims

| Topic | Evidence needed | Current level |
|---|---|---|
| Blocking security gates | Failed and successful pipeline runs, finding disposition | Not yet demonstrated |
| Release provenance | Commit → CI build → ACR digest → CD/Helm revision | Partly implemented; full trace pending |
| Release rollback | Deliberate failure, rollback command / pipeline, health recheck | Pending |
| Incident recovery | Initial symptoms, investigation, root cause, prevention | Pending |
| Governance | RBAC matrix, approval checks, exception process | Partially implemented; review pending |
| Monitoring | Dashboard evidence | Paused, not deployed |

### Lead-level storytelling template

Answer: **problem and impact → architecture decision → actual implementation → measurable/testable evidence → trade-off and next improvement**. Never represent a hypothetical incident, production deployment or organizational responsibility as work completed in this lab. If drawing on actual CGI/other employment experience, label that separately and accurately.

## Phase 1 — Architecture and design

**1. Explain your project.** I built an enterprise-style personal DevSecOps lab using GitHub, Azure DevOps YAML, Terraform, AKS, ACR and Key Vault. I have implemented WIF-secured provisioning, approval-gated Terraform, backend/frontend CI and Helm-based deployment to AKS, and verified running ReleaseGuard workloads. Security gate enforcement and rollback drills are next; monitoring is paused.

**2. Why Azure DevOps rather than GitHub Actions?** Both are capable. I chose Azure DevOps for service connections, environment approvals and resource-level governance while keeping GitHub as the source of truth.

**3. Why design Dev and Prod together?** Designing address ranges, modules, identities and state boundaries together avoids rework. I deploy Dev first to control cost and risk; Prod is not provisioned.

**4. How do you isolate environments?** The design uses separate Terraform state containers and environment-specific infrastructure. Dev has its own VNet and resource group. Prod networking and credentials are planned, not deployed. This lab still shares the bootstrap state storage account.

**5. How do you control costs?** I configured an INR 2,000 monthly Azure budget, minimized Dev resources, deployed one AKS system node and stop the cluster between testing sessions. Budget alerts are not a spending cap and stopped clusters can still have billable resources.

**6. Describe the Dev network.** VNet `10.10.0.0/16`, AKS subnet `10.10.1.0/24`, pod CIDR `10.100.0.0/16`, service CIDR `10.200.0.0/16` and DNS service IP `10.200.0.10`. The cluster uses Azure CNI Overlay with Cilium.

## Phase 2 — Terraform bootstrap

**7. What is Terraform bootstrapping?** Creating the shared foundation that later deployments depend on: resource group, state storage, containers, permissions, management lock and budget.

**8. How do you create a backend that does not exist?** Initialize the bootstrap stack with local state, deploy the storage backend, validate RBAC, then migrate with `terraform init -migrate-state`.

**9. Why remote state?** It centralizes infrastructure state and supports coordination, locking, backup/recovery features and controlled CI execution.

**10. How does Azure state locking work?** The Terraform Azure Blob backend uses a blob lease to protect against concurrent state changes.

**11. How is state secured?** The lab uses Microsoft Entra authentication, scoped data-plane RBAC, encryption, blob versioning and soft delete, and avoids shared storage keys. Public endpoint access remains a documented Dev exception.

**12. Why separate state containers?** Bootstrap, Dev and future Prod have different lifecycles and access scopes. Separate containers limit accidental cross-environment operations, although sharing one storage account is not full isolation.

**13. What if Terraform apply fails halfway?** Check the error, actual resources and current state; fix the underlying problem and generate a new plan. Do not blindly repeat state modifications or delete resources.

**14. How do you detect drift?** `terraform plan` refreshes provider data and compares real infrastructure against desired configuration. Unexpected updates or deletions require investigation.

**15. Why commit `.terraform.lock.hcl`?** It locks provider selections and verified checksums so local macOS and CI Linux environments use consistent provider packages.

**16. Is your backend production-ready?** Not yet. Public networking, private agent access, diagnostic coverage and recovery exercises remain hardening work.

## Phase 3 — Azure DevOps and pipeline security

**17. What is Workload Identity Federation (WIF)?** It enables Azure DevOps to authenticate to Azure with short-lived OIDC federation rather than a stored client secret.

**18. How does WIF authenticate?** Azure DevOps supplies an OIDC token. Microsoft Entra validates the configured issuer, subject and audience and exchanges the token for Azure access credentials.

**19. Authentication versus authorization?** WIF establishes who the pipeline is; Azure RBAC determines which resources and actions it can access.

**20. Which permissions did the bootstrap pipeline use?** Contributor on the bootstrap resource group, Storage Blob Data Contributor for its state container and Cost Management Reader at subscription scope. The bootstrap pipeline is plan-only.

**21. Why is Contributor insufficient for Terraform Blob state access?** Azure management-plane Contributor does not automatically grant blob data-plane permissions needed to read/write state or acquire blob leases.

**22. Why Microsoft-hosted agents?** They provide clean, managed execution without maintaining self-hosted runners. Private-only AKS operations will require a suitable connectivity model later.

**23. Variable Groups versus Key Vault?** Variable Groups share pipeline settings and protected values. Key Vault offers a dedicated secret store and secret lifecycle controls. WIF eliminates the need for a stored Azure service-principal secret in this workflow.

**24. Explain the bootstrap pipeline.** A manual, protected-main, plan-only pipeline checks Terraform formatting, runs reporting-only Trivy, authenticates using WIF, initializes remote state, validates and plans. It does not apply the bootstrap stack.

**25. How do you restrict unauthorized branches?** GitHub protects `main`; Azure DevOps Branch control checks on the relevant service connection and variable group restrict use of protected resources independently of editable YAML.

**26. What is defense in depth in your pipeline?** GitHub rules, manual trigger constraints, Azure DevOps resource checks, environment approvals, WIF and scoped Azure RBAC reinforce one another.

**27. How did you test the branch protection?** A main run passed both checks, while a temporary non-main test branch failed resource checks before execution. The test branch was removed without merging.

**28. How did you fix cross-platform provider checksum errors?** Generate lock file metadata for both architectures, using `terraform providers lock -platform=darwin_arm64 -platform=linux_amd64`, commit it through a PR and rerun from main.

**29. Why did local and pipeline Terraform plans previously differ?** The pipeline's budget notification input differed from local values. Aligning the configuration resolved that unexpected change.

**30. Why Trivy?** It offers IaC and container security scanning in the toolchain. The current Terraform pipeline reports IaC findings rather than blocking deployments; container image scanning is a later phase.

**31. Does the pipeline block vulnerability findings?** No. The current Trivy configuration uses `--exit-code 0`, intentionally reporting findings for the Dev lab. Blocking security gates are deferred.

## Phase 4 — Dev infrastructure, AKS and Kubernetes

**32. Which Azure services did you deploy in Dev?** Resource group, VNet, AKS subnet and NSG, ACR Basic, Key Vault Standard, dedicated AKS control-plane managed identity and an AKS cluster. Terraform manages these resources.

**33. How is Terraform Dev state organized?** Dev uses Azure Blob Storage in account `stdevsecopstfstate1234`, container `dev`, state key `dev.tfstate`. Bootstrap state remains separate.

**34. How did you structure the Terraform project?** Environment root configuration under `terraform/environments/dev` composes reusable modules for networking, ACR, Key Vault and AKS. This separates environment-specific values from common resource logic.

**35. What AKS configuration did you choose?** AKS v1.36.6, Free management tier, one Standard_D4s_v3 Ubuntu system node, Azure CNI Overlay plus Cilium, restricted public API, Microsoft Entra Azure RBAC, Azure Policy, OIDC and Workload Identity.

**36. Why Azure CNI Overlay?** It separates pod addressing from VNet subnet addressing, reducing consumption of VNet IP addresses while preserving Azure networking integration. I selected Cilium as the data plane and network policy engine.

**37. What does Cilium provide?** A Kubernetes networking/data-plane and policy implementation using eBPF capabilities. In my cluster, its agent and operator were both verified running. I have not yet validated application-specific network policies.

**38. Why was AKS configured with one system node?** It keeps Dev simpler and lower-cost. It is not a high-availability production configuration; node failure and maintenance can interrupt workloads.

**39. How did you restrict the Kubernetes API?** The Dev cluster has a public API endpoint with explicitly authorized client CIDR ranges supplied through a Terraform input. It does not permit `0.0.0.0/0`. Production is planned to use private connectivity.

**40. Why use a dedicated AKS managed identity?** It gives the AKS control plane an explicit Azure principal and a clear permission boundary. The identity has `Network Contributor` only on the required AKS subnet.

**41. Why does AKS need Network Contributor on its subnet?** The control plane must perform network operations related to cluster integration. The role was provisioned before AKS creation using a Terraform dependency.

**42. How did you limit permissions for the Terraform pipeline?** The Dev WIF principal has Contributor on the Dev resource group. For the subnet role assignment, it has condition-limited RBAC Administrator permissions restricted to assigning the required Network Contributor role to the specific AKS identity. This is narrower than unrestricted subscription-level Owner.

**43. How does the Dev Terraform pipeline work?** The `terraform-dev` pipeline is manual and main-only. `plan` validates and previews; `apply` saves and publishes a plan, waits for the `terraform-dev-apply` environment approval, and then applies the exact saved plan using WIF.

**44. Why apply a saved plan?** It ensures the reviewed plan is the artifact being applied rather than recomputing an unchecked set of changes after approval. Plan validity and external state changes still require care.

**45. What was the final AKS creation plan?** After the AKS identity existed, the plan showed `2 to add, 0 to change, 0 to destroy`: subnet Network Contributor assignment and AKS cluster.

**46. What caused the `Invalid number literal` Terraform error?** The Azure DevOps variable held a plain CIDR, while Terraform expected `list(string)`. The shell task needed to format it as a JSON/HCL-compatible list before exporting `TF_VAR_aks_authorized_ip_ranges`.

**47. What was the fix for the authorized-IP variable?** The Plan task used:

```bash
export TF_VAR_aks_authorized_ip_ranges="$(printf '["%s"]' "$AKS_AUTHORIZED_IP_RANGES")"
```

The Azure DevOps variable remains a plain `/32` CIDR; Terraform receives a one-element list.

**48. What is the difference between AKS control-plane identity and Kubernetes user authorization?** The control-plane managed identity operates against Azure infrastructure. My signed-in Entra user authenticates to the Kubernetes API but separately needs Azure Kubernetes RBAC permissions to list or manage Kubernetes resources.

**49. Why did `kubectl get nodes` return `Forbidden`?** `kubelogin` successfully authenticated me, but my user lacked the Azure Kubernetes RBAC role required for cluster-scoped `nodes` access. This was authorization failure, not a network failure.

**50. How did you resolve that `Forbidden` error?** I assigned my Entra user `Azure Kubernetes Service RBAC Cluster Admin` scoped only to the Dev AKS cluster, waited for RBAC propagation and retried `kubectl`. A narrower role would be preferable for application users.

**51. Is Azure subscription Owner the same as Kubernetes Cluster Admin?** No. Azure subscription or resource management access does not automatically provide Kubernetes data-plane permissions when AKS Azure RBAC authorization is enabled.

**52. What is `kubelogin` used for?** It provides Entra authentication for kubectl against managed Azure Kubernetes clusters. I installed it on macOS and converted my kubeconfig to Azure CLI login using `kubelogin convert-kubeconfig -l azurecli`.

**53. How did you verify AKS deployment?** `az aks show` returned provisioning `Succeeded`, power `Running`, Kubernetes `1.36.6`; Terraform state listed the AKS cluster and subnet role assignment.

**54. How did you verify Kubernetes health?** `kubectl get nodes -o wide` returned a single `Ready` node; `kubectl get pods -n kube-system` showed all 19 displayed system pods `Running` and fully ready.

**55. Which Kubernetes components did you observe?** Cilium agent/operator, Azure CNS, Azure Policy and webhook, Workload Identity webhook, CoreDNS, CSI Azure Disk/File, Metrics Server and Konnectivity components.

**56. Were any kube-system pod issues observed?** Two Workload Identity webhook pods each showed one prior restart but were `1/1 Running` during verification. Repeated restarts would warrant logs and event inspection; one historical restart is not proof of ongoing failure.

**57. How did you control AKS spend after testing?** I stopped the AKS cluster with `az aks stop` and verified its power state. Restarting is deliberate for future test sessions. Disks and other supporting services can still incur charges while stopped.

**58. Can you run `kubectl` against stopped AKS?** No, normal workload and API verification requires the cluster to be running. Azure control-plane management actions such as reviewing and assigning Azure RBAC can be done while it is stopped.

**59. Is ACR integrated with AKS yet?** No. ACR was deployed and its login server verified as a Terraform output, but image push, kubelet AcrPull assignment and application pull tests belong to the next milestone.

**60. What AKS security findings remain?** The recorded IaC scan had three findings: AZU-0040 (Azure Monitor/OMS diagnostics), AZU-0065 (restricted public rather than private API) and AZU-0067 (customer-managed disk encryption). They are open/deferred, not remediated.

**61. What changes would you make for Production?** Private API and agent connectivity, multi-node or multi-zone resilience, stricter human and workload RBAC, hardened observability/security gates, application network policies, controlled secret integration, tested recovery and separated production boundaries.
## Phase 5 — ReleaseGuard backend, Docker, PostgreSQL and Helm

### Q1. Explain the ReleaseGuard deployment architecture.

ReleaseGuard is a minimal FastAPI reference application used to demonstrate DevSecOps platform engineering. The backend runs in a Kubernetes Deployment, exposed internally through a ClusterIP Service. PostgreSQL runs as a StatefulSet with a persistent volume. Helm manages the database and backend independently, while Sealed Secrets provides the Kubernetes Secret containing database credentials.

The local environment uses Minikube. Azure AKS, ACR publishing and application CD are planned for a later phase.

### Q2. Why use a multi-stage Dockerfile?

A multi-stage build separates dependency installation from the final application runtime. The builder installs Python dependencies and the runtime copies only the required installed packages and application files. This reduces unnecessary build tooling in the runtime image and helps control image size and attack surface. The final container uses a non-root identity with UID/GID 10001.

### Q3. What is the difference between liveness and readiness probes?

A liveness probe determines whether Kubernetes should restart an unhealthy container. The ReleaseGuard `/health` endpoint checks application responsiveness.

A readiness probe determines whether a Pod should receive Service traffic. ReleaseGuard `/ready` queries PostgreSQL using `SELECT 1`; it returns HTTP 503 if the database is unavailable. Readiness failure removes the Pod from ready Service endpoints without necessarily restarting it.

### Q4. Why use a StatefulSet for PostgreSQL and a Deployment for FastAPI?

PostgreSQL requires stable storage and predictable Pod identity, so it uses a StatefulSet with a persistent volume claim. FastAPI is stateless and can be replaced or scaled through a Deployment. PostgreSQL persistence was verified by recreating its Pod and checking the retained test data.

### Q5. How does the backend connect to PostgreSQL?

Both applications run in the `releaseguard` namespace. The backend uses the internal DNS name `releaseguard-postgresql` on TCP port 5432. Database name and username are configured through environment variables. The password comes from the existing Kubernetes Secret `releaseguard-postgresql-auth` via `secretKeyRef`.

This avoids hardcoding plaintext credentials in the Helm chart.

### Q6. What problem does Sealed Secrets solve?

Plain Kubernetes Secrets are not safe to commit in plaintext-equivalent form because their data fields are merely base64 encoded. Sealed Secrets lets us commit an encrypted Kubernetes manifest that the controller can decrypt into a Secret inside the cluster.

The encryption key is associated with the controller. A manifest sealed for the local Minikube controller cannot automatically be decrypted by a separately installed controller on AKS. Key backup and lifecycle management need to be planned.

### Q7. Why maintain separate Helm releases?

PostgreSQL and FastAPI have different update and rollback requirements. We installed PostgreSQL using release name `releaseguard` and the backend using `releaseguard-api`. Distinct releases prevent one chart upgrade from deleting resources owned by the other release, and they permit independent lifecycle management.

### Q8. What is the purpose of ClusterIP Services?

ClusterIP provides internal Kubernetes networking without exposing the workloads directly to the public internet. ReleaseGuard uses one internal Service for its API and one for PostgreSQL. We used `kubectl port-forward` for local HTTP verification.

### Q9. What does imagePullPolicy IfNotPresent mean?

Kubernetes uses an image already present in the node's container runtime if it is available. For local testing, we loaded `releaseguard-backend:0.1.0` into Minikube and configured `IfNotPresent`. For AKS deployment, the delivery pipeline will publish the versioned application image to ACR and configure the deployment accordingly.

### Q10. Which container and Pod security controls were implemented?

The backend runs as a non-root user, disallows privilege escalation, drops Linux capabilities and uses the RuntimeDefault seccomp profile. CPU and memory requests and limits are also configured.

These controls reduce risk but do not establish complete production hardening.

### Q11. How did you verify the local deployment?

We verified that the backend Deployment was 1/1 Ready and the PostgreSQL Pod was Running. We then forwarded the backend ClusterIP Service to localhost and tested two HTTP endpoints. `/health` returned HTTP 200 with `{"status":"healthy"}`; `/ready` returned HTTP 200 with `{"status":"ready","database":"connected"}`. This demonstrated Service routing, API availability and working database connectivity.

### Q12. What would you do if the backend Pod was Running but not Ready?

Inspect the Pod with `kubectl describe pod`, check application logs, review readiness-probe failures and verify the PostgreSQL Service DNS, port and database credentials. Check whether the PostgreSQL Pod is healthy and whether the expected Secret and key exist. Avoid disabling readiness checks simply to make the Pod appear healthy.

### Q13. How would you troubleshoot CrashLoopBackOff?

Inspect `kubectl describe pod`, `kubectl logs --previous`, container exit codes, environment configuration, image architecture and security context. Determine whether the process exits because of missing configuration, insufficient resources, incompatible dependencies or an application failure. Correct the cause before redeploying.

### Q14. What security findings remain open?

Trivy reported image vulnerabilities, while scans of the PostgreSQL Helm configuration found HIGH misconfigurations involving container security controls and read-only root filesystem settings. These are documented technical debt, not resolved controls. The dedicated hardening phase will address them and establish automated security policies.

### Q15. What comes next in the DevSecOps lifecycle?

Implement automated quality and security gates using Ruff, Pytest, Docker build and Trivy in Azure DevOps. Follow that with ACR image publishing, versioned artifacts, Helm-based AKS deployment, environment approvals, rollback validation and observability. These are planned activities, not completed deployment evidence.

## Senior-level scenario follow-ups

**Scenario: The pipeline can create an AKS cluster but fails on role assignments.** Check whether its identity has `Microsoft.Authorization/roleAssignments/write` at the required scope, the role-assignment condition, the target principal ID and eventual consistency. Do not grant subscription Owner as a quick workaround.

**Scenario: `kubectl` times out instead of returning `Forbidden`.** Investigate API hostname resolution, authorized-IP allowlist, network/firewall path, current client public IP and kubeconfig context. `Forbidden` means the API was reached and authorization failed.

**Scenario: Your public IP changed.** Update the authorized CIDR through the pipeline input and approved Terraform change. Do not open access to all IPs or edit production infrastructure manually.

**Scenario: An approved saved Terraform plan becomes stale.** Do not force apply. Generate a fresh plan after inspecting the state or infrastructure changes, and use the normal approval flow.

**Scenario: A Cilium pod is not ready.** Inspect `kubectl describe pod`, logs, node readiness, CNI configuration and Kubernetes events. Confirm the underlying Azure node/network integration before changing configuration.

**Scenario: AKS is stopped but Azure costs continue.** Inspect billed services such as disks, load balancers, public IPs, container registry, Key Vault and state storage; budgets notify rather than enforce a hard cap.

**Why are branch checks outside YAML important?** A contributor can alter YAML in a branch, but independently controlled Azure DevOps resource checks can still block unauthorized usage.

**Does WIF eliminate all secrets?** No. It removes long-lived Azure client credentials from this flow, while application and third-party credentials still need appropriate secret management.

**Does a successful plan guarantee a successful apply?** No. Azure RBAC propagation, quota, API/provider behavior and changes after planning can still cause failures.

**Is this production-ready?** No. It is a Dev lab with verified infrastructure and application delivery. Production availability, private connectivity, consistent security gate enforcement and recovery testing remain future tasks.

## Useful commands to remember

```bash
# Check Terraform-managed Dev resources
terraform -chdir=terraform/environments/dev state list

# Obtain a Kubernetes context and use Azure CLI authentication
az aks get-credentials -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci
kubelogin convert-kubeconfig -l azurecli

# Verify node and Kubernetes system components while AKS is running
kubectl get nodes -o wide
kubectl get pods -n kube-system

# Control Dev AKS runtime and cost
az aks start -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci
az aks stop -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci

# Read AKS power and provisioning state
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci \
  --query '{State:provisioningState,Power:powerState.code}' -o table
```

## Revision technique

For each question, explain **why**, **how**, **proof**, and **trade-off**. ACR and container deployment are implemented; monitoring is paused and Prod is not provisioned. Never imply missing security gates or recovery exercises were completed. For exact module settings and decision history, consult `docs/devsecops-guide.md` and the committed Terraform/pipeline sources. Update this guide after the next verified milestone.
