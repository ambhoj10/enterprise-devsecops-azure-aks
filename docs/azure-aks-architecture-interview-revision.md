# Azure Cloud & AKS Architecture — Lead DevOps Interview Revision Guide

**Updated:** 27 December 2026  
**Scope:** Azure, AKS, Kubernetes, networking, identity, security, Terraform and release engineering.  
**Excluded:** Monitoring and observability.  
**Project reference:** `enterprise-devsecops-azure-aks` (Dev implementation; Production examples are proposed designs unless explicitly noted).

## How to use this guide

Read the natural **Spoken answer** aloud in 3–5 sentences: **design decision or incident → evidence → what I would do → how I would verify**. Then read **Why/how** and the smallest YAML or command example, as in the Azure DevOps revision guide. This keeps interview delivery conversational while preserving architecture reasoning and practical steps. Examples are illustrative and must be adapted to the names and values in the actual repository.

## Priority review — four recurring weak areas

### P1. Kubernetes zero-downtime rolling updates and Helm rollback

**Q1. A Deployment has 4 replicas, `maxUnavailable: 0`, `maxSurge: 2`. What happens during a healthy rolling update?**

**Spoken answer:** The Deployment should maintain four available replicas while allowing up to two additional Pods, so as many as six Pods may temporarily exist. Kubernetes starts replacement Pods and waits for them to become Ready before progressing with removal of the old Pods. Readiness probes are essential because a Running Pod is not necessarily able to serve traffic. This protects availability during the rollout but cannot guarantee zero downtime against unrelated failures or inadequate infrastructure capacity.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxUnavailable: 0
    maxSurge: 2
```

**Q2. Helm reports `UPGRADE FAILED: context deadline exceeded`, but the previous four Pods still serve traffic. Why?**

**Spoken answer:** The new Pods did not become Ready before the Helm timeout, so Helm marked the upgrade failed even though the previous version was still available. I would inspect the replacement Pods, previous logs, readiness probes, configuration and Helm release history. I would return the release to a known-good revision when necessary and validate the application endpoint. I would fix the configuration and use a readiness-aware deployment command with automatic recovery for subsequent releases.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

```bash
helm history releaseguard-backend
kubectl describe pod <new-pod>
kubectl logs <new-pod> --previous
helm rollback releaseguard-backend <known-good-revision> --wait
```

**Q3. How do you configure automatic Helm rollback?**

**Spoken answer:** I would first verify the Helm major version on the deployment agent. In Helm 3 I would use `helm upgrade --atomic --wait --timeout`, which rolls back a failed upgrade. In Helm 4 I would use its documented `--rollback-on-failure` option. I would set a timeout that accommodates startup, and validate rollout status and a real application smoke test after deployment.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

```bash
helm version --short
# Helm 3
helm upgrade releaseguard-backend ./helm/releaseguard-backend --atomic --wait --timeout 5m
# Helm 4
helm upgrade releaseguard-backend ./helm/releaseguard-backend --rollback-on-failure --wait --timeout 5m
```

**Q4. A replacement Pod takes 90 seconds to initialize. What should you change?**

**Spoken answer:** I would confirm whether the startup delay is normal or caused by a defect before changing rollout settings. A correctly configured startup probe can protect slow initialization from premature liveness restarts, while a readiness probe must prevent traffic from reaching an unready Pod. I would retain `maxUnavailable: 0` for the required healthy replica floor and ensure capacity for surge Pods. The Helm timeout and Deployment progress deadline should be reasonable for measured startup behavior.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

```yaml
startupProbe:
  httpGet: {path: /health, port: 8000}
  periodSeconds: 5
  failureThreshold: 24
readinessProbe:
  httpGet: {path: /ready, port: 8000}
  periodSeconds: 5
```

*Use only real endpoints supported by the application; the paths above are examples.*

### P2. PodDisruptionBudget, healthy replicas and AKS node upgrade surge

**Q5. Five desired replicas, `minAvailable: 4`, four Ready and one NotReady: how many voluntary evictions are allowed?**

**Spoken answer:** The PDB currently allows zero voluntary disruptions because only four Pods are healthy and the minimum available count is four. `minAvailable` is the required healthy floor, not the permitted number of evictions. I would investigate the NotReady Pod and restore health before allowing the node drain. I would check the PDB status and its `disruptionsAllowed` field rather than guessing.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

```bash
kubectl get pdb -A
kubectl describe pdb <pdb-name>
```

**Q6. AKS node pool `maxSurge: 2` added two nodes, but an upgrade remains blocked by the PDB. Why?**

**Spoken answer:** Node pool `maxSurge` creates temporary worker-node capacity; it does not create healthy application replicas by itself. If only the minimum required number of application Pods are Ready, Kubernetes cannot voluntarily evict another one. I would investigate the unhealthy Pod, scheduling, resource constraints and PDB status. Increasing node surge or force-draining without resolving application availability risks downtime.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q7. What if the NotReady Pod cannot recover but there is spare cluster capacity?**

**Spoken answer:** I would consider temporarily increasing the Deployment's desired replica count, provided that the application supports horizontal scaling. For example, moving from five to six replicas can create another healthy Pod even when the original unhealthy one remains. I would wait until the new replica is Ready and verify `disruptionsAllowed` is positive before continuing the upgrade. I would not bypass the PDB without an explicit, approved risk decision.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

```bash
kubectl scale deployment/<name> --replicas=6  # temporary operational example
kubectl get deployment/<name>
kubectl get pdb <pdb-name>
```

*In Git-managed environments, reconcile temporary changes back to the declared Helm configuration to prevent drift.*

**Q8. How do `maxSurge` values differ between Deployment rolling updates and AKS node-pool upgrades?**

**Spoken answer:** Deployment `maxSurge` controls additional application Pods during a Deployment rollout. AKS node-pool `maxSurge` controls temporary worker nodes during a node-image or Kubernetes node upgrade. Both require adequate infrastructure capacity, but they operate at different layers. I would check the applicable PDB and readiness conditions when an upgrade cannot progress.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

## Batch 1 — Azure networking, subnets, CNI and IP planning

**Q9. How do you calculate usable IPs for `/24`, `/25`, `/26` and `/27` Azure subnets?**

**Spoken answer:** For IPv4, total addresses equal 2 raised to the power of 32 minus the prefix length. Azure reserves five addresses in each subnet. Therefore /24, /25, /26 and /27 provide 251, 123, 59 and 27 usable addresses respectively. For AKS I size the node subnet for maximum nodes, upgrade surge, future growth and any additional subnet consumers.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

| CIDR | Total | Azure usable |
|---|---:|---:|
| /24 | 256 | 251 |
| /25 | 128 | 123 |
| /26 | 64 | 59 |
| /27 | 32 | 27 |

**Q10. A cluster needs 45 nodes, eight upgrade surge nodes and ten spare node IPs. Is `/26` enough?**

**Spoken answer:** We need 45 plus 8 plus 10, or 63 node addresses. A /26 subnet provides only 59 usable addresses after Azure reservations, so it is short by four. A /25 provides 123 usable addresses and is the smallest of these options that meets the stated requirement. I would also check future capacity and other subnet consumers before approving the plan.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

**Q11. What is Azure CNI Overlay and how does it save VNet IP addresses?**

**Spoken answer:** With Azure CNI Overlay, AKS worker nodes receive addresses from a VNet subnet while Pods receive addresses from a separate overlay CIDR. Pod addresses do not consume addresses from the node subnet. AKS handles Pod connectivity across nodes, while Service networking provides stable destinations for applications. I would ensure node, Pod and Service ranges are correctly sized and do not conflict with connected networks.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

**Q12. Why must Pod CIDR avoid overlapping an on-premises network or peered VNet?**

**Spoken answer:** An overlap creates ambiguous addressing and can cause Pod traffic to be misrouted instead of reaching the intended external resource. I would inventory the VNet, peered VNets, VPN and ExpressRoute routes, Pod CIDR and Service CIDR. Then I would select a non-overlapping address range and assess whether an existing AKS cluster requires migration or replacement. I would make the approved infrastructure change through Terraform.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

## Batch 2 — AKS architecture and Kubernetes fundamentals

**Q13. What is the difference between the managed control plane and worker nodes?**

**Spoken answer:** Azure operates the AKS control plane, including Kubernetes API management and core orchestration components. Worker nodes run the actual application Pods and Kubernetes node services. If the API server is unavailable, existing application Pods may continue serving traffic, but new scheduling and control-plane operations can be affected. I would separate control-plane reachability from data-plane application availability while troubleshooting.

**Why/how:** Follow name resolution → Service selector → EndpointSlice/ready endpoints → target port → network policy → Pod listener. Test from an appropriate diagnostic Pod so each failure domain can be ruled out.

**Q14. How are system and user node pools different?**

**Spoken answer:** Both are AKS worker-node pools, but system pools are intended for critical Kubernetes system Pods such as CoreDNS. User pools are intended for application workloads and can use different VM sizes and scaling configurations. I would keep application workloads on separate user pools where feasible and provide adequate redundancy for system components. I would manage labels, taints, scaling limits and VM SKUs through Terraform.

**Why/how:** Distinguish voluntary evictions from involuntary failures, healthy replicas from desired replicas, and Pod surge from node-pool surge. Check current status and capacity before altering the disruption or rollout configuration.

**Q15. Does a Deployment guarantee high availability?**

**Spoken answer:** A Deployment maintains a desired number of replicas using ReplicaSets, but that alone does not guarantee availability. The replicas must be Ready and distributed across adequate nodes and failure domains. I would use readiness probes, topology spread constraints, sufficient capacity and appropriate PDBs. For zone-failure tolerance, I would confirm surviving zones can serve the workload.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

## Batch 3 — Kubernetes Services and cross-node networking

**Q16. Compare ClusterIP, NodePort and LoadBalancer.**

**Spoken answer:** ClusterIP gives a Kubernetes Service an internal stable endpoint for in-cluster communication. NodePort exposes a port on eligible worker nodes, while a LoadBalancer Service integrates with a cloud load balancer. In our platform, the backend stays behind a ClusterIP Service and public access is routed through the managed Istio Gateway. I would avoid exposing internal application Services directly unless there is a documented requirement.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

**Q17. The frontend cannot reach backend Service DNS across nodes. How do you isolate the failure?**

**Spoken answer:** I would first test DNS resolution to determine whether CoreDNS returns the expected ClusterIP. Next, I would test the ClusterIP and then a ready Pod IP, checking ports and EndpointSlices. If DNS fails but ClusterIP works, I would focus on DNS; if ClusterIP fails but Pod IP works, I would focus on the Service configuration. I would also inspect network policies and relevant Azure network rules when connectivity fails across endpoints.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

```bash
kubectl get svc
kubectl get endpointslice -A
kubectl get networkpolicy -A
# From a diagnostic Pod: nslookup <svc>; curl http://<cluster-ip>:<port>
```

**Q18. What do Service selectors and EndpointSlices do?**

**Spoken answer:** A Service selector identifies the Pods that should receive traffic by matching their labels. EndpointSlices record backend endpoints and their readiness information, allowing Service traffic to reach eligible Pods. If selectors do not match Pod labels, the Service may have no ready endpoints even when Pods themselves are Running. I would compare Deployment labels, Service selectors, Service ports and EndpointSlices before changing the Gateway.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

## Batch 4 — Public ingress, Istio Gateway, HTTPRoute and TLS

**Q19. Explain our chosen public AKS ingress path.**

**Spoken answer:** Customers reach the application through a reserved Azure Public IP and Standard Load Balancer. Traffic is delivered to the Azure-managed Istio Gateway, which applies Gateway API HTTPRoute rules such as `/` for frontend and `/api` for backend. The selected rule routes requests to a Kubernetes ClusterIP Service and its ready Pods. The Kubernetes API server is not part of this customer traffic path.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

**Q20. `/api` returns HTTP 503 but the backend Service works directly. What do you check?**

**Spoken answer:** I would prioritize Gateway and HTTPRoute configuration because the backend is already reachable internally. I would check that the HTTPRoute is accepted and its references are resolved, and compare its `backendRefs` name and port with the actual Service. I would correct the route in Git/Helm and retest the public API path. I would also verify the Gateway listener attachment and path handling if the reference values are correct.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

```bash
kubectl describe httproute <route-name>
kubectl get gateway -A
kubectl get svc <backend-service> -o yaml
```

**Q21. Where would you terminate TLS?**

**Spoken answer:** For the proposed Istio Gateway architecture, I would normally configure an HTTPS listener and the appropriate certificate Secret for TLS termination at the Gateway. I would manage certificate access, renewal and HTTP-to-HTTPS behavior according to security requirements. Internal re-encryption or end-to-end TLS may be appropriate for stronger service-to-service requirements. I would validate certificate hostname, expiry and successful external HTTPS traffic.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

## Batch 5 — Azure identity, AKS RBAC and security

**Q22. How does Azure RBAC differ from Kubernetes RBAC?**

**Spoken answer:** Azure RBAC controls permissions on Azure resources, such as the AKS resource group and registry. Kubernetes RBAC controls actions against Kubernetes API resources, including Pods in a namespace. Azure Contributor does not automatically grant Pod deletion privileges; where Kubernetes RBAC is used, I would create a namespace-scoped Role and bind it to the appropriate group. AKS can alternatively use Azure RBAC for Kubernetes authorization when configured.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**Q23. Why can Azure DevOps push to ACR while AKS Pods fail with ImagePullBackOff?**

**Spoken answer:** The pipeline and AKS use separate identities and authorization paths. Azure DevOps may push using its WIF service connection, while AKS typically pulls using its kubelet managed identity. I would verify that the current kubelet identity has appropriate permissions on the actual ACR and confirm the image reference and Pod events. For standard ACR RBAC the pull role is `AcrPull`; an ABAC-enabled registry uses its applicable repository-reader role.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

```bash
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci \
  --query identityProfile.kubeletidentity.objectId -o tsv
kubectl describe pod <pod-name>
```

**Q24. A Pod gets `AADSTS70021` after changing ServiceAccount. What do you verify?**

**Spoken answer:** This suggests the projected Kubernetes OIDC token does not match an Entra federated identity credential. I would verify issuer, subject and audience, particularly the subject `system:serviceaccount:<namespace>:<serviceaccount>`. I would also check the Pod's `serviceAccountName`, its workload identity label and the ServiceAccount client ID annotation. Raising Key Vault permissions will not fix authentication failing at token exchange.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

```yaml
# ServiceAccount metadata annotation
azure.workload.identity/client-id: "<CLIENT_ID>"
# Pod template metadata label
azure.workload.identity/use: "true"
# Pod spec
serviceAccountName: api-sa
```

**Q25. How do AKS Workload Identity and Azure DevOps WIF differ?**

**Spoken answer:** Both use OIDC federation with Microsoft Entra, but they authenticate different workloads. AKS Workload Identity uses the Kubernetes ServiceAccount subject, including namespace and account name, for a Pod accessing an Azure resource. Azure DevOps WIF authenticates the pipeline through its service connection, whose actual issuer and subject should be taken from that connection's configuration. Neither mechanism by itself grants Kubernetes API private-network connectivity or unlimited Azure RBAC permissions.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

## Batch 6 — Scaling, upgrades and availability

**Q26. How do HPA and Cluster Autoscaler work together?**

**Spoken answer:** HPA adjusts application replicas based on configured workload metrics such as CPU utilization. The Kubernetes scheduler tries to place those replicas on eligible worker nodes. If Pods cannot be scheduled because of insufficient node capacity, Cluster Autoscaler may add nodes within the pool's limits. I would validate Pod resource requests, node pool limits and scheduling events, rather than assuming autoscaling fixes selector or taint mismatches.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q27. What happens when `nodeSelector` matches no node-pool labels?**

**Spoken answer:** The scheduler cannot place the Pod because no node satisfies its hard placement constraint. Adding more nodes with the same incorrect labels would not solve the issue. I would compare the Pod selector against actual node labels and correct the intended placement configuration through Git/Helm. I would also check taints and tolerations before validating the newly scheduled Pods.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q28. How do you handle an AKS upgrade that is stuck draining nodes?**

**Spoken answer:** I would inspect the node-drain failure and the application's PodDisruptionBudget before forcing any operation. If the PDB has no allowed disruptions, I would restore unhealthy replicas or add healthy replicas safely if capacity permits. I would validate surge-node quota and subnet capacity as well as the application readiness. I would resume the supported upgrade only after the remaining application replicas can maintain the availability target.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

## Batch 7 — Production AKS troubleshooting

**Q29. How do you troubleshoot `CrashLoopBackOff` after a Helm release?**

**Spoken answer:** CrashLoopBackOff means the container repeatedly fails and Kubernetes backs off before restarting it. I would inspect Pod termination reasons and previous container logs, then check environment variables, Secrets, startup dependencies and probe configuration. If the new release caused production impact, I would restore the last known-good Helm revision and verify the application endpoint. I would then fix the root cause and add preventive rollout checks.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

```bash
kubectl describe pod <pod-name>
kubectl logs <pod-name> --previous
helm history <release>
helm rollback <release> <good-revision> --wait
```

**Q30. How do you troubleshoot `OOMKilled` and exit code 137?**

**Spoken answer:** OOMKilled indicates that the container was terminated due to an out-of-memory condition, with exit code 137 reflecting SIGKILL. Memory requests influence Pod scheduling, while limits constrain maximum runtime memory. I would inspect the Pod's last state and previous logs, assess workload requirements and possible leaks, and check node capacity. I would change requests and limits in Git-managed Helm values only after determining appropriate sizing.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q31. A Pod requests 4 CPUs but each node has 2 vCPUs. Will Cluster Autoscaler solve it?**

**Spoken answer:** No, because no single node of the current SKU has enough allocatable CPU for a four-CPU Pod request. Adding more identical two-vCPU nodes cannot combine capacity to schedule that Pod. I would validate the actual workload request and either right-size the request or use a larger worker-node SKU. Node-pool changes would be reviewed and applied through Terraform.

**Why/how:** Distinguish voluntary evictions from involuntary failures, healthy replicas from desired replicas, and Pod surge from node-pool surge. Check current status and capacity before altering the disruption or rollout configuration.

## Batch 8 — Enterprise design and production decisions

**Q32. When would you prefer private AKS over a public API with authorized IP ranges?**

**Spoken answer:** For strict production control-plane exposure requirements, I would generally choose a private AKS API, while considering the complexity and operational cost of private connectivity. Customers can still access the application through a separate public Load Balancer and Istio Gateway; they do not use the Kubernetes API server. The Azure DevOps deployment agent must be network-connected to the private endpoint, for example through a VNet-connected self-hosted agent or appropriately connected Managed DevOps Pool. WIF handles authentication but cannot make an unreachable private API reachable.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

**Q33. How would you design system, app and CPU-intensive node pools for availability?**

**Spoken answer:** I would separate critical Kubernetes components into a system pool, general application Pods into a user pool, and CPU-intensive processing into a suitably sized dedicated user pool. Labels and required node affinity direct placement, while taints and matching tolerations can enforce stronger isolation. I would configure HPA and per-pool Cluster Autoscaler limits with realistic resource requests. For high availability, I would distribute replicas across supported zones using topology spread constraints and verify surviving-zone capacity.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**Q34. How would you isolate Dev and Prod Terraform state and deployment permissions?**

**Spoken answer:** I would reuse infrastructure modules while maintaining separate Dev and Prod root configurations and independent remote states. Each pipeline would use a dedicated WIF service connection with access restricted to the appropriate subscription/resources and state backend. Before planning, I would validate the backend storage account, container, key and Azure subscription. Production apply would run only from a reviewed plan with branch protections and independent approval.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q35. Production pipeline plans unexpected deletion while connected to Dev state. What is the safe response?**

**Spoken answer:** I would stop the pipeline before apply and verify whether anything was already changed. The production WIF connection does not select the state backend, so I would correct the production backend configuration, reinitialize without migrating Dev state and produce a fresh plan. I would verify the Azure subscription and expected resources, and submit the new plan for review. I would enforce backend-specific RBAC and automated configuration assertions to prevent cross-environment state access.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

```bash
# Run only after correcting production backend configuration
terraform init -reconfigure
terraform plan -out=tfplan
terraform show tfplan
```

**Q36. A production image has Critical/High vulnerabilities and a failed gate. What do you do?**

**Spoken answer:** I would block the release by default because it violates our security policy. I would validate findings with development and security teams, prioritize fixes and rescan the corrected artifact. If a release is genuinely business-critical, a narrowly scoped time-bound exception would require the organization's authorized security and business risk approval. I would not permanently disable the scanning gate, and I would track remediation to closure.

**Why/how:** Separate Kubernetes desired-state configuration from actual scheduler and kubelet behavior. Use kubectl describe/events/status to identify the failing layer, then verify recovery rather than relying on one command result.

```bash
trivy image --severity HIGH,CRITICAL --exit-code 1 "$IMAGE"
```


## Comprehensive expansion — additional questions from all eight topic batches

These extend the original 36 questions. They are deliberately distinct from the mock-interview scenarios recorded later in this guide. These are concept-faithful study questions, not a claim that every sentence was spoken verbatim in an earlier session.

### Batch 1 extension — Azure network architecture and address planning

**Q37. What is the difference between an Azure VNet, subnet, NSG and route table?**

**Spoken answer:** A VNet provides a private address space, and subnets divide that space for workloads with different requirements. NSGs filter permitted inbound and outbound flows, while route tables influence the next hop for packets. I would use subnet separation, least-privilege network rules and validated routes to reduce unnecessary exposure. Terraform would own these resources so Dev and Prod remain reproducible.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

**Q38. How do NSGs and Azure Firewall differ?**

**Spoken answer:** NSGs are distributed network security controls that filter traffic at subnet or network-interface scope. Azure Firewall is a managed centralized firewall service offering broader inspection and policy capabilities. I would choose based on segmentation, outbound control, inspection and compliance requirements rather than deploying every component by default. I would validate rule precedence and routing before changing production traffic.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

**Q39. How would you design AKS outbound connectivity through NAT Gateway versus a firewall?**

**Spoken answer:** NAT Gateway offers scalable outbound SNAT with predictable public IP addresses but is not a layer-seven security inspection platform. A firewall or network virtual appliance can enforce centralized egress policies when required, provided the cluster routing is designed accordingly. I would assess outbound dependency allowlists, cost, availability and troubleshooting complexity. The Terraform configuration must match the AKS outbound type and networking design.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

**Q40. What is the difference between public and private AKS API access?**

**Spoken answer:** A public AKS API endpoint can be restricted using authorized IP ranges, while a private cluster exposes its API over private networking. Both choices are separate from whether application traffic uses a public ingress endpoint. Private clusters require deployment agents to resolve and reach the private API from connected networks. I would select the option based on security requirements and operational connectivity.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

**Q41. What do Azure's five reserved subnet addresses mean for an AKS node pool?**

**Spoken answer:** Azure reserves five IPv4 addresses per subnet, so all nominal subnet addresses cannot be used by nodes. I calculate usable addresses as total addresses minus five and include peak cluster capacity, upgrade surge and other consumers. For Azure CNI Overlay, Pod IPs come from a separate range, so the node subnet primarily needs node and related infrastructure addresses. I would validate the plan before approving a Terraform change.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

**Q42. Which IP address ranges must be considered when planning Azure CNI Overlay?**

**Spoken answer:** I would review the AKS node subnet, Pod CIDR, Kubernetes Service CIDR and DNS Service IP. I would also check peered VNets, VPN, ExpressRoute and on-premises networks for overlaps. Node IP consumption and Pod IP allocation follow different rules under Overlay. I would plan for scale and avoid ranges that could create future routing conflicts.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

### Batch 2 extension — AKS cluster, scheduling and workload architecture

**Q43. What are the roles of a Pod, ReplicaSet and Deployment?**

**Spoken answer:** A Pod is the smallest schedulable workload unit and can contain one or more tightly coupled containers. A ReplicaSet maintains a specified number of matching Pods, while a Deployment manages ReplicaSets and declarative application updates. I would use Deployments for stateless application components and validate readiness during updates. Persistent data requires a separate storage design.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q44. When do you use StatefulSet instead of Deployment?**

**Spoken answer:** A StatefulSet is useful for applications requiring stable Pod identities or ordered lifecycle and persistent volumes. A Deployment is better suited to stateless interchangeable replicas. In our example, PostgreSQL deployed inside Kubernetes needs persistent storage and stable data handling, unlike the stateless FastAPI frontend/backend components. I would ensure backup and recovery requirements are designed separately from the controller choice.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q45. What happens when a worker node becomes NotReady?**

**Spoken answer:** Kubernetes marks the node unhealthy and may eventually evict or replace eligible workloads according to its controllers and toleration settings. The effect on users depends on replica placement, available capacity and readiness. I would inspect node conditions and Pod scheduling while avoiding disruptive manual changes. A multi-node, multi-zone design reduces single-node failure impact but still needs enough healthy capacity.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q46. How do labels, nodeSelector, affinity and taints/tolerations differ?**

**Spoken answer:** Labels classify nodes and Pods, and nodeSelector is a simple hard rule that selects matching nodes. Node affinity offers more expressive required or preferred placement rules. Taints repel Pods that lack matching tolerations; tolerations alone do not force a Pod onto the tainted node. I would combine node placement and taints when isolating CPU-intensive workloads.

**Why/how:** Separate Kubernetes desired-state configuration from actual scheduler and kubelet behavior. Use kubectl describe/events/status to identify the failing layer, then verify recovery rather than relying on one command result.

```yaml
nodeSelector: {workload: compute}
tolerations:
  - key: workload
    operator: Equal
    value: compute
    effect: NoSchedule
```

**Q47. What is the difference between requests and limits?**

**Spoken answer:** CPU and memory requests are primarily used by the scheduler to find a suitable node. Limits constrain runtime consumption, and exceeding a memory limit can lead to OOMKilled. If requests are too low, a node may become overcommitted; if they are too high, scheduling and cost can suffer. I would size them from actual application characteristics and validate before production rollout.

**Why/how:** Separate Kubernetes desired-state configuration from actual scheduler and kubelet behavior. Use kubectl describe/events/status to identify the failing layer, then verify recovery rather than relying on one command result.

**Q48. How do topology spread constraints improve zone resilience?**

**Spoken answer:** Topology spread constraints control how matching Pods are distributed across eligible failure domains, such as Availability Zones. They help avoid concentrating all replicas on one zone even when the worker pool spans multiple zones. I would use appropriate maxSkew and scheduling behavior and check that each zone has capacity. Multi-zone scheduling improves resilience but cannot alone guarantee uninterrupted service after an entire zone fails.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

### Batch 3 extension — Kubernetes services, DNS and connectivity

**Q49. What is the FQDN for a Kubernetes Service in another namespace?**

**Spoken answer:** Within one namespace, a short Service name normally resolves using the Pod's DNS search path. Across namespaces, I would call the Service using its namespace-qualified name, such as backend.production.svc.cluster.local. I would confirm DNS resolution from the calling Pod and verify the destination port. A browser outside the cluster cannot use this internal cluster DNS name directly.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

```bash
nslookup backend.production.svc.cluster.local
```

**Q50. What is the difference between a Service port and targetPort?**

**Spoken answer:** A Service port is the port clients connect to on the Service. targetPort identifies the listening port on the selected Pods. A mismatch can produce connection failures even when selectors and EndpointSlices are correct. I would compare the Service YAML with the container listener and verify access directly from a diagnostic Pod.

**Why/how:** Follow name resolution → Service selector → EndpointSlice/ready endpoints → target port → network policy → Pod listener. Test from an appropriate diagnostic Pod so each failure domain can be ruled out.

**Q51. How can Ready Pods coexist with an empty Service EndpointSlice?**

**Spoken answer:** Pod readiness and Service selection are separate checks. If Service selectors do not match labels on the Ready Pods, no eligible endpoints are registered. I would inspect the selector, Pod labels and EndpointSlices rather than assume the application is unavailable. I would update the Git-managed Service or workload labels and retest.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q52. What does a Kubernetes NetworkPolicy control?**

**Spoken answer:** A NetworkPolicy can restrict Pod ingress and egress for selected workloads when the installed networking implementation enforces it. Policies are namespace-scoped and can permit traffic based on namespace labels, Pod labels, ports and, for some rules, IP ranges. I would check whether the source and destination policies allow DNS and application traffic. I would test connectivity after policy changes rather than disabling security broadly.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

**Q53. How do you troubleshoot DNS resolution versus TCP connection problems?**

**Spoken answer:** I would first run nslookup against the Service name from a diagnostic Pod. If DNS resolves, I would test the ClusterIP and then a ready Pod IP on the intended port. This helps distinguish a DNS issue from a Service or endpoint issue, while remaining failures may indicate network policy or routing constraints. I would capture the result of each test before modifying infrastructure.

**Why/how:** Follow name resolution → Service selector → EndpointSlice/ready endpoints → target port → network policy → Pod listener. Test from an appropriate diagnostic Pod so each failure domain can be ruled out.

**Q54. How can a public Vite frontend reach an internal FastAPI Service?**

**Spoken answer:** A static frontend running in a user's browser cannot resolve a Kubernetes ClusterIP Service name. In our architecture, browser requests use the public hostname and the Gateway's /api route, which forwards to the internal FastAPI ClusterIP Service. This keeps the backend Service unexposed directly. I would verify routing and any application path handling at the Gateway.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

### Batch 4 extension — Gateway API, ingress, load balancing and certificates

**Q55. What is the difference between Gateway and HTTPRoute?**

**Spoken answer:** A Gateway defines listener and traffic-entry configuration, while HTTPRoute defines HTTP matching rules and backend destinations. The HTTPRoute must attach to an allowed Gateway listener and resolve its referenced Services. I would validate Gateway and route conditions before blaming backend Pods. This separation allows platform and application teams to own different configuration layers.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

**Q56. What do HTTPRoute Accepted and ResolvedRefs conditions indicate?**

**Spoken answer:** Accepted indicates whether a route has been accepted by a parent Gateway under its rules. ResolvedRefs indicates whether referenced objects such as backend Services can be resolved. A false ResolvedRefs condition can explain a 503 after a backend Service rename. I would inspect route status and compare backendRefs to real Service names and ports.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

**Q57. How do you route / to a frontend and /api to a backend?**

**Spoken answer:** I would define HTTPRoute path matches with the /api prefix targeting the backend Service and a / prefix targeting the frontend Service. I would confirm precedence and path behavior so /api requests are handled by the intended backend. Both Services remain internal ClusterIP Services. I would validate the public hostname and application endpoints after Helm deployment.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

**Q58. Why use a reserved static Public IP for the Gateway-facing Load Balancer?**

**Spoken answer:** A reserved static Public IP gives the application's external endpoint predictable addressing across supported service updates. It simplifies DNS records, allowlists and operational change control. In our intended design it is associated with the Azure Standard Load Balancer that fronts the managed Istio Gateway. I would provision and manage the address through Terraform.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

**Q59. How do readiness and Service endpoints affect Gateway traffic?**

**Spoken answer:** The Gateway ultimately directs requests to Kubernetes Services, which depend on eligible backend endpoints. A Pod that is Running but not Ready should not receive ordinary Service traffic. I would inspect readiness probes and EndpointSlices if the Gateway is healthy but the application path fails. I would not fix a backend-readiness problem by exposing Pod IPs directly.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

**Q60. How do you investigate HTTPS failures at the Gateway?**

**Spoken answer:** I would verify DNS and connectivity to the public endpoint, then check the Gateway HTTPS listener and the configured TLS certificate Secret. I would inspect hostname matching, certificate validity and allowed route attachment. If TLS succeeds but a path fails, I would move the investigation to HTTPRoute matching and backend references. I would separate certificate failures from backend application failures.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

### Batch 5 extension — identities, authorization and secrets

**Q61. What are the differences between the AKS cluster managed identity and kubelet identity?**

**Spoken answer:** The AKS cluster identity is used for supported Azure infrastructure operations such as managing associated cloud resources. The kubelet identity is commonly used by worker nodes to authenticate when pulling images from ACR. I would grant the minimum Azure roles required to the correct identity rather than broadly assigning Contributor. When diagnosing ImagePullBackOff, I would inspect the actual kubelet principal.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**Q62. Which identity does an Azure DevOps pipeline use after WIF authentication?**

**Spoken answer:** The pipeline obtains a federated credential token through its Azure DevOps service connection and exchanges it for Azure access under the configured Entra application or managed identity. This determines the principal for Azure RBAC checks, not which Terraform state backend or Kubernetes endpoint it reaches. I would verify the service connection, tenant, subscription and scoped role assignments. I would separately validate backend and cluster connectivity.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**Q63. What is a Kubernetes Role versus ClusterRole?**

**Spoken answer:** A Role defines permissions within one namespace, while a ClusterRole can define permissions for cluster-scoped resources or reusable rules. RoleBindings grant permissions within a namespace, while ClusterRoleBindings can grant across the cluster. For an engineer who only needs Pod inspection in production, I would prefer a namespace-scoped binding. I would verify effective permissions with kubectl auth can-i.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

```bash
kubectl auth can-i get pods -n production
```

**Q64. What does the AKS workload identity Pod label actually do?**

**Spoken answer:** The label azure.workload.identity/use: true is used by the workload identity admission webhook to mutate eligible Pods for federated token projection. The Pod must also use the correct annotated ServiceAccount and match an Entra federated credential. I would verify that the label is on the Pod template, not only the Deployment's top-level metadata. I would restart Pods if required for corrected admission configuration.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**Q65. How would you deliver PostgreSQL credentials for a Kubernetes-hosted database?**

**Spoken answer:** In our project PostgreSQL is deployed to Kubernetes through Helm, not created as an Azure managed database through Terraform. Its credentials are supplied through a Kubernetes Secret referenced by the PostgreSQL chart, with Sealed Secrets used for Git-safe encrypted manifests. I would avoid storing the plaintext password in Terraform configuration or Helm values committed to Git. I would check Secret references, key names, namespace and application connectivity.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**Q66. How would you handle a managed Azure database password created by Terraform?**

**Spoken answer:** I would prefer Entra-based passwordless authentication when the database service and application support it. If a password is required, I would use an approved secret workflow such as Key Vault and avoid committing or printing credentials in source code or pipeline logs. I would treat Terraform state as sensitive because some secret values may still enter state even when expressions are marked sensitive. I would restrict backend access and implement rotation and recovery procedures.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

### Batch 6 extension — autoscaling, reliability and node upgrades

**Q67. What exactly triggers HPA scale-out?**

**Spoken answer:** HPA uses supported metrics, such as CPU utilization relative to Pod CPU requests, to adjust the desired replica count. It does not create additional worker-node capacity. I would ensure CPU requests are realistic and scale limits fit service requirements. If new Pods remain Pending, I would inspect scheduling and Cluster Autoscaler separately.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q68. Why can an HPA-created Pod remain Pending after Cluster Autoscaler runs?**

**Spoken answer:** Autoscaler only helps if an eligible node pool can supply a node capable of hosting the Pod. A nodeSelector mismatch, untolerated taint, insufficient per-node resources or maximum node count can block scheduling. I would inspect Pod events and the targeted node pool before raising limits. Adding capacity blindly could increase cost without resolving placement.

**Why/how:** Distinguish voluntary evictions from involuntary failures, healthy replicas from desired replicas, and Pod surge from node-pool surge. Check current status and capacity before altering the disruption or rollout configuration.

**Q69. When would you configure separate Cluster Autoscaler limits per node pool?**

**Spoken answer:** Different node pools serve workloads with different cost and resilience profiles. I would set conservative min/max limits for CPU-intensive processing while keeping adequate baseline capacity for critical application and system pools. I would also account for zone resilience and upgrade headroom. Limits must be managed through the infrastructure configuration and validated against subscriptions' quota and subnet availability.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

**Q70. How would you use a PodDisruptionBudget safely?**

**Spoken answer:** A PDB protects a minimum healthy application capacity during voluntary disruptions such as node drains. I would choose minAvailable or maxUnavailable based on actual replica count and business availability needs. A PDB cannot prevent all involuntary failures, and an overly strict PDB can block planned upgrades. I would verify disruptionsAllowed before maintenance.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q71. Why can a zone-redundant node pool still have an outage during zone failure?**

**Spoken answer:** Nodes being distributed across zones does not mean application replicas are distributed evenly. It also does not guarantee the surviving zones have spare capacity. I would combine multi-zone pools, topology spread constraints, adequate requests and application replicas with realistic failover capacity. I would test availability expectations rather than assume a zero-outage guarantee.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**Q72. What are maxUnavailable and maxSurge for a Deployment with five replicas?**

**Spoken answer:** For maxUnavailable one, Kubernetes may temporarily allow only four available replicas during a rolling update. maxSurge two permits up to seven total Pods while updating a desired five-replica Deployment. If we must preserve five available replicas through a healthy rollout, I would set maxUnavailable zero and ensure capacity for surge Pods. Readiness probes must reflect actual application readiness.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

### Batch 7 extension — incident response and deployment troubleshooting

**Q73. What is the first diagnostic step when a Pod is stuck Pending?**

**Spoken answer:** I would describe the Pod and inspect scheduling events to identify the actual constraint. Common causes include insufficient allocatable CPU or memory, missing node labels, untolerated taints and storage binding. I would compare the scheduling rules against eligible nodes and node-pool capacity. I would fix the declared configuration rather than force-schedule the Pod.

**Why/how:** Distinguish voluntary evictions from involuntary failures, healthy replicas from desired replicas, and Pod surge from node-pool surge. Check current status and capacity before altering the disruption or rollout configuration.

```bash
kubectl describe pod <pod> -n <namespace>
kubectl get nodes --show-labels
```

**Q74. How do readiness, liveness and startup probes differ?**

**Spoken answer:** Readiness determines whether a Pod should receive Service traffic. Liveness determines when a container should be restarted because it is unhealthy, while a startup probe allows slow-starting applications extra time before the other applicable probes take effect. I would use independent, meaningful endpoints supported by the application. Misconfigured probes can create false outages during otherwise healthy deployments.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q75. Why should you use kubectl logs --previous during CrashLoopBackOff?**

**Spoken answer:** A repeatedly crashing container may replace the active log context on each restart. The --previous flag retrieves logs from the prior terminated container instance when they are available. I would correlate those logs with Pod events and the last termination reason. That usually gives more useful evidence than trying to exec into a container that has already exited.

**Why/how:** Separate Kubernetes desired-state configuration from actual scheduler and kubelet behavior. Use kubectl describe/events/status to identify the failing layer, then verify recovery rather than relying on one command result.

**Q76. What is the safe response to ImagePullBackOff during production release?**

**Spoken answer:** I would inspect image references, tags, registry connectivity and Pod events before changing permissions. If authentication is the issue, I would confirm the kubelet managed identity has the correct scoped ACR pull role. I would keep the known-good application revision available and roll back the failed upgrade when needed. I would validate the exact immutable image digest used for the release.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**Q77. Why might a Pod be OOMKilled even though its CPU is low?**

**Spoken answer:** CPU and memory are separate resource dimensions. The process can exceed its configured memory limit while using little CPU, causing OOMKilled. I would inspect memory requests and limits, the last termination reason and application behavior. I would address memory sizing or leaks rather than only increasing CPU.

**Why/how:** Separate Kubernetes desired-state configuration from actual scheduler and kubelet behavior. Use kubectl describe/events/status to identify the failing layer, then verify recovery rather than relying on one command result.

**Q78. How would you handle a Helm change that breaks backend-to-database connectivity?**

**Spoken answer:** I would inspect the affected Pod events, logs, Service endpoints and database Secret references. I would check whether Helm changed hostnames, ports, credentials or required startup dependencies. For customer-impacting releases I would restore the last known-good version while preserving stateful database data. I would correct the source configuration and test the connection before redeploying.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

### Batch 8 extension — enterprise architecture, governance and production release

**Q79. How do you separate Dev and Prod in a reusable Terraform module design?**

**Spoken answer:** I would keep reusable resource modules separate from environment-specific root configurations and variables. Dev and Prod would use independent state keys or containers, service connections and deployment approvals. The same module code could support different sizing and security settings through inputs. I would review plans independently before applying environment changes.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q80. What is the difference between a Terraform saved plan and a fresh plan?**

**Spoken answer:** A saved plan captures a specific proposed change based on the state and inputs used when it was created. If configuration, state or environment selection changes, I would generate a new plan instead of assuming an earlier artifact is still valid. Production should review and apply the same approved plan artifact when it remains valid. I would never reuse a plan created against an incorrect backend.

**Why/how:** WIF authenticates the operation, but Terraform backend settings choose which state is read or modified. Check the environment, key, plan and scope before any apply; verify the resulting state matches live Azure.

**Q81. What should a production approval verify?**

**Spoken answer:** The approver should validate the target environment, change scope, expected plan or release artifact, security results and rollback procedure. I would enforce production environment checks and protected branches and prevent the initiating engineer from approving their own run where policy requires separation of duties. An approval must not silently override a failed security gate. I would retain evidence of the decision and release outcome.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**Q82. What is the difference between authentication, authorization and network reachability?**

**Spoken answer:** Authentication proves the caller's identity, authorization determines which actions that identity may perform, and network reachability determines whether the destination can be contacted. WIF can successfully authenticate while a private AKS API remains unreachable. Azure Contributor may authorize Azure resource changes without granting Kubernetes Pod permissions. I would troubleshoot all three separately rather than treat one success as proof of the others.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**Q83. How do you enforce container vulnerability thresholds in CI/CD?**

**Spoken answer:** I would run container scanning before release and configure explicit severity thresholds that produce a failing pipeline result when policy is violated. The gate should block production by default while allowing only documented, time-limited and authorized exceptions. I would keep an immutable image reference so the approved artifact matches the deployed one. The team should rescan after remediation rather than permanently suppress failures.

**Why/how:** Separate Kubernetes desired-state configuration from actual scheduler and kubelet behavior. Use kubectl describe/events/status to identify the failing layer, then verify recovery rather than relying on one command result.

**Q84. What does an enterprise-ready Dev-to-Prod promotion pipeline require?**

**Spoken answer:** I would build and scan an artifact once, then promote the same identified image through approved environments instead of rebuilding different binaries. Deployment configuration would be environment-specific, with isolated credentials, state and scoped service connections. I would use readiness-aware rollout, smoke testing, branch protections and a documented rollback plan. For our project, Dev is the implementation focus and Production remains an architecture target.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.



## Comprehensive mock interview — all 15 evaluated scenarios

These scenarios correspond to the completed 15-question mock, with condensed wording and model answers rather than verbatim transcripts. Original scores are included to prioritize revision.

**M1. Node subnet capacity: 45 expected nodes, eight surge nodes, ten spare IPs; can /26 work? (Score: 9/10)**

**Spoken answer:** The design requires 63 usable node addresses. Azure reserves five addresses in each subnet, so /26 offers only 59 usable IPs and cannot support this peak requirement. A /25 has 123 usable IPs and meets the stated target. I would also validate other subnet consumers and future growth before changing Terraform.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

```text
45 + 8 + 10 = 63 required
/26: 64 - 5 = 59  (insufficient)
/25: 128 - 5 = 123 (sufficient)
```

**M2. HTTPRoute /api returns 503 because backendRefs points to the wrong Service. What do you do? (Score: 8/10)**

**Spoken answer:** I would check the HTTPRoute backendRefs against the real backend Service name and port. I would inspect the route's Accepted and ResolvedRefs conditions, since a broken reference can prevent routing even if the backend Pods are healthy. I would correct the Helm-managed route and retest the public /api path. I would also verify that Service endpoints are Ready.

**Why/how:** Trace the request through the chosen public path: Azure Standard Load Balancer → Azure-managed Istio Gateway → HTTPRoute → Kubernetes Service → ready Pod. Verify route attachment and backend references before changing application code.

```bash
kubectl describe httproute <route>
kubectl get svc <backend-service> -o yaml
```

**M3. An Azure DevOps Microsoft-hosted agent authenticates with WIF but cannot reach a private AKS API. Diagnose. (Score: 9/10)**

**Spoken answer:** WIF proves the deployment identity but does not create a private network path. A Microsoft-hosted agent normally cannot directly reach a private-only AKS API unless connectivity is explicitly provided. I would use a VNet-connected self-hosted agent or appropriately network-integrated Managed DevOps Pool, with correct private DNS and routing. I would verify TCP 443 access and then Kubernetes authorization.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

**M4. The pipeline pushes a new image to ACR, but AKS returns ImagePullBackOff. Why? (Score: 9/10)**

**Spoken answer:** The pipeline's WIF principal pushes the image, while AKS pulls through its kubelet identity. I would check the image reference, Pod events and the current kubelet identity's ACR permissions. I would assign the correct least-privilege pull role if missing, using AcrPull for a standard RBAC registry or the applicable repository role for ABAC-enabled ACR. I would then recreate or retry the affected Pod and verify the pull.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**M5. An engineer has Azure Contributor but kubectl delete pod reports Forbidden. Why? (Score: 8/10)**

**Spoken answer:** Azure Contributor authorizes Azure resource actions but does not automatically grant Kubernetes Pod deletion permissions. I would check whether the cluster uses Kubernetes RBAC or AKS Azure RBAC for Kubernetes authorization. With Kubernetes RBAC I would grant only the needed verb and resource in the target namespace using Role and RoleBinding. I would verify the user can perform the intended operation and no more.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

```bash
kubectl auth can-i delete pods -n production
```

**M6. AKS Workload Identity breaks after the namespace or ServiceAccount changes; AADSTS70021 is returned. (Score: 7/10)**

**Spoken answer:** The projected OIDC token's subject no longer matches the Entra federated credential. I would check issuer, subject and audience, then update the subject to reflect the actual namespace and ServiceAccount. I would verify the ServiceAccount client-id annotation, Pod identity label and serviceAccountName. Increasing Key Vault RBAC would not fix the failed federation exchange.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**M7. HPA creates replicas but Pods remain Pending despite an active Cluster Autoscaler. (Score: 9/10)**

**Spoken answer:** HPA increases desired replicas, but the scheduler still needs nodes satisfying the Pod's placement and resource requirements. A hard nodeSelector mismatch or taint constraint can leave Pods Pending even when autoscaling is enabled. I would check events, matching node labels, taints, requests and node-pool maxima. I would fix the scheduling configuration instead of blindly increasing capacity.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**M8. During AKS node upgrade a PDB uses minAvailable 3; only three of four desired replicas are Ready. Can it drain? (Score: 7/10)**

**Spoken answer:** If only three Pods are Ready and minAvailable is three, the PDB allows zero voluntary disruptions. The upgrade drain must wait until enough additional healthy application capacity is available. I would investigate the NotReady Pod, safely restore or add a Ready replica, and confirm disruptionsAllowed before resuming. I would avoid a forced drain that can breach the availability floor.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**M9. New Helm deployment produces CrashLoopBackOff with exit code 1. What is your response? (Score: 8/10)**

**Spoken answer:** I would examine Pod events, container last state and previous logs for the failed process. Exit code 1 often points to an application startup failure such as invalid environment configuration or dependency issues, though logs are required to confirm. I would roll back the faulty release if users are affected, verify service recovery and correct the source configuration. I would then redeploy through the normal approval process.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

```bash
kubectl describe pod <pod>
kubectl logs <pod> --previous
helm rollback <release> <revision> --wait
```

**M10. A FastAPI container is OOMKilled at a 512Mi limit. How do you respond? (Score: 8/10)**

**Spoken answer:** OOMKilled indicates the container exceeded available memory, commonly its configured limit. I would inspect the termination reason, memory requests and limits, and whether application behavior or a leak explains the increase. Requests influence placement; limits constrain runtime memory, so increasing requests alone does not necessarily prevent OOMKilled. I would size the workload responsibly and validate node capacity before a Helm change.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**M11. Production Terraform uses a Production WIF connection but accidentally reads Dev remote state. What is the safe action? (Score: 7/10)**

**Spoken answer:** I would block apply immediately because the unexpected plan is not trustworthy. WIF authenticates the Azure principal, while Terraform's backend storage account, container and key determine which state is loaded. I would correct the Production backend, run init -reconfigure and generate a new reviewed plan without migrating Dev state. I would enforce state-container RBAC isolation, branch protections and independent Production approval.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**M12. Design system, app and compute-intensive AKS node pools that tolerate zone failure. (Score: 8/10)**

**Spoken answer:** I would separate critical system Pods, general application Pods and CPU-intensive workers into appropriate node pools. Node labels and required affinity direct scheduling, while taints and tolerations strengthen isolation. I would spread replicas across available zones and verify that surviving zones have enough capacity. HPA and per-pool Cluster Autoscaler limits would handle application demand without uncontrolled cost.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

**M13. Frontend and backend Pods run on different Azure CNI Overlay nodes; Service DNS calls time out. (Score: 8/10)**

**Spoken answer:** Azure CNI Overlay assigns Pods separate overlay addresses while nodes retain VNet addresses. CoreDNS resolves the backend Service name to a ClusterIP, and the Service forwards to eligible backend endpoints. I would test DNS resolution, the ClusterIP and a ready Pod IP separately. I would then check Service selectors, EndpointSlices, ports, NetworkPolicies and relevant Azure rules to isolate the failure.

**Why/how:** Azure reserves five IP addresses per subnet. Validate node capacity, surge and address overlap against the actual Azure VNet and any connected networks before approving Terraform changes.

**M14. Three replicas, maxUnavailable 1 and maxSurge 1, replacement takes 90 seconds; business needs three healthy. (Score: 6/10)**

**Spoken answer:** maxUnavailable one permits availability to fall to two replicas, and maxSurge one allows up to four total Pods during the update. I would use maxUnavailable zero and maxSurge one where capacity permits, keeping all three Ready replicas during a healthy rollout. I would configure realistic readiness and startup probes and a suitable timeout. I would deploy with a version-appropriate Helm rollback-on-failure option and verify the application after release.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

**M15. Security scan finds two Critical and five High vulnerabilities; product team requests urgent Production deployment. (Score: 9/10)**

**Spoken answer:** I would block the release by default because the artifact violates the security gate. I would validate findings with security and development teams and prioritize remediation and rescan. If a genuinely urgent business need warrants an exception, it must be narrow, time-bound, documented and approved by authorized risk owners with compensating controls. I would not permanently disable the gate or bypass the Production approval process.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

## Focused retest — all four evaluated scenarios

These four cases were retested after the comprehensive mock. Scores reflect the actual focused-retake evaluation.

**R1. Helm upgrade of a four-replica Deployment times out: maxUnavailable 0, maxSurge 2; old Pods healthy. (Retest: 6/10)**

**Spoken answer:** maxUnavailable zero requires the rollout controller to preserve four available replicas during an otherwise healthy rollout, while maxSurge two allows up to six total Pods. The new Pods never became Ready, so the Helm wait timeout expired without completing the upgrade. I would inspect Pod events, previous logs and Helm history, then roll back to the prior good revision if required. For future releases, I would enable automatic rollback with Helm 3 --atomic or Helm 4 --rollback-on-failure, with an appropriate timeout.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

```bash
helm history releaseguard-backend
# Helm 3:
helm upgrade releaseguard-backend ./helm/backend --atomic --wait --timeout 5m
```

**R2. Five desired replicas, four Ready, PDB minAvailable 4 and two AKS upgrade surge nodes. (Retest: 7/10)**

**Spoken answer:** The PDB allows zero voluntary disruptions because the four healthy Pods already equal minAvailable. Node pool maxSurge creates temporary nodes, not additional healthy application Pods. I would restore the unhealthy replica or, if the workload supports it, temporarily scale desired replicas to six and wait for a fifth healthy Pod. I would check disruptionsAllowed before restarting the drain and would not force eviction below the protected floor.

**Why/how:** A new Pod being Running is not equivalent to serving traffic. Check readiness and rollout state, use version-correct Helm rollback flags and confirm the last healthy release is serving requests.

```bash
kubectl get pdb <name> -o jsonpath='{.status.disruptionsAllowed}'
kubectl scale deployment/<name> --replicas=6
```

**R3. Production FastAPI ServiceAccount renamed from backend-sa to api-sa; Entra still has old subject. (Retest: 7/10)**

**Spoken answer:** The subject no longer matches the service account identified in the AKS OIDC token, so Entra rejects the federation exchange with AADSTS70021. I would configure subject system:serviceaccount:production:api-sa and verify the issuer and api://AzureADTokenExchange audience. I would confirm the ServiceAccount has the correct azure.workload.identity/client-id annotation and the Pod template has its use label and serviceAccountName. Key Vault permissions are not the initial failure.

**Why/how:** Keep identity authentication, Azure RBAC, Kubernetes authorization and network connectivity separate. Match the exact identity to the failed operation, then apply least privilege and validate the result.

```text
Issuer   = actual AKS OIDC issuer URL
Subject  = system:serviceaccount:production:api-sa
Audience = api://AzureADTokenExchange
```

**R4. Production WIF has Dev state-container access and plans unintended deletion. (Retest: 7/10)**

**Spoken answer:** I would stop the apply and investigate the unexpected deletions before approving anything. Production WIF succeeded because the principal was valid and had broad Dev-container permissions, but Terraform backend selection was still incorrectly configured. I would change the backend to the Production container and key, run terraform init -reconfigure, and create a new reviewed plan. I would prevent recurrence using state-container-scoped permissions, pre-plan backend checks and independent Production approvals.

**Why/how:** WIF authenticates the operation, but Terraform backend settings choose which state is read or modified. Check the environment, key, plan and scope before any apply; verify the resulting state matches live Azure.

```bash
terraform init -reconfigure
terraform plan -out=tfplan
terraform show tfplan
```


## One-page command recall sheet

| Problem | First useful commands or checks |
|---|---|
| CrashLoopBackOff | `kubectl describe pod`, `kubectl logs <pod> --previous` |
| ImagePullBackOff | `kubectl describe pod`, kubelet identity and ACR pull role |
| OOMKilled | Pod last state, previous logs, node allocatable capacity |
| Pending Pod | `kubectl describe pod`, `kubectl get nodes --show-labels` |
| Selector mismatch | Service/Pod labels and `kubectl get endpointslice -A` |
| HTTPRoute 503 | `kubectl describe httproute`, `Accepted` / `ResolvedRefs` |
| DNS/Service failure | `nslookup`, direct ClusterIP and Pod IP tests |
| PDB blocked upgrade | `kubectl get pdb -A`, `kubectl describe pdb <name>` |
| Helm failed upgrade | `helm history`, `helm rollback <release> <revision>` |
| WIF `AADSTS70021` | Entra issuer, subject, audience; SA client-id and Pod label |
| Private AKS API timeout | agent VNet routing, private DNS, TCP 443 |
| Terraform wrong backend | stop apply, inspect state location, `terraform init -reconfigure` |

## Last-minute memory anchors

- **ISA = Issuer, Subject, Audience.** AKS subject: `system:serviceaccount:<namespace>:<name>`.
- **PDB `minAvailable` is the healthy floor, not allowed disruptions.** Read the actual `disruptionsAllowed` status.
- **Deployment `maxSurge` creates extra Pods; AKS node-pool `maxSurge` creates extra nodes.**
- **HPA adds replicas; Cluster Autoscaler adds capacity for unschedulable Pods.**
- **`maxUnavailable: 0` protects rollout replica availability; readiness gates traffic; Helm rollback recovers failed release.**
- **Terraform WIF authenticates; backend configuration chooses state.** Use least-privilege backend RBAC.
- **Azure CNI Overlay: VNet IPs for nodes, separate overlay IPs for Pods.** Avoid connected-network CIDR overlap.
- **CIDR:** `/24=251`, `/25=123`, `/26=59`, `/27=27` Azure usable addresses.
- **Never claim a proposed Prod cluster, Key Vault Pod integration or security control was implemented if it is only an architecture design.**

## Reference documentation

- Azure CNI Overlay: https://learn.microsoft.com/en-us/azure/aks/concepts-network-azure-cni-overlay
- AKS Workload Identity: https://learn.microsoft.com/en-us/azure/aks/workload-identity-overview
- AKS IP planning: https://learn.microsoft.com/en-us/azure/aks/concepts-network-ip-address-planning
- Helm upgrade options: https://helm.sh/docs/helm/helm_upgrade/
- Helm rollback: https://helm.sh/docs/helm/helm_rollback/

*Prepared for interview revision. Production architecture examples are proposals, not claims of completed deployment.*