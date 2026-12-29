# Priority 5 — Advanced Kubernetes & AKS Operations Interview Revision Guide

> **Cornell quick-revision format:** The **Cue** column is the interview question. **Notes** contain only two short bullets: the answer and one supporting fact or command. Review the cues without looking at the notes, then summarize each group aloud.
> **Experience boundary:** ReleaseGuard currently uses GitHub, Azure DevOps WIF, Terraform, ACR and Dev AKS for FastAPI, Vite/Nginx and PostgreSQL. Production and advanced enterprise controls are proposed unless verified. **Do not claim unimplemented work.**
> **Scope:** Interview prep only; no Monitoring / Observability / SRE. Existing mock grades are retained when recorded in question headings; unattempted mocks are not graded.

**Original guide context:** ReleaseGuard factual basis: Dev cluster `aks-devsecops-dev-ci` in `rg-devsecops-dev-ci` (Central India); GitHub source and Azure DevOps WIF pipelines; Terraform-managed Azure infrastructure; FastAPI backend, Vite/Nginx frontend and… Use: 40 questions (eight batches) + 15 scenario mock questions. Natural first-person spoken answer, precise why/how and minimal checks; mock not attempted or scored.

## Cornell cue-and-notes pages

### Cornell page 1 — Batch 1 — Q1–Q5

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q1.** Explain AKS control plane versus worker nodes. | • **Answer:** I would explain that Azure operates the AKS control plane, while application Pods run on worker nodes in managed node pools.<br>• **Fact:** Control plane managed does not mean no responsibility for workload or node settings. |
| **Q2.** What do AKS system and user node pools do? | • **Answer:** I would reserve the system node pool for critical Kubernetes system components and use user pools for application workloads where needed.<br>• **Fact:** System node pools have AKS-supported constraints and should not be treated as arbitrary application-only pools. |
| **Q3.** How do requests and limits influence scheduling? | • **Answer:** I would size requests using observed application needs and apply suitable limits. Scheduler placement uses requests and available allocatable node resources rather than limits.<br>• **Fact:** Cluster Autoscaler cannot fit a Pod on a node type that lacks the required allocatable resources. |
| **Q4.** Explain node selectors, affinity and tolerations. | • **Answer:** I would use node selectors for basic label matching and affinity for more expressive placement rules. Tolerations allow scheduling on tainted nodes but do not themselves force placement there.<br>• **Fact:** Required affinity and taints can cause Pending even when other nodes are idle. |
| **Q5.** What are taints and tolerations? | • **Answer:** I would taint dedicated node pools to repel unrelated workloads and add matching tolerations only to approved applications.<br>• **Fact:** Tolerating a taint does not guarantee selection of that node. |

**Cornell summary:** I would explain that Azure operates the AKS control plane, while application Pods run on worker nodes in managed node pools.

### Cornell page 2 — Batch 2 — Q6–Q10

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q6.** How do you troubleshoot a Pending Pod? | • **Answer:** I would describe the Pod and inspect Events for insufficient CPU/memory, PVC binding, affinity or taint conflicts.<br>• **Fact:** Pending is a scheduling state, not an application runtime crash. |
| **Q7.** How do you handle CrashLoopBackOff? | • **Answer:** I would inspect previous container logs, exit codes, probes, environment configuration, mounts and resource constraints.<br>• **Fact:** CrashLoopBackOff is a backoff state, not the root-cause diagnosis. |
| **Q8.** How does HPA differ from Cluster Autoscaler? | • **Answer:** HPA adjusts the number of Pods based on configured resource or custom metrics, while Cluster Autoscaler adjusts node counts based on scheduling needs.<br>• **Fact:** Autoscaling cannot compensate for unsatisfiable scheduling constraints. |
| **Q9.** What does a PodDisruptionBudget enforce? | • **Answer:** I would define a PDB to preserve minimum application availability during voluntary evictions, such as node drains.<br>• **Fact:** minAvailable 2 with 3 healthy replicas limits voluntary disruption to one at a time. |
| **Q10.** What is maxSurge in an AKS node pool upgrade? | • **Answer:** I would configure an AKS node pool upgrade surge capacity where supported and ensure extra nodes can be provisioned in the subnet and subscription quota.<br>• **Fact:** AKS node surge and Deployment RollingUpdate maxSurge are distinct features. |

**Cornell summary:** I would describe the Pod and inspect Events for insufficient CPU/memory, PVC binding, affinity or taint conflicts.

### Cornell page 3 — Batch 3 — Q11–Q15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q11.** What are Deployment rollout maxUnavailable and maxSurge? | • **Answer:** I would set these based on availability requirements and capacity. For three backend replicas needing all three healthy, maxUnavailable 0 and maxSurge 1 or 2 allows new Pods before old ones are removed.<br>• **Fact:** PDBs mostly govern voluntary evictions; Deployment rollout constraints are separate. |
| **Q12.** How do startup, readiness and liveness probes differ? | • **Answer:** I would use startup to accommodate initialization, readiness to keep unready Pods out of Service endpoints and liveness to restart irrecoverably stuck containers.<br>• **Fact:** Missing readiness can send traffic too early; overly aggressive liveness can cause restart loops. |
| **Q13.** How would you troubleshoot HTTP 503 through Istio Gateway? | • **Answer:** I would trace Internet to public LB, Azure-managed Istio Gateway, HTTPRoute, Service and EndpointSlices. I would verify route backend name/port, Service selector and ready endpoints.<br>• **Fact:** ReleaseGuard uses public SLB → managed Istio Gateway → HTTPRoute, not a mandatory dual public/internal LB chain. |
| **Q14.** Explain HTTPRoute path matching for frontend and backend. | • **Answer:** I would route /api to FastAPI and / to the frontend, respecting path precedence and the chart's port mapping.<br>• **Fact:** HTTPRoute backendRefs must name a real Service and its exposed service port. |
| **Q15.** What causes a Service to have no endpoints? | • **Answer:** I would compare Service selector labels with Pod labels and check endpoint readiness. For ReleaseGuard, selector app: backend will not match Pod label app: releaseguard-backend.<br>• **Fact:** A healthy Pod with mismatched labels can remain unreachable through its Service. |

**Cornell summary:** I would set these based on availability requirements and capacity.

### Cornell page 4 — Batch 4 — Q16–Q20

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q16.** How does Azure CNI Overlay networking work? | • **Answer:** I would explain that Pod IPs come from a separate Pod CIDR and are routed through Azure networking, while nodes use VNet addresses.<br>• **Fact:** DNS success doesn't prove overlay data-plane connectivity. |
| **Q17.** How do NSGs and Kubernetes NetworkPolicies differ? | • **Answer:** I would use NSGs to control Azure subnet or NIC traffic and Kubernetes NetworkPolicies to control supported Pod traffic at the cluster networking layer.<br>• **Fact:** An NSG is not a substitute for a Pod-level NetworkPolicy. |
| **Q18.** What is private AKS versus public API server? | • **Answer:** A private AKS cluster uses private API connectivity, while a public API endpoint can be restricted with authorized IP ranges.<br>• **Fact:** Public application ingress does not require a public Kubernetes API endpoint. |
| **Q19.** How do you troubleshoot an ACR ImagePullBackOff? | • **Answer:** I would inspect Pod events to distinguish missing manifest, bad registry credentials, insufficient kubelet permissions and network denial.<br>• **Fact:** Build pipeline identity used for pushing is not the kubelet's identity for pulling. |
| **Q20.** What is the purpose of CSI and PVCs? | • **Answer:** I would use a StorageClass and PVC to decouple a workload's storage request from the physical Azure disk.<br>• **Fact:** ReadWriteOnce semantics and zone placement matter to storage-backed Pod scheduling. |

**Cornell summary:** I would explain that Pod IPs come from a separate Pod CIDR and are routed through Azure networking, while nodes use VNet addresses.

### Cornell page 5 — Batch 5 — Q21–Q25

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q21.** How do you debug PVC Pending? | • **Answer:** I would inspect PVC events, requested access mode, storage class and provisioning limits. I would verify availability-zone compatibility with the scheduled Pod and confirm the CSI driver is healthy.<br>• **Fact:** WaitForFirstConsumer can delay binding until a Pod is scheduled. |
| **Q22.** How do you protect secrets in AKS? | • **Answer:** I would avoid hardcoding credentials in images or Terraform code.<br>• **Fact:** Kubernetes Secrets are not automatically safe simply because they are base64 encoded. |
| **Q23.** How do you use RBAC for AKS workloads? | • **Answer:** I would apply least-privilege Kubernetes Roles and RoleBindings to service accounts and restrict cluster-wide roles.<br>• **Fact:** Azure identity role assignments and Kubernetes RBAC authorize different operations. |
| **Q24.** How would you troubleshoot a failed Helm upgrade? | • **Answer:** I would inspect Helm status and history, current Deployment spec, Pod events and readiness. With Helm 3 --atomic, a failed upgrade can restore the last healthy revision.<br>• **Fact:** Do not run arbitrary repeated Helm upgrades during operation-in-progress or unstable state. |
| **Q25.** How do you prevent concurrent Helm upgrades? | • **Answer:** I would serialize all pipelines writing a given Helm release and ensure there is one authorized deployment owner.<br>• **Fact:** Independent GitHub and Azure DevOps deployment systems can conflict even when each has its own lock. |

**Cornell summary:** I would inspect PVC events, requested access mode, storage class and provisioning limits.

### Cornell page 6 — Batch 6 — Q26–Q30

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q26.** How do you operate multiple AKS environments? | • **Answer:** I would separate Dev and Production through explicit Terraform, identity, access and deployment configurations.<br>• **Fact:** Do not claim a Production cluster has been deployed if it is only planned. |
| **Q27.** How do you enforce non-root containers in AKS? | • **Answer:** I would use a non-root Docker USER, securityContext runAsNonRoot, allowPrivilegeEscalation false and dropped capabilities.<br>• **Fact:** Rootless Docker Engine and non-root container processes are not the same feature. |
| **Q28.** How do resource quotas and LimitRanges work? | • **Answer:** I would use ResourceQuota to cap namespace aggregate resource consumption and LimitRanges to apply or constrain per-container requests and limits.<br>• **Fact:** Quotas can block Pod admission even when nodes have free capacity. |
| **Q29.** How do you handle node drain with strict availability? | • **Answer:** I would inspect Deployment replicas, readiness, PDB and spare node capacity before draining. If three replicas need minimum two healthy, I would avoid proceeding when only two are ready.<br>• **Fact:** PDB protects voluntary eviction; forceful deletion can undermine availability. |
| **Q30.** What does a proper AKS upgrade plan look like? | • **Answer:** I would check supported Kubernetes versions, compatibility, add-on constraints and quotas. I would validate Dev upgrades with surge capacity, PDBs and readiness before approving Production.<br>• **Fact:** AKS upgrades are not generally reversible by downgrading the cluster. |

**Cornell summary:** I would separate Dev and Production through explicit Terraform, identity, access and deployment configurations.

### Cornell page 7 — Batch 7 — Q31–Q35

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q31.** How do you check container architecture compatibility? | • **Answer:** I would inspect node architecture and the container image manifest list before deploying. An ARM64 image from a Mac may fail on AMD64 AKS with exec format error.<br>• **Fact:** Exec format error can also indicate a bad executable or shebang. |
| **Q32.** What are DaemonSets and when would you use them? | • **Answer:** A DaemonSet places a Pod on each eligible node, often for node-level infrastructure workloads.<br>• **Fact:** DaemonSet Pods have special drain treatment. |
| **Q33.** How does a StatefulSet differ from a Deployment? | • **Answer:** I would use Deployments for stateless FastAPI and Nginx replicas, and consider StatefulSets for PostgreSQL when stable Pod identity and storage association are required.<br>• **Fact:** Stateful identity is not the same as replication, failover or backup. |
| **Q34.** How do you troubleshoot CoreDNS failures? | • **Answer:** I would first test resolution of a known Kubernetes Service from an affected Pod.<br>• **Fact:** DNS lookup success and TCP/HTTP reachability are different. |
| **Q35.** How would you isolate namespaces and teams? | • **Answer:** I would combine namespace-scoped RBAC, quotas, network policies and controlled service accounts. Teams would use standardized Helm release templates rather than shared cluster-admin permissions.<br>• **Fact:** Namespaces alone are organizational boundaries, not automatic strong network isolation. |

**Cornell summary:** I would inspect node architecture and the container image manifest list before deploying. An ARM64 image from a Mac may fail on AMD64 AKS with exec format error.

### Cornell page 8 — Batch 8 — Q36–Q40

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q36.** How would you restrict AKS egress? | • **Answer:** I would document required Azure and third-party destinations and apply the compatible Azure Firewall, NAT or network-policy architecture.<br>• **Fact:** Egress restrictions without required dependencies can break image pulls and identity auth. |
| **Q37.** How would you migrate workload configuration between clusters? | • **Answer:** I would keep Terraform cluster provisioning and Helm application configuration versioned.<br>• **Fact:** A Helm deployment is not a complete database migration. |
| **Q38.** How would you design safe canary deployments in AKS? | • **Answer:** I would deploy a separate canary workload, use supported Istio Gateway routing weights and validate the canary against release acceptance criteria.<br>• **Fact:** Traffic splitting needs installed gateway/route support and explicit route weights. |
| **Q39.** What are the most common AKS operational failure classes? | • **Answer:** I would categorize issues into scheduling, image pull, container runtime, networking, storage, identity and rollout readiness.<br>• **Fact:** A 503 might be Gateway, HTTPRoute, Service or zero endpoints; don't jump to restarting Pods. |
| **Q40.** Design ReleaseGuard end-to-end AKS architecture. | • **Answer:** I would use Terraform to provision Azure networking, ACR and AKS, with Azure DevOps WIF for controlled CI/CD access.<br>• **Fact:** Current working environment is Dev; distinguish proposed Production practices and avoid claiming private API or extra internal… |

**Cornell summary:** I would document required Azure and third-party destinations and apply the compatible Azure Firewall, NAT or network-policy architecture.

### Cornell page 9 — Part B — 15 strict scenario mock questions and study answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M1.** Pending Pod requests 4 CPUs on 2-vCPU nodes | • **Answer:** I would inspect scheduling events and determine that no node type can fit a 4-CPU Pod. Adding more 2-vCPU nodes does not solve per-node capacity.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |
| **M2.** Service returns 503 due to selector mismatch | • **Answer:** I would inspect HTTPRoute, Service and EndpointSlices and confirm endpoints are empty despite healthy Pods.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |
| **M3.** HTTPRoute references wrong service port | • **Answer:** I would compare backendRefs to existing Service names and ports, correct the route configuration and validate Gateway route acceptance plus Service endpoints.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |
| **M4.** AKS overlay inter-node timeout | • **Answer:** I would separate DNS from data-plane connectivity, test Pod-to-Pod and Service traffic across nodes, and inspect Azure CNI Overlay components, NSGs and relevant network-policy settings.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |
| **M5.** Readiness failure stalls rolling update | • **Answer:** I would inspect the new Pod's readiness and startup failures, Deployment conditions and PDB. I would correct the workload or resource issue before forcing evictions, preserving minimum healthy replicas.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |

**Cornell summary:** I would inspect scheduling events and determine that no node type can fit a 4-CPU Pod. Adding more 2-vCPU nodes does not solve per-node capacity.

### Cornell page 10 — Part B — 15 strict scenario mock questions and study answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M6.** AKS node upgrade stalled by PDB | • **Answer:** I would verify the available healthy replicas and PDB allowed disruptions, ensure new capacity and readiness, then resume the upgrade.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |
| **M7.** Backend repeatedly OOMKilled | • **Answer:** I would inspect terminated.reason OOMKilled, application usage and runtime limits, then correct application memory needs or resource sizes.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |
| **M8.** AKS cannot pull ACR image | • **Answer:** I would inspect events and verify ACR image existence and the kubelet identity's scoped pull rights. I would separately check registry networking and use Terraform to adjust authorized permissions.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |
| **M9.** PostgreSQL PVC stuck Pending | • **Answer:** I would inspect PVC events and storage class provisioning, access modes, zone requirements and CSI driver state.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |
| **M10.** Unhealthy backend routes traffic too early | • **Answer:** I would add a real FastAPI readiness endpoint and configure Kubernetes readiness and startup probes. I would keep traffic off the new Pod until ready, then validate rollout availability.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |

**Cornell summary:** I would verify the available healthy replicas and PDB allowed disruptions, ensure new capacity and readiness, then resume the upgrade.

### Cornell page 11 — Part B — 15 strict scenario mock questions and study answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M11.** Two pipelines deploy same Helm release | • **Answer:** I would establish single-writer release ownership and pipeline-level concurrency control shared across writers.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |
| **M12.** AKS private API unreachable from hosted agent | • **Answer:** I would verify runner network path to the API server and use an approved connected runner or supported private access architecture.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |
| **M13.** Production canary has HTTP 500 | • **Answer:** I would set canary HTTPRoute traffic weight to zero, confirm stable handles all traffic, inspect the canary deployment and prevent promotion.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |
| **M14.** Node pool update fails due to insufficient subnet IPs | • **Answer:** I would inspect AKS surge settings and VNet subnet available addresses and quotas, confirm networking mode, and modify Terraform-based capacity before retrying.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |
| **M15.** Design highly available AKS platform | • **Answer:** I would provision and govern AKS with Terraform, deploy by Helm digest through protected pipelines and use Gateway API to route workloads.<br>• **Fact:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect. |

**Cornell summary:** I would establish single-writer release ownership and pipeline-level concurrency control shared across writers.

## Last-minute Cornell recall

- **Cause:** Name the failing layer, not only the symptom.
- **Control:** State the precise YAML, IAM, Terraform, Docker, Helm or Kubernetes mechanism that enforces the fix.
- **Proof:** Give one command or observable result that confirms success.
- **ReleaseGuard:** Distinguish current Dev implementation from proposed Production and platform governance.

**Coverage:** 55 original question/scenario cues retained (Q: 40, M: 15). The former long prose and large example blocks were deliberately replaced with concise Cornell notes. GitHub PR diff preserves the original for reference.
