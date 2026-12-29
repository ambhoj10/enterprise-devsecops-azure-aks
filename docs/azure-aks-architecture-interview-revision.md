# Azure Cloud & AKS Architecture — Lead DevOps Interview Revision Guide

> **Cornell quick-revision format:** The **Cue** column is the interview question. **Notes** contain only two short bullets: the answer and one supporting fact or command. Review the cues without looking at the notes, then summarize each group aloud.
> **Experience boundary:** ReleaseGuard currently uses GitHub, Azure DevOps WIF, Terraform, ACR and Dev AKS for FastAPI, Vite/Nginx and PostgreSQL. Production and advanced enterprise controls are proposed unless verified. **Do not claim unimplemented work.**
> **Scope:** Interview prep only; no Monitoring / Observability / SRE. Existing mock grades are retained when recorded in question headings; unattempted mocks are not graded.

**Original guide context:** Scope: Azure, AKS, Kubernetes, networking, identity, security, Terraform and release engineering. Excluded: Monitoring and observability.

## Cornell cue-and-notes pages

### Cornell page 1 — Priority review — four recurring weak areas

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q1.** A Deployment has 4 replicas, `maxUnavailable: 0`, `maxSurge: 2`. What happens during a healthy rolling update? | • **Answer:** The Deployment should maintain four available replicas while allowing up to two additional Pods, so as many as six Pods may temporarily exist.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q2.** Helm reports `UPGRADE FAILED: context deadline exceeded`, but the previous four Pods still serve traffic. Why? | • **Answer:** The new Pods did not become Ready before the Helm timeout, so Helm marked the upgrade failed even though the previous version was still available.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q3.** How do you configure automatic Helm rollback? | • **Answer:** I would first verify the Helm major version on the deployment agent. In Helm 3 I would use `helm upgrade --atomic --wait --timeout`, which rolls back a failed upgrade.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q4.** A replacement Pod takes 90 seconds to initialize. What should you change? | • **Answer:** I would confirm whether the startup delay is normal or caused by a defect before changing rollout settings.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q5.** Five desired replicas, `minAvailable: 4`, four Ready and one NotReady: how many voluntary evictions are allowed? | • **Answer:** The PDB currently allows zero voluntary disruptions because only four Pods are healthy and the minimum available count is four. `minAvailable` is the required healthy floor, not the permitted number of…<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |

**Cornell summary:** The Deployment should maintain four available replicas while allowing up to two additional Pods, so as many as six Pods may temporarily exist.

### Cornell page 2 — Priority review — four recurring weak areas

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q6.** AKS node pool `maxSurge: 2` added two nodes, but an upgrade remains blocked by the PDB. Why? | • **Answer:** Node pool `maxSurge` creates temporary worker-node capacity; it does not create healthy application replicas by itself.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q7.** What if the NotReady Pod cannot recover but there is spare cluster capacity? | • **Answer:** I would consider temporarily increasing the Deployment's desired replica count, provided that the application supports horizontal scaling.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q8.** How do `maxSurge` values differ between Deployment rolling updates and AKS node-pool upgrades? | • **Answer:** Deployment `maxSurge` controls additional application Pods during a Deployment rollout. AKS node-pool `maxSurge` controls temporary worker nodes during a node-image or Kubernetes node upgrade.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |

**Cornell summary:** Node pool `maxSurge` creates temporary worker-node capacity; it does not create healthy application replicas by itself.

### Cornell page 3 — Batch 1 — Azure networking, subnets, CNI and IP planning

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q9.** How do you calculate usable IPs for `/24`, `/25`, `/26` and `/27` Azure subnets? | • **Answer:** For IPv4, total addresses equal 2 raised to the power of 32 minus the prefix length. Azure reserves five addresses in each subnet.<br>• **Fact:** Azure reserves five IP addresses per subnet. |
| **Q10.** A cluster needs 45 nodes, eight upgrade surge nodes and ten spare node IPs. Is `/26` enough? | • **Answer:** We need 45 plus 8 plus 10, or 63 node addresses. A /26 subnet provides only 59 usable addresses after Azure reservations, so it is short by four.<br>• **Fact:** Azure reserves five IP addresses per subnet. |
| **Q11.** What is Azure CNI Overlay and how does it save VNet IP addresses? | • **Answer:** With Azure CNI Overlay, AKS worker nodes receive addresses from a VNet subnet while Pods receive addresses from a separate overlay CIDR.<br>• **Fact:** Azure reserves five IP addresses per subnet. |
| **Q12.** Why must Pod CIDR avoid overlapping an on-premises network or peered VNet? | • **Answer:** An overlap creates ambiguous addressing and can cause Pod traffic to be misrouted instead of reaching the intended external resource.<br>• **Fact:** Azure reserves five IP addresses per subnet. |

**Cornell summary:** For IPv4, total addresses equal 2 raised to the power of 32 minus the prefix length. Azure reserves five addresses in each subnet.

### Cornell page 4 — Batch 2 — AKS architecture and Kubernetes fundamentals

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q13.** What is the difference between the managed control plane and worker nodes? | • **Answer:** Azure operates the AKS control plane, including Kubernetes API management and core orchestration components.<br>• **Fact:** Follow name resolution → Service selector → EndpointSlice/ready endpoints → target port → network policy → Pod listener. |
| **Q14.** How are system and user node pools different? | • **Answer:** Both are AKS worker-node pools, but system pools are intended for critical Kubernetes system Pods such as CoreDNS.<br>• **Fact:** Distinguish voluntary evictions from involuntary failures, healthy replicas from desired replicas, and Pod surge from node-pool… |
| **Q15.** Does a Deployment guarantee high availability? | • **Answer:** A Deployment maintains a desired number of replicas using ReplicaSets, but that alone does not guarantee availability.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |

**Cornell summary:** Azure operates the AKS control plane, including Kubernetes API management and core orchestration components.

### Cornell page 5 — Batch 3 — Kubernetes Services and cross-node networking

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q16.** Compare ClusterIP, NodePort and LoadBalancer. | • **Answer:** ClusterIP gives a Kubernetes Service an internal stable endpoint for in-cluster communication.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |
| **Q17.** The frontend cannot reach backend Service DNS across nodes. How do you isolate the failure? | • **Answer:** I would first test DNS resolution to determine whether CoreDNS returns the expected ClusterIP. Next, I would test the ClusterIP and then a ready Pod IP, checking ports and EndpointSlices.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q18.** What do Service selectors and EndpointSlices do? | • **Answer:** A Service selector identifies the Pods that should receive traffic by matching their labels.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |

**Cornell summary:** ClusterIP gives a Kubernetes Service an internal stable endpoint for in-cluster communication.

### Cornell page 6 — Batch 4 — Public ingress, Istio Gateway, HTTPRoute and TLS

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q19.** Explain our chosen public AKS ingress path. | • **Answer:** Customers reach the application through a reserved Azure Public IP and Standard Load Balancer.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |
| **Q20.** `/api` returns HTTP 503 but the backend Service works directly. What do you check? | • **Answer:** I would prioritize Gateway and HTTPRoute configuration because the backend is already reachable internally.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |
| **Q21.** Where would you terminate TLS? | • **Answer:** For the proposed Istio Gateway architecture, I would normally configure an HTTPS listener and the appropriate certificate Secret for TLS termination at the Gateway.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |

**Cornell summary:** Customers reach the application through a reserved Azure Public IP and Standard Load Balancer.

### Cornell page 7 — Batch 5 — Azure identity, AKS RBAC and security

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q22.** How does Azure RBAC differ from Kubernetes RBAC? | • **Answer:** Azure RBAC controls permissions on Azure resources, such as the AKS resource group and registry. Kubernetes RBAC controls actions against Kubernetes API resources, including Pods in a namespace.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q23.** Why can Azure DevOps push to ACR while AKS Pods fail with ImagePullBackOff? | • **Answer:** The pipeline and AKS use separate identities and authorization paths. Azure DevOps may push using its WIF service connection, while AKS typically pulls using its kubelet managed identity.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q24.** A Pod gets `AADSTS70021` after changing ServiceAccount. What do you verify? | • **Answer:** This suggests the projected Kubernetes OIDC token does not match an Entra federated identity credential.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q25.** How do AKS Workload Identity and Azure DevOps WIF differ? | • **Answer:** Both use OIDC federation with Microsoft Entra, but they authenticate different workloads.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |

**Cornell summary:** Azure RBAC controls permissions on Azure resources, such as the AKS resource group and registry.

### Cornell page 8 — Batch 6 — Scaling, upgrades and availability

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q26.** How do HPA and Cluster Autoscaler work together? | • **Answer:** HPA adjusts application replicas based on configured workload metrics such as CPU utilization. The Kubernetes scheduler tries to place those replicas on eligible worker nodes.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q27.** What happens when `nodeSelector` matches no node-pool labels? | • **Answer:** The scheduler cannot place the Pod because no node satisfies its hard placement constraint. Adding more nodes with the same incorrect labels would not solve the issue.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q28.** How do you handle an AKS upgrade that is stuck draining nodes? | • **Answer:** I would inspect the node-drain failure and the application's PodDisruptionBudget before forcing any operation.<br>• **Fact:** Azure reserves five IP addresses per subnet. |

**Cornell summary:** HPA adjusts application replicas based on configured workload metrics such as CPU utilization. The Kubernetes scheduler tries to place those replicas on eligible worker nodes.

### Cornell page 9 — Batch 7 — Production AKS troubleshooting

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q29.** How do you troubleshoot `CrashLoopBackOff` after a Helm release? | • **Answer:** CrashLoopBackOff means the container repeatedly fails and Kubernetes backs off before restarting it.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q30.** How do you troubleshoot `OOMKilled` and exit code 137? | • **Answer:** OOMKilled indicates that the container was terminated due to an out-of-memory condition, with exit code 137 reflecting SIGKILL.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q31.** A Pod requests 4 CPUs but each node has 2 vCPUs. Will Cluster Autoscaler solve it? | • **Answer:** No, because no single node of the current SKU has enough allocatable CPU for a four-CPU Pod request. Adding more identical two-vCPU nodes cannot combine capacity to schedule that Pod.<br>• **Fact:** Distinguish voluntary evictions from involuntary failures, healthy replicas from desired replicas, and Pod surge from node-pool… |

**Cornell summary:** CrashLoopBackOff means the container repeatedly fails and Kubernetes backs off before restarting it.

### Cornell page 10 — Batch 8 — Enterprise design and production decisions

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q32.** When would you prefer private AKS over a public API with authorized IP ranges? | • **Answer:** For strict production control-plane exposure requirements, I would generally choose a private AKS API, while considering the complexity and operational cost of private connectivity.<br>• **Fact:** Azure reserves five IP addresses per subnet. |
| **Q33.** How would you design system, app and CPU-intensive node pools for availability? | • **Answer:** I would separate critical Kubernetes components into a system pool, general application Pods into a user pool, and CPU-intensive processing into a suitably sized dedicated user pool.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q34.** How would you isolate Dev and Prod Terraform state and deployment permissions? | • **Answer:** I would reuse infrastructure modules while maintaining separate Dev and Prod root configurations and independent remote states.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q35.** Production pipeline plans unexpected deletion while connected to Dev state. What is the safe response? | • **Answer:** I would stop the pipeline before apply and verify whether anything was already changed.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q36.** A production image has Critical/High vulnerabilities and a failed gate. What do you do? | • **Answer:** I would block the release by default because it violates our security policy. I would validate findings with development and security teams, prioritize fixes and rescan the corrected artifact.<br>• **Fact:** Separate Kubernetes desired-state configuration from actual scheduler and kubelet behavior. |

**Cornell summary:** For strict production control-plane exposure requirements, I would generally choose a private AKS API, while considering the complexity and operational cost of private connectivity.

### Cornell page 11 — Comprehensive expansion — additional questions from all eight topic batches

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q37.** What is the difference between an Azure VNet, subnet, NSG and route table? | • **Answer:** A VNet provides a private address space, and subnets divide that space for workloads with different requirements.<br>• **Fact:** Azure reserves five IP addresses per subnet. |
| **Q38.** How do NSGs and Azure Firewall differ? | • **Answer:** NSGs are distributed network security controls that filter traffic at subnet or network-interface scope.<br>• **Fact:** Azure reserves five IP addresses per subnet. |
| **Q39.** How would you design AKS outbound connectivity through NAT Gateway versus a firewall? | • **Answer:** NAT Gateway offers scalable outbound SNAT with predictable public IP addresses but is not a layer-seven security inspection platform.<br>• **Fact:** Azure reserves five IP addresses per subnet. |
| **Q40.** What is the difference between public and private AKS API access? | • **Answer:** A public AKS API endpoint can be restricted using authorized IP ranges, while a private cluster exposes its API over private networking.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |
| **Q41.** What do Azure's five reserved subnet addresses mean for an AKS node pool? | • **Answer:** Azure reserves five IPv4 addresses per subnet, so all nominal subnet addresses cannot be used by nodes.<br>• **Fact:** Azure reserves five IP addresses per subnet. |

**Cornell summary:** A VNet provides a private address space, and subnets divide that space for workloads with different requirements.

### Cornell page 12 — Comprehensive expansion — additional questions from all eight topic batches

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q42.** Which IP address ranges must be considered when planning Azure CNI Overlay? | • **Answer:** I would review the AKS node subnet, Pod CIDR, Kubernetes Service CIDR and DNS Service IP. I would also check peered VNets, VPN, ExpressRoute and on-premises networks for overlaps.<br>• **Fact:** Azure reserves five IP addresses per subnet. |
| **Q43.** What are the roles of a Pod, ReplicaSet and Deployment? | • **Answer:** A Pod is the smallest schedulable workload unit and can contain one or more tightly coupled containers.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q44.** When do you use StatefulSet instead of Deployment? | • **Answer:** A StatefulSet is useful for applications requiring stable Pod identities or ordered lifecycle and persistent volumes.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q45.** What happens when a worker node becomes NotReady? | • **Answer:** Kubernetes marks the node unhealthy and may eventually evict or replace eligible workloads according to its controllers and toleration settings.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q46.** How do labels, nodeSelector, affinity and taints/tolerations differ? | • **Answer:** Labels classify nodes and Pods, and nodeSelector is a simple hard rule that selects matching nodes. Node affinity offers more expressive required or preferred placement rules.<br>• **Fact:** Separate Kubernetes desired-state configuration from actual scheduler and kubelet behavior. |

**Cornell summary:** I would review the AKS node subnet, Pod CIDR, Kubernetes Service CIDR and DNS Service IP. I would also check peered VNets, VPN, ExpressRoute and on-premises networks for overlaps.

### Cornell page 13 — Comprehensive expansion — additional questions from all eight topic batches

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q47.** What is the difference between requests and limits? | • **Answer:** CPU and memory requests are primarily used by the scheduler to find a suitable node. Limits constrain runtime consumption, and exceeding a memory limit can lead to OOMKilled.<br>• **Fact:** Separate Kubernetes desired-state configuration from actual scheduler and kubelet behavior. |
| **Q48.** How do topology spread constraints improve zone resilience? | • **Answer:** Topology spread constraints control how matching Pods are distributed across eligible failure domains, such as Availability Zones.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q49.** What is the FQDN for a Kubernetes Service in another namespace? | • **Answer:** Within one namespace, a short Service name normally resolves using the Pod's DNS search path.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q50.** What is the difference between a Service port and targetPort? | • **Answer:** A Service port is the port clients connect to on the Service. targetPort identifies the listening port on the selected Pods.<br>• **Fact:** Follow name resolution → Service selector → EndpointSlice/ready endpoints → target port → network policy → Pod listener. |
| **Q51.** How can Ready Pods coexist with an empty Service EndpointSlice? | • **Answer:** Pod readiness and Service selection are separate checks. If Service selectors do not match labels on the Ready Pods, no eligible endpoints are registered.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |

**Cornell summary:** CPU and memory requests are primarily used by the scheduler to find a suitable node. Limits constrain runtime consumption, and exceeding a memory limit can lead to OOMKilled.

### Cornell page 14 — Comprehensive expansion — additional questions from all eight topic batches

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q52.** What does a Kubernetes NetworkPolicy control? | • **Answer:** A NetworkPolicy can restrict Pod ingress and egress for selected workloads when the installed networking implementation enforces it.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |
| **Q53.** How do you troubleshoot DNS resolution versus TCP connection problems? | • **Answer:** I would first run nslookup against the Service name from a diagnostic Pod. If DNS resolves, I would test the ClusterIP and then a ready Pod IP on the intended port.<br>• **Fact:** Follow name resolution → Service selector → EndpointSlice/ready endpoints → target port → network policy → Pod listener. |
| **Q54.** How can a public Vite frontend reach an internal FastAPI Service? | • **Answer:** A static frontend running in a user's browser cannot resolve a Kubernetes ClusterIP Service name.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |
| **Q55.** What is the difference between Gateway and HTTPRoute? | • **Answer:** A Gateway defines listener and traffic-entry configuration, while HTTPRoute defines HTTP matching rules and backend destinations.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |
| **Q56.** What do HTTPRoute Accepted and ResolvedRefs conditions indicate? | • **Answer:** Accepted indicates whether a route has been accepted by a parent Gateway under its rules. ResolvedRefs indicates whether referenced objects such as backend Services can be resolved.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |

**Cornell summary:** A NetworkPolicy can restrict Pod ingress and egress for selected workloads when the installed networking implementation enforces it.

### Cornell page 15 — Comprehensive expansion — additional questions from all eight topic batches

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q57.** How do you route / to a frontend and /api to a backend? | • **Answer:** I would define HTTPRoute path matches with the /api prefix targeting the backend Service and a / prefix targeting the frontend Service.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |
| **Q58.** Why use a reserved static Public IP for the Gateway-facing Load Balancer? | • **Answer:** A reserved static Public IP gives the application's external endpoint predictable addressing across supported service updates.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |
| **Q59.** How do readiness and Service endpoints affect Gateway traffic? | • **Answer:** The Gateway ultimately directs requests to Kubernetes Services, which depend on eligible backend endpoints.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |
| **Q60.** How do you investigate HTTPS failures at the Gateway? | • **Answer:** I would verify DNS and connectivity to the public endpoint, then check the Gateway HTTPS listener and the configured TLS certificate Secret.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |
| **Q61.** What are the differences between the AKS cluster managed identity and kubelet identity? | • **Answer:** The AKS cluster identity is used for supported Azure infrastructure operations such as managing associated cloud resources.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |

**Cornell summary:** I would define HTTPRoute path matches with the /api prefix targeting the backend Service and a / prefix targeting the frontend Service.

### Cornell page 16 — Comprehensive expansion — additional questions from all eight topic batches

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q62.** Which identity does an Azure DevOps pipeline use after WIF authentication? | • **Answer:** The pipeline obtains a federated credential token through its Azure DevOps service connection and exchanges it for Azure access under the configured Entra application or managed identity.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q63.** What is a Kubernetes Role versus ClusterRole? | • **Answer:** A Role defines permissions within one namespace, while a ClusterRole can define permissions for cluster-scoped resources or reusable rules.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q64.** What does the AKS workload identity Pod label actually do? | • **Answer:** The label azure.workload.identity/use: true is used by the workload identity admission webhook to mutate eligible Pods for federated token projection.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q65.** How would you deliver PostgreSQL credentials for a Kubernetes-hosted database? | • **Answer:** In our project PostgreSQL is deployed to Kubernetes through Helm, not created as an Azure managed database through Terraform.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q66.** How would you handle a managed Azure database password created by Terraform? | • **Answer:** I would prefer Entra-based passwordless authentication when the database service and application support it.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |

**Cornell summary:** The pipeline obtains a federated credential token through its Azure DevOps service connection and exchanges it for Azure access under the configured Entra application or managed…

### Cornell page 17 — Comprehensive expansion — additional questions from all eight topic batches

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q67.** What exactly triggers HPA scale-out? | • **Answer:** HPA uses supported metrics, such as CPU utilization relative to Pod CPU requests, to adjust the desired replica count.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q68.** Why can an HPA-created Pod remain Pending after Cluster Autoscaler runs? | • **Answer:** Autoscaler only helps if an eligible node pool can supply a node capable of hosting the Pod.<br>• **Fact:** Distinguish voluntary evictions from involuntary failures, healthy replicas from desired replicas, and Pod surge from node-pool… |
| **Q69.** When would you configure separate Cluster Autoscaler limits per node pool? | • **Answer:** Different node pools serve workloads with different cost and resilience profiles.<br>• **Fact:** Azure reserves five IP addresses per subnet. |
| **Q70.** How would you use a PodDisruptionBudget safely? | • **Answer:** A PDB protects a minimum healthy application capacity during voluntary disruptions such as node drains.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q71.** Why can a zone-redundant node pool still have an outage during zone failure? | • **Answer:** Nodes being distributed across zones does not mean application replicas are distributed evenly. It also does not guarantee the surviving zones have spare capacity.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |

**Cornell summary:** HPA uses supported metrics, such as CPU utilization relative to Pod CPU requests, to adjust the desired replica count.

### Cornell page 18 — Comprehensive expansion — additional questions from all eight topic batches

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q72.** What are maxUnavailable and maxSurge for a Deployment with five replicas? | • **Answer:** For maxUnavailable one, Kubernetes may temporarily allow only four available replicas during a rolling update. maxSurge two permits up to seven total Pods while updating a desired five-replica Deployment.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q73.** What is the first diagnostic step when a Pod is stuck Pending? | • **Answer:** I would describe the Pod and inspect scheduling events to identify the actual constraint.<br>• **Fact:** Distinguish voluntary evictions from involuntary failures, healthy replicas from desired replicas, and Pod surge from node-pool… |
| **Q74.** How do readiness, liveness and startup probes differ? | • **Answer:** Readiness determines whether a Pod should receive Service traffic.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q75.** Why should you use kubectl logs --previous during CrashLoopBackOff? | • **Answer:** A repeatedly crashing container may replace the active log context on each restart. The --previous flag retrieves logs from the prior terminated container instance when they are available.<br>• **Fact:** Separate Kubernetes desired-state configuration from actual scheduler and kubelet behavior. |
| **Q76.** What is the safe response to ImagePullBackOff during production release? | • **Answer:** I would inspect image references, tags, registry connectivity and Pod events before changing permissions.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |

**Cornell summary:** For maxUnavailable one, Kubernetes may temporarily allow only four available replicas during a rolling update. maxSurge two permits up to seven total Pods while updating a desired…

### Cornell page 19 — Comprehensive expansion — additional questions from all eight topic batches

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q77.** Why might a Pod be OOMKilled even though its CPU is low? | • **Answer:** CPU and memory are separate resource dimensions. The process can exceed its configured memory limit while using little CPU, causing OOMKilled.<br>• **Fact:** Separate Kubernetes desired-state configuration from actual scheduler and kubelet behavior. |
| **Q78.** How would you handle a Helm change that breaks backend-to-database connectivity? | • **Answer:** I would inspect the affected Pod events, logs, Service endpoints and database Secret references. I would check whether Helm changed hostnames, ports, credentials or required startup dependencies.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q79.** How do you separate Dev and Prod in a reusable Terraform module design? | • **Answer:** I would keep reusable resource modules separate from environment-specific root configurations and variables.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **Q80.** What is the difference between a Terraform saved plan and a fresh plan? | • **Answer:** A saved plan captures a specific proposed change based on the state and inputs used when it was created.<br>• **Fact:** WIF authenticates the operation, but Terraform backend settings choose which state is read or modified. |
| **Q81.** What should a production approval verify? | • **Answer:** The approver should validate the target environment, change scope, expected plan or release artifact, security results and rollback procedure.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |

**Cornell summary:** CPU and memory are separate resource dimensions. The process can exceed its configured memory limit while using little CPU, causing OOMKilled.

### Cornell page 20 — Comprehensive expansion — additional questions from all eight topic batches

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q82.** What is the difference between authentication, authorization and network reachability? | • **Answer:** Authentication proves the caller's identity, authorization determines which actions that identity may perform, and network reachability determines whether the destination can be contacted.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **Q83.** How do you enforce container vulnerability thresholds in CI/CD? | • **Answer:** I would run container scanning before release and configure explicit severity thresholds that produce a failing pipeline result when policy is violated.<br>• **Fact:** Separate Kubernetes desired-state configuration from actual scheduler and kubelet behavior. |
| **Q84.** What does an enterprise-ready Dev-to-Prod promotion pipeline require? | • **Answer:** I would build and scan an artifact once, then promote the same identified image through approved environments instead of rebuilding different binaries.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |

**Cornell summary:** Authentication proves the caller's identity, authorization determines which actions that identity may perform, and network reachability determines whether the destination can be…

### Cornell page 21 — Comprehensive mock interview — all 15 evaluated scenarios

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M1.** Node subnet capacity: 45 expected nodes, eight surge nodes, ten spare IPs; can /26 work? (Score: 9/10) | • **Answer:** The design requires 63 usable node addresses. Azure reserves five addresses in each subnet, so /26 offers only 59 usable IPs and cannot support this peak requirement.<br>• **Fact:** Azure reserves five IP addresses per subnet. |
| **M2.** HTTPRoute /api returns 503 because backendRefs points to the wrong Service. What do you do? (Score: 8/10) | • **Answer:** I would check the HTTPRoute backendRefs against the real backend Service name and port.<br>• **Fact:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute →… |
| **M3.** An Azure DevOps Microsoft-hosted agent authenticates with WIF but cannot reach a private AKS API. Diagnose. (Score: 9/10) | • **Answer:** WIF proves the deployment identity but does not create a private network path. A Microsoft-hosted agent normally cannot directly reach a private-only AKS API unless connectivity is explicitly provided.<br>• **Fact:** Azure reserves five IP addresses per subnet. |
| **M4.** The pipeline pushes a new image to ACR, but AKS returns ImagePullBackOff. Why? (Score: 9/10) | • **Answer:** The pipeline's WIF principal pushes the image, while AKS pulls through its kubelet identity. I would check the image reference, Pod events and the current kubelet identity's ACR permissions.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **M5.** An engineer has Azure Contributor but kubectl delete pod reports Forbidden. Why? (Score: 8/10) | • **Answer:** Azure Contributor authorizes Azure resource actions but does not automatically grant Kubernetes Pod deletion permissions.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |

**Cornell summary:** The design requires 63 usable node addresses. Azure reserves five addresses in each subnet, so /26 offers only 59 usable IPs and cannot support this peak requirement.

### Cornell page 22 — Comprehensive mock interview — all 15 evaluated scenarios

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M6.** AKS Workload Identity breaks after the namespace or ServiceAccount changes; AADSTS70021 is returned. (Score: 7/10) | • **Answer:** The projected OIDC token's subject no longer matches the Entra federated credential. I would check issuer, subject and audience, then update the subject to reflect the actual namespace and ServiceAccount.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **M7.** HPA creates replicas but Pods remain Pending despite an active Cluster Autoscaler. (Score: 9/10) | • **Answer:** HPA increases desired replicas, but the scheduler still needs nodes satisfying the Pod's placement and resource requirements.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **M8.** During AKS node upgrade a PDB uses minAvailable 3; only three of four desired replicas are Ready. Can it drain? (Score: 7/10) | • **Answer:** If only three Pods are Ready and minAvailable is three, the PDB allows zero voluntary disruptions. The upgrade drain must wait until enough additional healthy application capacity is available.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **M9.** New Helm deployment produces CrashLoopBackOff with exit code 1. What is your response? (Score: 8/10) | • **Answer:** I would examine Pod events, container last state and previous logs for the failed process.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **M10.** A FastAPI container is OOMKilled at a 512Mi limit. How do you respond? (Score: 8/10) | • **Answer:** OOMKilled indicates the container exceeded available memory, commonly its configured limit.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |

**Cornell summary:** The projected OIDC token's subject no longer matches the Entra federated credential.

### Cornell page 23 — Comprehensive mock interview — all 15 evaluated scenarios

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M11.** Production Terraform uses a Production WIF connection but accidentally reads Dev remote state. What is the safe action? (Score: 7/10) | • **Answer:** I would block apply immediately because the unexpected plan is not trustworthy.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **M12.** Design system, app and compute-intensive AKS node pools that tolerate zone failure. (Score: 8/10) | • **Answer:** I would separate critical system Pods, general application Pods and CPU-intensive workers into appropriate node pools.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **M13.** Frontend and backend Pods run on different Azure CNI Overlay nodes; Service DNS calls time out. (Score: 8/10) | • **Answer:** Azure CNI Overlay assigns Pods separate overlay addresses while nodes retain VNet addresses.<br>• **Fact:** Azure reserves five IP addresses per subnet. |
| **M14.** Three replicas, maxUnavailable 1 and maxSurge 1, replacement takes 90 seconds; business needs three healthy. (Score: 6/10) | • **Answer:** maxUnavailable one permits availability to fall to two replicas, and maxSurge one allows up to four total Pods during the update.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **M15.** Security scan finds two Critical and five High vulnerabilities; product team requests urgent Production deployment. (Score: 9/10) | • **Answer:** I would block the release by default because the artifact violates the security gate. I would validate findings with security and development teams and prioritize remediation and rescan.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |

**Cornell summary:** I would block apply immediately because the unexpected plan is not trustworthy.

### Cornell page 24 — Focused retest — all four evaluated scenarios

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **R1.** Helm upgrade of a four-replica Deployment times out: maxUnavailable 0, maxSurge 2; old Pods healthy. (Retest: 6/10) | • **Answer:** maxUnavailable zero requires the rollout controller to preserve four available replicas during an otherwise healthy rollout, while maxSurge two allows up to six total Pods.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **R2.** Five desired replicas, four Ready, PDB minAvailable 4 and two AKS upgrade surge nodes. (Retest: 7/10) | • **Answer:** The PDB allows zero voluntary disruptions because the four healthy Pods already equal minAvailable. Node pool maxSurge creates temporary nodes, not additional healthy application Pods.<br>• **Fact:** A new Pod being Running is not equivalent to serving traffic. |
| **R3.** Production FastAPI ServiceAccount renamed from backend-sa to api-sa; Entra still has old subject. (Retest: 7/10) | • **Answer:** The subject no longer matches the service account identified in the AKS OIDC token, so Entra rejects the federation exchange with AADSTS70021.<br>• **Fact:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. |
| **R4.** Production WIF has Dev state-container access and plans unintended deletion. (Retest: 7/10) | • **Answer:** I would stop the apply and investigate the unexpected deletions before approving anything.<br>• **Fact:** WIF authenticates the operation, but Terraform backend settings choose which state is read or modified. |

**Cornell summary:** maxUnavailable zero requires the rollout controller to preserve four available replicas during an otherwise healthy rollout, while maxSurge two allows up to six total Pods.

## Last-minute Cornell recall

- **Cause:** Name the failing layer, not only the symptom.
- **Control:** State the precise YAML, IAM, Terraform, Docker, Helm or Kubernetes mechanism that enforces the fix.
- **Proof:** Give one command or observable result that confirms success.
- **ReleaseGuard:** Distinguish current Dev implementation from proposed Production and platform governance.

**Coverage:** 103 original question/scenario cues retained (Q: 84, M: 15, R: 4). The former long prose and large example blocks were deliberately replaced with concise Cornell notes. GitHub PR diff preserves the original for reference.
