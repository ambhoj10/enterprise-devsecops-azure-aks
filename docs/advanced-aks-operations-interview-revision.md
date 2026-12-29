# Priority 5 — Advanced Kubernetes & AKS Operations Interview Revision Guide

> **ReleaseGuard factual basis:** Dev cluster `aks-devsecops-dev-ci` in `rg-devsecops-dev-ci` (Central India); GitHub source and Azure DevOps WIF pipelines; Terraform-managed Azure infrastructure; FastAPI backend, Vite/Nginx frontend and PostgreSQL with managed-csi 5Gi PVC; public Standard Load Balancer → Azure-managed Istio Gateway → Gateway API HTTPRoute → Kubernetes Services and Pods. Do **not** describe an extra internal LB chain as mandatory. Proposed Production features and sample commands should not be represented as already implemented.
>
> **Use:** 40 questions (eight batches) + 15 scenario mock questions. Natural first-person spoken answer, precise why/how and minimal checks; mock **not attempted or scored**. No monitoring, observability or SRE topics.

## Part A — 40 preparation questions

## Batch 1 — Q1–Q5

### Q1. Explain AKS control plane versus worker nodes.

**Spoken answer:** “I would explain that Azure operates the AKS control plane, while application Pods run on worker nodes in managed node pools. I would use Terraform to configure the cluster and appropriate node pools. I would debug scheduling and Pod behavior at the node level without assuming SSH access is always appropriate.”

**Why/how:** Control plane managed does not mean no responsibility for workload or node settings.

**Minimal command / configuration:**

```text
kubectl get nodes -o wide
```

### Q2. What do AKS system and user node pools do?

**Spoken answer:** “I would reserve the system node pool for critical Kubernetes system components and use user pools for application workloads where needed. I would configure taints, labels and resource sizing to achieve predictable placement. I would validate pool mode before changing scheduling policies.”

**Why/how:** System node pools have AKS-supported constraints and should not be treated as arbitrary application-only pools.

**Minimal command / configuration:**

```text
az aks nodepool list -g rg-devsecops-dev-ci --cluster-name aks-devsecops-dev-ci -o table
```

### Q3. How do requests and limits influence scheduling?

**Spoken answer:** “I would size requests using observed application needs and apply suitable limits. Scheduler placement uses requests and available allocatable node resources rather than limits. I would avoid assigning a 4-vCPU request to a 2-vCPU node and expecting autoscaling alone to fix it.”

**Why/how:** Cluster Autoscaler cannot fit a Pod on a node type that lacks the required allocatable resources.

**Minimal command / configuration:**

```text
kubectl describe pod <pending-pod> -n <namespace>
```

### Q4. Explain node selectors, affinity and tolerations.

**Spoken answer:** “I would use node selectors for basic label matching and affinity for more expressive placement rules. Tolerations allow scheduling on tainted nodes but do not themselves force placement there. I would validate Pod constraints together with capacity and topology.”

**Why/how:** Required affinity and taints can cause Pending even when other nodes are idle.

**Minimal command / configuration:**

```text
kubectl get nodes --show-labels
```

### Q5. What are taints and tolerations?

**Spoken answer:** “I would taint dedicated node pools to repel unrelated workloads and add matching tolerations only to approved applications. I would still use node affinity to positively select the intended pool. I would check for NoSchedule and NoExecute effects during scheduling diagnosis.”

**Why/how:** Tolerating a taint does not guarantee selection of that node.

**Minimal command / configuration:**

```text
kubectl describe node <node>
```

## Batch 2 — Q6–Q10

### Q6. How do you troubleshoot a Pending Pod?

**Spoken answer:** “I would describe the Pod and inspect Events for insufficient CPU/memory, PVC binding, affinity or taint conflicts. I would compare requests to real node allocatable resources and available pools. I would fix the cause in Helm or Terraform rather than retry deployment blindly.”

**Why/how:** Pending is a scheduling state, not an application runtime crash.

**Minimal command / configuration:**

```text
kubectl get pods -n <namespace>; kubectl describe pod <pod> -n <namespace>
```

### Q7. How do you handle CrashLoopBackOff?

**Spoken answer:** “I would inspect previous container logs, exit codes, probes, environment configuration, mounts and resource constraints. I would distinguish application startup failure from OOMKilled and probe-triggered restarts. I would repair the underlying cause and verify a stable rollout.”

**Why/how:** CrashLoopBackOff is a backoff state, not the root-cause diagnosis.

**Minimal command / configuration:**

```text
kubectl logs <pod> -n <namespace> --previous; kubectl describe pod <pod> -n <namespace>
```

### Q8. How does HPA differ from Cluster Autoscaler?

**Spoken answer:** “HPA adjusts the number of Pods based on configured resource or custom metrics, while Cluster Autoscaler adjusts node counts based on scheduling needs. I would ensure Pods have valid requests and sensible HPA scaling ranges. HPA won't make a Pod fit an undersized node instance.”

**Why/how:** Autoscaling cannot compensate for unsatisfiable scheduling constraints.

**Minimal command / configuration:**

```text
kubectl get hpa -A; kubectl get nodes
```

### Q9. What does a PodDisruptionBudget enforce?

**Spoken answer:** “I would define a PDB to preserve minimum application availability during voluntary evictions, such as node drains. A PDB is not a guarantee against involuntary node or Pod failures. I would test PDB behavior with replica counts and rollout configuration.”

**Why/how:** minAvailable 2 with 3 healthy replicas limits voluntary disruption to one at a time.

**Minimal command / configuration:**

```text
kubectl get pdb -n <namespace>
```

### Q10. What is maxSurge in an AKS node pool upgrade?

**Spoken answer:** “I would configure an AKS node pool upgrade surge capacity where supported and ensure extra nodes can be provisioned in the subnet and subscription quota. I would check PDBs, readiness and actual drain progress. A failed replacement Pod can prevent eviction of remaining Pods.”

**Why/how:** AKS node surge and Deployment RollingUpdate maxSurge are distinct features.

**Minimal command / configuration:**

```text
az aks nodepool show -g rg-devsecops-dev-ci --cluster-name aks-devsecops-dev-ci -n <pool> --query upgradeSettings
```

## Batch 3 — Q11–Q15

### Q11. What are Deployment rollout maxUnavailable and maxSurge?

**Spoken answer:** “I would set these based on availability requirements and capacity. For three backend replicas needing all three healthy, maxUnavailable 0 and maxSurge 1 or 2 allows new Pods before old ones are removed. Readiness gates traffic eligibility and rollout progress.”

**Why/how:** PDBs mostly govern voluntary evictions; Deployment rollout constraints are separate.

**Minimal command / configuration:**

```text
kubectl rollout status deployment/releaseguard-backend -n <namespace>
```

### Q12. How do startup, readiness and liveness probes differ?

**Spoken answer:** “I would use startup to accommodate initialization, readiness to keep unready Pods out of Service endpoints and liveness to restart irrecoverably stuck containers. For FastAPI, I would avoid making liveness depend on transient PostgreSQL failures. Probe paths must be real endpoints.”

**Why/how:** Missing readiness can send traffic too early; overly aggressive liveness can cause restart loops.

**Minimal command / configuration:**

```text
kubectl describe pod <pod> -n <namespace>
```

### Q13. How would you troubleshoot HTTP 503 through Istio Gateway?

**Spoken answer:** “I would trace Internet to public LB, Azure-managed Istio Gateway, HTTPRoute, Service and EndpointSlices. I would verify route backend name/port, Service selector and ready endpoints. A Service with zero endpoints often explains a 503 even if the Gateway is reachable.”

**Why/how:** ReleaseGuard uses public SLB → managed Istio Gateway → HTTPRoute, not a mandatory dual public/internal LB chain.

**Minimal command / configuration:**

```text
kubectl get gateway,httproute,svc,endpointslices -A
```

### Q14. Explain HTTPRoute path matching for frontend and backend.

**Spoken answer:** “I would route /api to FastAPI and / to the frontend, respecting path precedence and the chart's port mapping. I would verify HTTPRoute references actually resolve to matching Kubernetes Services. I would test both routes after rollout.”

**Why/how:** HTTPRoute backendRefs must name a real Service and its exposed service port.

**Minimal command / configuration:**

```text
kubectl describe httproute <route> -n <namespace>
```

### Q15. What causes a Service to have no endpoints?

**Spoken answer:** “I would compare Service selector labels with Pod labels and check endpoint readiness. For ReleaseGuard, selector app: backend will not match Pod label app: releaseguard-backend. I would correct the Helm template to keep labels consistent.”

**Why/how:** A healthy Pod with mismatched labels can remain unreachable through its Service.

**Minimal command / configuration:**

```text
kubectl get pods --show-labels -n <namespace>; kubectl get endpointslices -n <namespace>
```

## Batch 4 — Q16–Q20

### Q16. How does Azure CNI Overlay networking work?

**Spoken answer:** “I would explain that Pod IPs come from a separate Pod CIDR and are routed through Azure networking, while nodes use VNet addresses. I would inspect node-to-node connectivity, CNI status and relevant network rules if a frontend-to-backend Service connection times out. I would avoid expecting Pod IPs to be VNet IPs.”

**Why/how:** DNS success doesn't prove overlay data-plane connectivity.

**Minimal command / configuration:**

```text
kubectl get nodes -o wide; kubectl get pods -o wide -n <namespace>
```

### Q17. How do NSGs and Kubernetes NetworkPolicies differ?

**Spoken answer:** “I would use NSGs to control Azure subnet or NIC traffic and Kubernetes NetworkPolicies to control supported Pod traffic at the cluster networking layer. Both must be validated with the cluster's actual policy engine. I would define needed egress to ACR and platform endpoints.”

**Why/how:** An NSG is not a substitute for a Pod-level NetworkPolicy.

**Minimal command / configuration:**

```text
az network nsg list -g rg-devsecops-dev-ci -o table
```

### Q18. What is private AKS versus public API server?

**Spoken answer:** “A private AKS cluster uses private API connectivity, while a public API endpoint can be restricted with authorized IP ranges. I would choose based on security requirements and ensure Azure DevOps runners can reach the cluster API. I would distinguish customer application ingress from cluster API access.”

**Why/how:** Public application ingress does not require a public Kubernetes API endpoint.

**Minimal command / configuration:**

```text
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query '{private:apiServerAccessProfile.enablePrivateCluster,authorized:apiServerAccessProfile.authorizedIpRanges}'
```

### Q19. How do you troubleshoot an ACR ImagePullBackOff?

**Spoken answer:** “I would inspect Pod events to distinguish missing manifest, bad registry credentials, insufficient kubelet permissions and network denial. I would verify the image digest and AKS kubelet identity's ACR authorization. I would apply fixes through approved infrastructure automation.”

**Why/how:** Build pipeline identity used for pushing is not the kubelet's identity for pulling.

**Minimal command / configuration:**

```text
kubectl describe pod <pod> -n <namespace>; az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query identityProfile.kubeletidentity.objectId
```

### Q20. What is the purpose of CSI and PVCs?

**Spoken answer:** “I would use a StorageClass and PVC to decouple a workload's storage request from the physical Azure disk. ReleaseGuard PostgreSQL uses a managed-csi class and a 5Gi PVC in the Dev design. I would validate binding, mount permissions and volume attachment before database startup.”

**Why/how:** ReadWriteOnce semantics and zone placement matter to storage-backed Pod scheduling.

**Minimal command / configuration:**

```text
kubectl get pvc,pv,storageclass -A
```

## Batch 5 — Q21–Q25

### Q21. How do you debug PVC Pending?

**Spoken answer:** “I would inspect PVC events, requested access mode, storage class and provisioning limits. I would verify availability-zone compatibility with the scheduled Pod and confirm the CSI driver is healthy. I would fix storage configuration rather than deleting important volumes.”

**Why/how:** WaitForFirstConsumer can delay binding until a Pod is scheduled.

**Minimal command / configuration:**

```text
kubectl describe pvc <pvc> -n <namespace>
```

### Q22. How do you protect secrets in AKS?

**Spoken answer:** “I would avoid hardcoding credentials in images or Terraform code. For ReleaseGuard I would use the existing Kubernetes Secret and Sealed Secrets deployment approach, carefully restricting Secret read access and key custody. I would validate that Helm never prints secret values in logs.”

**Why/how:** Kubernetes Secrets are not automatically safe simply because they are base64 encoded.

**Minimal command / configuration:**

```text
kubectl get secret releaseguard-postgresql-auth -n <namespace> -o name
```

### Q23. How do you use RBAC for AKS workloads?

**Spoken answer:** “I would apply least-privilege Kubernetes Roles and RoleBindings to service accounts and restrict cluster-wide roles. A workload needing to query one namespace should not receive cluster-admin. I would separately consider Azure RBAC and workload identity boundaries.”

**Why/how:** Azure identity role assignments and Kubernetes RBAC authorize different operations.

**Minimal command / configuration:**

```text
kubectl auth can-i get pods --as=system:serviceaccount:<ns>:<sa> -n <ns>
```

### Q24. How would you troubleshoot a failed Helm upgrade?

**Spoken answer:** “I would inspect Helm status and history, current Deployment spec, Pod events and readiness. With Helm 3 --atomic, a failed upgrade can restore the last healthy revision. I would confirm rollback actually returned service availability and preserve the failed release evidence.”

**Why/how:** Do not run arbitrary repeated Helm upgrades during operation-in-progress or unstable state.

**Minimal command / configuration:**

```text
helm history <release> -n <namespace>; helm status <release> -n <namespace>
```

### Q25. How do you prevent concurrent Helm upgrades?

**Spoken answer:** “I would serialize all pipelines writing a given Helm release and ensure there is one authorized deployment owner. I would avoid canceling an upgrade mid-operation and reject stale release candidates. I would verify Helm history after any interrupted run.”

**Why/how:** Independent GitHub and Azure DevOps deployment systems can conflict even when each has its own lock.

**Minimal command / configuration:**

```text
helm status <release> -n <namespace>
```

## Batch 6 — Q26–Q30

### Q26. How do you operate multiple AKS environments?

**Spoken answer:** “I would separate Dev and Production through explicit Terraform, identity, access and deployment configurations. I would promote the same image digest through environment approvals, not rebuild it. I would validate changes in Dev before Production and protect rollback artifacts.”

**Why/how:** Do not claim a Production cluster has been deployed if it is only planned.

**Minimal command / configuration:**

```text
helm upgrade --install <release> <chart> -n <namespace> --values <env-values>
```

### Q27. How do you enforce non-root containers in AKS?

**Spoken answer:** “I would use a non-root Docker USER, securityContext runAsNonRoot, allowPrivilegeEscalation false and dropped capabilities. I would apply Pod Security Standards where practical. I would test filesystem access and runtime health before rollout.”

**Why/how:** Rootless Docker Engine and non-root container processes are not the same feature.

**Minimal command / configuration:**

```text
kubectl get deployment <deploy> -n <ns> -o yaml
```

### Q28. How do resource quotas and LimitRanges work?

**Spoken answer:** “I would use ResourceQuota to cap namespace aggregate resource consumption and LimitRanges to apply or constrain per-container requests and limits. This prevents one team consuming all shared cluster capacity. I would check quota before diagnosing Pending Pods as autoscaler issues.”

**Why/how:** Quotas can block Pod admission even when nodes have free capacity.

**Minimal command / configuration:**

```text
kubectl describe resourcequota -n <namespace>
```

### Q29. How do you handle node drain with strict availability?

**Spoken answer:** “I would inspect Deployment replicas, readiness, PDB and spare node capacity before draining. If three replicas need minimum two healthy, I would avoid proceeding when only two are ready. I would resolve readiness problems, ensure surge capacity and then retry controlled eviction.”

**Why/how:** PDB protects voluntary eviction; forceful deletion can undermine availability.

**Minimal command / configuration:**

```text
kubectl drain <node> --ignore-daemonsets --delete-emptydir-data
```

### Q30. What does a proper AKS upgrade plan look like?

**Spoken answer:** “I would check supported Kubernetes versions, compatibility, add-on constraints and quotas. I would validate Dev upgrades with surge capacity, PDBs and readiness before approving Production. I would prepare a rollback/recovery plan appropriate to managed control-plane and node-pool upgrade constraints.”

**Why/how:** AKS upgrades are not generally reversible by downgrading the cluster.

**Minimal command / configuration:**

```text
az aks get-upgrades -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci -o table
```

## Batch 7 — Q31–Q35

### Q31. How do you check container architecture compatibility?

**Spoken answer:** “I would inspect node architecture and the container image manifest list before deploying. An ARM64 image from a Mac may fail on AMD64 AKS with exec format error. I would publish a tested linux/amd64 or multi-platform image.”

**Why/how:** Exec format error can also indicate a bad executable or shebang.

**Minimal command / configuration:**

```text
kubectl get nodes -o custom-columns=ARCH:.status.nodeInfo.architecture
```

### Q32. What are DaemonSets and when would you use them?

**Spoken answer:** “A DaemonSet places a Pod on each eligible node, often for node-level infrastructure workloads. I would apply strict privilege and node scheduling controls and avoid using DaemonSets for normal FastAPI replicas. I would inspect DaemonSets before node upgrades.”

**Why/how:** DaemonSet Pods have special drain treatment.

**Minimal command / configuration:**

```text
kubectl get daemonsets -A
```

### Q33. How does a StatefulSet differ from a Deployment?

**Spoken answer:** “I would use Deployments for stateless FastAPI and Nginx replicas, and consider StatefulSets for PostgreSQL when stable Pod identity and storage association are required. I would coordinate update and storage protection policies carefully. A StatefulSet does not by itself provide database high availability.”

**Why/how:** Stateful identity is not the same as replication, failover or backup.

**Minimal command / configuration:**

```text
kubectl get statefulset,deployment -n <namespace>
```

### Q34. How do you troubleshoot CoreDNS failures?

**Spoken answer:** “I would first test resolution of a known Kubernetes Service from an affected Pod. I would verify Service records, CoreDNS Pods/config and network reachability while determining whether the failure is cluster-wide or isolated. I would not assume every timeout is DNS.”

**Why/how:** DNS lookup success and TCP/HTTP reachability are different.

**Minimal command / configuration:**

```text
kubectl get pods -n kube-system -l k8s-app=kube-dns
```

### Q35. How would you isolate namespaces and teams?

**Spoken answer:** “I would combine namespace-scoped RBAC, quotas, network policies and controlled service accounts. Teams would use standardized Helm release templates rather than shared cluster-admin permissions. I would protect namespace ownership and privileged operations.”

**Why/how:** Namespaces alone are organizational boundaries, not automatic strong network isolation.

**Minimal command / configuration:**

```text
kubectl get rolebindings,networkpolicies -n <namespace>
```

## Batch 8 — Q36–Q40

### Q36. How would you restrict AKS egress?

**Spoken answer:** “I would document required Azure and third-party destinations and apply the compatible Azure Firewall, NAT or network-policy architecture. I would verify access to ACR, DNS and identity endpoints before tightening egress. I would test the actual Pod path after rollout.”

**Why/how:** Egress restrictions without required dependencies can break image pulls and identity auth.

**Minimal command / configuration:**

```text
kubectl exec <pod> -n <namespace> -- <approved-connectivity-test>
```

### Q37. How would you migrate workload configuration between clusters?

**Spoken answer:** “I would keep Terraform cluster provisioning and Helm application configuration versioned. I would reproduce namespaces, identities and storage requirements in the target cluster, then validate image digest and application behavior before switching traffic. Stateful data needs an explicit migration and consistency plan.”

**Why/how:** A Helm deployment is not a complete database migration.

**Minimal command / configuration:**

```text
helm template <release> <chart> --values <env-values>
```

### Q38. How would you design safe canary deployments in AKS?

**Spoken answer:** “I would deploy a separate canary workload, use supported Istio Gateway routing weights and validate the canary against release acceptance criteria. If failures appear, I would shift the canary weight to zero and restore the stable route. I would control promotion by image digest and rollback readiness.”

**Why/how:** Traffic splitting needs installed gateway/route support and explicit route weights.

**Minimal command / configuration:**

```text
kubectl get httproute -n <namespace> -o yaml
```

### Q39. What are the most common AKS operational failure classes?

**Spoken answer:** “I would categorize issues into scheduling, image pull, container runtime, networking, storage, identity and rollout readiness. I would use Pod events, endpoint state, cluster configuration and Helm release history to isolate the failing layer. I would prioritize safe service restoration before root-cause remediation.”

**Why/how:** A 503 might be Gateway, HTTPRoute, Service or zero endpoints; don't jump to restarting Pods.

**Minimal command / configuration:**

```text
kubectl get pods,svc,endpointslices,httproutes -A
```

### Q40. Design ReleaseGuard end-to-end AKS architecture.

**Spoken answer:** “I would use Terraform to provision Azure networking, ACR and AKS, with Azure DevOps WIF for controlled CI/CD access. I would deploy FastAPI, Nginx frontend and PostgreSQL via Helm, using the existing public SLB to Azure-managed Istio Gateway and HTTPRoutes for / and /api. I would add readiness, security contexts, identity isolation, persistent storage and a verified image-digest promotion process.”

**Why/how:** Current working environment is Dev; distinguish proposed Production practices and avoid claiming private API or extra internal load balancers are present.

**Minimal command / configuration:**

```text
Internet → Public SLB → managed Istio Gateway → HTTPRoute → Service → Pods
```

## Part B — 15 strict scenario mock questions and study answers

> **Evaluation when attempted:** technical accuracy 4, practical implementation 3, clarity/Lead judgment 3. **No scores yet**; study answers are examples rather than a graded transcript.

### M1. Pending Pod requests 4 CPUs on 2-vCPU nodes

**Interviewer:** Three nodes of 2 vCPU each, CA max 6, Pod requests 4 CPU and stays Pending.

**Model spoken answer:** “I would inspect scheduling events and determine that no node type can fit a 4-CPU Pod. Adding more 2-vCPU nodes does not solve per-node capacity. I would adjust workload requests based on needs or provision a suitably sized pool through Terraform.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M2. Service returns 503 due to selector mismatch

**Interviewer:** Service selects app: backend, while Pods label app: releaseguard-backend.

**Model spoken answer:** “I would inspect HTTPRoute, Service and EndpointSlices and confirm endpoints are empty despite healthy Pods. I would correct the Service selector in Helm so it matches the Pod labels and verify requests succeed.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M3. HTTPRoute references wrong service port

**Interviewer:** Route backendRefs name orders-api port 8080; actual Service releaseguard-backend port 8000.

**Model spoken answer:** “I would compare backendRefs to existing Service names and ports, correct the route configuration and validate Gateway route acceptance plus Service endpoints.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M4. AKS overlay inter-node timeout

**Interviewer:** Frontend on node1 cannot reach backend on node2, DNS resolves correctly.

**Model spoken answer:** “I would separate DNS from data-plane connectivity, test Pod-to-Pod and Service traffic across nodes, and inspect Azure CNI Overlay components, NSGs and relevant network-policy settings. I would avoid treating the symptom as application-only.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M5. Readiness failure stalls rolling update

**Interviewer:** Three backend replicas, min two available, new Pod never ready.

**Model spoken answer:** “I would inspect the new Pod's readiness and startup failures, Deployment conditions and PDB. I would correct the workload or resource issue before forcing evictions, preserving minimum healthy replicas.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M6. AKS node upgrade stalled by PDB

**Interviewer:** A node drain cannot evict Pod because minAvailable is unmet.

**Model spoken answer:** “I would verify the available healthy replicas and PDB allowed disruptions, ensure new capacity and readiness, then resume the upgrade. I would not bypass the PDB to force a production outage.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M7. Backend repeatedly OOMKilled

**Interviewer:** Requests 256Mi, limits 512Mi, exit code 137.

**Model spoken answer:** “I would inspect terminated.reason OOMKilled, application usage and runtime limits, then correct application memory needs or resource sizes. I would test the adjusted rollout in Dev before release.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M8. AKS cannot pull ACR image

**Interviewer:** Pod reports unauthorized pulling exact manifest.

**Model spoken answer:** “I would inspect events and verify ACR image existence and the kubelet identity's scoped pull rights. I would separately check registry networking and use Terraform to adjust authorized permissions.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M9. PostgreSQL PVC stuck Pending

**Interviewer:** Helm-created PostgreSQL Pod cannot obtain managed-csi volume.

**Model spoken answer:** “I would inspect PVC events and storage class provisioning, access modes, zone requirements and CSI driver state. I would preserve any existing data and correct claim or scheduling configuration.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M10. Unhealthy backend routes traffic too early

**Interviewer:** No readiness probe; Gateway sends traffic during warm-up.

**Model spoken answer:** “I would add a real FastAPI readiness endpoint and configure Kubernetes readiness and startup probes. I would keep traffic off the new Pod until ready, then validate rollout availability.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M11. Two pipelines deploy same Helm release

**Interviewer:** Azure DevOps and GitHub Actions start Helm upgrade concurrently.

**Model spoken answer:** “I would establish single-writer release ownership and pipeline-level concurrency control shared across writers. I would inspect Helm status, recover any interrupted operation and eliminate the conflicting deployment path.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M12. AKS private API unreachable from hosted agent

**Interviewer:** Cluster changed to private API; CI uses public Microsoft-hosted agent.

**Model spoken answer:** “I would verify runner network path to the API server and use an approved connected runner or supported private access architecture. I would avoid opening the cluster API publicly as a shortcut.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M13. Production canary has HTTP 500

**Interviewer:** Stable has 90%, canary 10%; canary returns errors.

**Model spoken answer:** “I would set canary HTTPRoute traffic weight to zero, confirm stable handles all traffic, inspect the canary deployment and prevent promotion. I would preserve the approved stable image digest.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M14. Node pool update fails due to insufficient subnet IPs

**Interviewer:** maxSurge node cannot provision under current subnet capacity.

**Model spoken answer:** “I would inspect AKS surge settings and VNet subnet available addresses and quotas, confirm networking mode, and modify Terraform-based capacity before retrying. I would not disable availability protections to force an upgrade.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

### M15. Design highly available AKS platform

**Interviewer:** Leadership asks for secure and safe Dev→Prod delivery.

**Model spoken answer:** “I would provision and govern AKS with Terraform, deploy by Helm digest through protected pipelines and use Gateway API to route workloads. I would enforce readiness, PDBs, resource requests, security contexts, least privilege and verified rollback while testing infrastructure changes in Dev first.”

**Lead-level checkpoint:** Identify the exact failing AKS component, one proof command, the safe corrective action and the availability effect.

## Part C — AKS quick reference

### Workload and scheduling

```bash
kubectl get nodes -o wide
kubectl get pods -A -o wide
kubectl describe pod <pod> -n <namespace>
kubectl get pdb,hpa -n <namespace>
kubectl get resourcequota,limitrange -n <namespace>
kubectl get pvc,pv,storageclass -A
```

### Gateway and network 503

```bash
kubectl get gateway,httproute -A
kubectl describe httproute <route> -n <namespace>
kubectl get svc,endpointslices -n <namespace>
kubectl get pods --show-labels -n <namespace>
kubectl get networkpolicy -n <namespace>
```

**ReleaseGuard ingress:** Internet → public Standard Load Balancer (static IP) → Azure-managed Istio Gateway → HTTPRoute `/` frontend and `/api` backend → ClusterIP Service → Pod. Zero ready Service endpoints or incorrect backendRefs can produce 503 responses.

### Availability-oriented Deployment configuration (illustrative)

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: releaseguard-backend
spec:
  replicas: 3
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 2
      maxUnavailable: 0
  selector:
    matchLabels:
      app: releaseguard-backend
  template:
    metadata:
      labels:
        app: releaseguard-backend
    spec:
      terminationGracePeriodSeconds: 30
      containers:
        - name: backend
          image: acrdevsecopsdevci.azurecr.io/releaseguard-backend@sha256:<approved-digest>
          ports: [{containerPort: 8000}]
          resources:
            requests: {cpu: 250m, memory: 256Mi}
            limits: {cpu: "1", memory: 512Mi}
          readinessProbe:
            httpGet: {path: /health/ready, port: 8000}
            periodSeconds: 5
```

The health endpoint and deployment values are illustrative; require a real endpoint and matching Helm chart. Rollout maxUnavailable 0 does not guarantee absolute zero disruption in all failure modes.

### Helm recovery

```bash
helm history <release> -n <namespace>
helm status <release> -n <namespace>
helm rollback <release> <healthy-revision> -n <namespace> --wait --timeout 5m
kubectl rollout status deployment/releaseguard-backend -n <namespace> --timeout=300s
```

### Node pool infrastructure

```bash
az aks get-upgrades -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci -o table
az aks nodepool list -g rg-devsecops-dev-ci --cluster-name aks-devsecops-dev-ci -o table
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query identityProfile.kubeletidentity.objectId -o tsv
```

## Part D — Lead-level distinctions

| Confused concepts | Correct distinction |
|---|---|
| HPA versus Cluster Autoscaler | HPA changes Pod count; CA changes node count to enable schedulable Pods |
| Node pool maxSurge versus Deployment maxSurge | AKS VM surge capacity versus new application Pods during rolling update |
| PDB versus Deployment strategy | PDB protects voluntary disruptions; rollout strategy constrains Deployment updates |
| Readiness versus liveness | Readiness gates traffic; liveness can restart a container |
| Public app versus public cluster API | External ingress accessibility is independent of AKS API exposure |
| Kubernetes RBAC versus Azure RBAC | Kubernetes API authorization versus Azure resource authorization |
| Docker volumes versus PVCs | Local Docker storage versus Kubernetes-managed persistent volume claims |
| DNS resolution versus connectivity | Successful lookup does not prove working Service/Pod data-plane traffic |

## Official references

- [AKS documentation](https://learn.microsoft.com/en-us/azure/aks/)
- [AKS node pools](https://learn.microsoft.com/en-us/azure/aks/create-node-pools)
- [Kubernetes scheduling](https://kubernetes.io/docs/concepts/scheduling-eviction/)
- [Kubernetes probes](https://kubernetes.io/docs/concepts/configuration/liveness-readiness-startup-probes/)
- [Gateway API](https://gateway-api.sigs.k8s.io/)
- [Kubernetes security contexts](https://kubernetes.io/docs/tasks/configure-pod-container/security-context/)

**Git discipline after PR merge:** `git switch main && git pull --ff-only origin main && git status && git log -1 --oneline`.
