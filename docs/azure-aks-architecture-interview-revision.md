# Azure Cloud & AKS Architecture — Lead DevOps Interview Revision Guide

**Updated:** 26 December 2026  
**Scope:** Azure, AKS, Kubernetes, networking, identity, security, Terraform and release engineering.  
**Excluded:** Monitoring and observability.  
**Project reference:** `enterprise-devsecops-azure-aks` (Dev implementation; Production examples are proposed designs unless explicitly noted).

## How to use this guide

Speak each answer in **3–5 sentences**: **cause/design decision → evidence or mechanism → concrete action → validation and risk**. Examples are illustrative and should be adapted to the names and values in the actual repository. Memorize the four priority topics first.

## Priority review — four recurring weak areas

### P1. Kubernetes zero-downtime rolling updates and Helm rollback

**Q1. A Deployment has 4 replicas, `maxUnavailable: 0`, `maxSurge: 2`. What happens during a healthy rolling update?**

**Spoken answer:** "The Deployment should maintain four available replicas while allowing up to two additional Pods, so as many as six Pods may temporarily exist. Kubernetes starts replacement Pods and waits for them to become Ready before progressing with removal of the old Pods. Readiness probes are essential because a Running Pod is not necessarily able to serve traffic. This protects availability during the rollout but cannot guarantee zero downtime against unrelated failures or inadequate infrastructure capacity."

```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxUnavailable: 0
    maxSurge: 2
```

**Q2. Helm reports `UPGRADE FAILED: context deadline exceeded`, but the previous four Pods still serve traffic. Why?**

**Spoken answer:** "The new Pods did not become Ready before the Helm timeout, so Helm marked the upgrade failed even though the previous version was still available. I would inspect the replacement Pods, previous logs, readiness probes, configuration and Helm release history. I would return the release to a known-good revision when necessary and validate the application endpoint. I would fix the configuration and use a readiness-aware deployment command with automatic recovery for subsequent releases."

```bash
helm history releaseguard-backend
kubectl describe pod <new-pod>
kubectl logs <new-pod> --previous
helm rollback releaseguard-backend <known-good-revision> --wait
```

**Q3. How do you configure automatic Helm rollback?**

**Spoken answer:** "I would first verify the Helm major version on the deployment agent. In Helm 3 I would use `helm upgrade --atomic --wait --timeout`, which rolls back a failed upgrade. In Helm 4 I would use its documented `--rollback-on-failure` option. I would set a timeout that accommodates startup, and validate rollout status and a real application smoke test after deployment."

```bash
helm version --short
# Helm 3
helm upgrade releaseguard-backend ./helm/releaseguard-backend --atomic --wait --timeout 5m
# Helm 4
helm upgrade releaseguard-backend ./helm/releaseguard-backend --rollback-on-failure --wait --timeout 5m
```

**Q4. A replacement Pod takes 90 seconds to initialize. What should you change?**

**Spoken answer:** "I would confirm whether the startup delay is normal or caused by a defect before changing rollout settings. A correctly configured startup probe can protect slow initialization from premature liveness restarts, while a readiness probe must prevent traffic from reaching an unready Pod. I would retain `maxUnavailable: 0` for the required healthy replica floor and ensure capacity for surge Pods. The Helm timeout and Deployment progress deadline should be reasonable for measured startup behavior."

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

**Spoken answer:** "The PDB currently allows zero voluntary disruptions because only four Pods are healthy and the minimum available count is four. `minAvailable` is the required healthy floor, not the permitted number of evictions. I would investigate the NotReady Pod and restore health before allowing the node drain. I would check the PDB status and its `disruptionsAllowed` field rather than guessing."

```bash
kubectl get pdb -A
kubectl describe pdb <pdb-name>
```

**Q6. AKS node pool `maxSurge: 2` added two nodes, but an upgrade remains blocked by the PDB. Why?**

**Spoken answer:** "Node pool `maxSurge` creates temporary worker-node capacity; it does not create healthy application replicas by itself. If only the minimum required number of application Pods are Ready, Kubernetes cannot voluntarily evict another one. I would investigate the unhealthy Pod, scheduling, resource constraints and PDB status. Increasing node surge or force-draining without resolving application availability risks downtime."

**Q7. What if the NotReady Pod cannot recover but there is spare cluster capacity?**

**Spoken answer:** "I would consider temporarily increasing the Deployment's desired replica count, provided that the application supports horizontal scaling. For example, moving from five to six replicas can create another healthy Pod even when the original unhealthy one remains. I would wait until the new replica is Ready and verify `disruptionsAllowed` is positive before continuing the upgrade. I would not bypass the PDB without an explicit, approved risk decision."

```bash
kubectl scale deployment/<name> --replicas=6  # temporary operational example
kubectl get deployment/<name>
kubectl get pdb <pdb-name>
```

*In Git-managed environments, reconcile temporary changes back to the declared Helm configuration to prevent drift.*

**Q8. How do `maxSurge` values differ between Deployment rolling updates and AKS node-pool upgrades?**

**Spoken answer:** "Deployment `maxSurge` controls additional application Pods during a Deployment rollout. AKS node-pool `maxSurge` controls temporary worker nodes during a node-image or Kubernetes node upgrade. Both require adequate infrastructure capacity, but they operate at different layers. I would check the applicable PDB and readiness conditions when an upgrade cannot progress."

## Batch 1 — Azure networking, subnets, CNI and IP planning

**Q9. How do you calculate usable IPs for `/24`, `/25`, `/26` and `/27` Azure subnets?**

**Spoken answer:** "For IPv4, total addresses equal 2 raised to the power of 32 minus the prefix length. Azure reserves five addresses in each subnet. Therefore /24, /25, /26 and /27 provide 251, 123, 59 and 27 usable addresses respectively. For AKS I size the node subnet for maximum nodes, upgrade surge, future growth and any additional subnet consumers."

| CIDR | Total | Azure usable |
|---|---:|---:|
| /24 | 256 | 251 |
| /25 | 128 | 123 |
| /26 | 64 | 59 |
| /27 | 32 | 27 |

**Q10. A cluster needs 45 nodes, eight upgrade surge nodes and ten spare node IPs. Is `/26` enough?**

**Spoken answer:** "We need 45 plus 8 plus 10, or 63 node addresses. A /26 subnet provides only 59 usable addresses after Azure reservations, so it is short by four. A /25 provides 123 usable addresses and is the smallest of these options that meets the stated requirement. I would also check future capacity and other subnet consumers before approving the plan."

**Q11. What is Azure CNI Overlay and how does it save VNet IP addresses?**

**Spoken answer:** "With Azure CNI Overlay, AKS worker nodes receive addresses from a VNet subnet while Pods receive addresses from a separate overlay CIDR. Pod addresses do not consume addresses from the node subnet. AKS handles Pod connectivity across nodes, while Service networking provides stable destinations for applications. I would ensure node, Pod and Service ranges are correctly sized and do not conflict with connected networks."

**Q12. Why must Pod CIDR avoid overlapping an on-premises network or peered VNet?**

**Spoken answer:** "An overlap creates ambiguous addressing and can cause Pod traffic to be misrouted instead of reaching the intended external resource. I would inventory the VNet, peered VNets, VPN and ExpressRoute routes, Pod CIDR and Service CIDR. Then I would select a non-overlapping address range and assess whether an existing AKS cluster requires migration or replacement. I would make the approved infrastructure change through Terraform."

## Batch 2 — AKS architecture and Kubernetes fundamentals

**Q13. What is the difference between the managed control plane and worker nodes?**

**Spoken answer:** "Azure operates the AKS control plane, including Kubernetes API management and core orchestration components. Worker nodes run the actual application Pods and Kubernetes node services. If the API server is unavailable, existing application Pods may continue serving traffic, but new scheduling and control-plane operations can be affected. I would separate control-plane reachability from data-plane application availability while troubleshooting."

**Q14. How are system and user node pools different?**

**Spoken answer:** "Both are AKS worker-node pools, but system pools are intended for critical Kubernetes system Pods such as CoreDNS. User pools are intended for application workloads and can use different VM sizes and scaling configurations. I would keep application workloads on separate user pools where feasible and provide adequate redundancy for system components. I would manage labels, taints, scaling limits and VM SKUs through Terraform."

**Q15. Does a Deployment guarantee high availability?**

**Spoken answer:** "A Deployment maintains a desired number of replicas using ReplicaSets, but that alone does not guarantee availability. The replicas must be Ready and distributed across adequate nodes and failure domains. I would use readiness probes, topology spread constraints, sufficient capacity and appropriate PDBs. For zone-failure tolerance, I would confirm surviving zones can serve the workload."

## Batch 3 — Kubernetes Services and cross-node networking

**Q16. Compare ClusterIP, NodePort and LoadBalancer.**

**Spoken answer:** "ClusterIP gives a Kubernetes Service an internal stable endpoint for in-cluster communication. NodePort exposes a port on eligible worker nodes, while a LoadBalancer Service integrates with a cloud load balancer. In our platform, the backend stays behind a ClusterIP Service and public access is routed through the managed Istio Gateway. I would avoid exposing internal application Services directly unless there is a documented requirement."

**Q17. The frontend cannot reach backend Service DNS across nodes. How do you isolate the failure?**

**Spoken answer:** "I would first test DNS resolution to determine whether CoreDNS returns the expected ClusterIP. Next, I would test the ClusterIP and then a ready Pod IP, checking ports and EndpointSlices. If DNS fails but ClusterIP works, I would focus on DNS; if ClusterIP fails but Pod IP works, I would focus on the Service configuration. I would also inspect network policies and relevant Azure network rules when connectivity fails across endpoints."

```bash
kubectl get svc
kubectl get endpointslice -A
kubectl get networkpolicy -A
# From a diagnostic Pod: nslookup <svc>; curl http://<cluster-ip>:<port>
```

**Q18. What do Service selectors and EndpointSlices do?**

**Spoken answer:** "A Service selector identifies the Pods that should receive traffic by matching their labels. EndpointSlices record backend endpoints and their readiness information, allowing Service traffic to reach eligible Pods. If selectors do not match Pod labels, the Service may have no ready endpoints even when Pods themselves are Running. I would compare Deployment labels, Service selectors, Service ports and EndpointSlices before changing the Gateway."

## Batch 4 — Public ingress, Istio Gateway, HTTPRoute and TLS

**Q19. Explain our chosen public AKS ingress path.**

**Spoken answer:** "Customers reach the application through a reserved Azure Public IP and Standard Load Balancer. Traffic is delivered to the Azure-managed Istio Gateway, which applies Gateway API HTTPRoute rules such as `/` for frontend and `/api` for backend. The selected rule routes requests to a Kubernetes ClusterIP Service and its ready Pods. The Kubernetes API server is not part of this customer traffic path."

**Q20. `/api` returns HTTP 503 but the backend Service works directly. What do you check?**

**Spoken answer:** "I would prioritize Gateway and HTTPRoute configuration because the backend is already reachable internally. I would check that the HTTPRoute is accepted and its references are resolved, and compare its `backendRefs` name and port with the actual Service. I would correct the route in Git/Helm and retest the public API path. I would also verify the Gateway listener attachment and path handling if the reference values are correct."

```bash
kubectl describe httproute <route-name>
kubectl get gateway -A
kubectl get svc <backend-service> -o yaml
```

**Q21. Where would you terminate TLS?**

**Spoken answer:** "For the proposed Istio Gateway architecture, I would normally configure an HTTPS listener and the appropriate certificate Secret for TLS termination at the Gateway. I would manage certificate access, renewal and HTTP-to-HTTPS behavior according to security requirements. Internal re-encryption or end-to-end TLS may be appropriate for stronger service-to-service requirements. I would validate certificate hostname, expiry and successful external HTTPS traffic."

## Batch 5 — Azure identity, AKS RBAC and security

**Q22. How does Azure RBAC differ from Kubernetes RBAC?**

**Spoken answer:** "Azure RBAC controls permissions on Azure resources, such as the AKS resource group and registry. Kubernetes RBAC controls actions against Kubernetes API resources, including Pods in a namespace. Azure Contributor does not automatically grant Pod deletion privileges; where Kubernetes RBAC is used, I would create a namespace-scoped Role and bind it to the appropriate group. AKS can alternatively use Azure RBAC for Kubernetes authorization when configured."

**Q23. Why can Azure DevOps push to ACR while AKS Pods fail with ImagePullBackOff?**

**Spoken answer:** "The pipeline and AKS use separate identities and authorization paths. Azure DevOps may push using its WIF service connection, while AKS typically pulls using its kubelet managed identity. I would verify that the current kubelet identity has appropriate permissions on the actual ACR and confirm the image reference and Pod events. For standard ACR RBAC the pull role is `AcrPull`; an ABAC-enabled registry uses its applicable repository-reader role."

```bash
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci \
  --query identityProfile.kubeletidentity.objectId -o tsv
kubectl describe pod <pod-name>
```

**Q24. A Pod gets `AADSTS70021` after changing ServiceAccount. What do you verify?**

**Spoken answer:** "This suggests the projected Kubernetes OIDC token does not match an Entra federated identity credential. I would verify issuer, subject and audience, particularly the subject `system:serviceaccount:<namespace>:<serviceaccount>`. I would also check the Pod's `serviceAccountName`, its workload identity label and the ServiceAccount client ID annotation. Raising Key Vault permissions will not fix authentication failing at token exchange."

```yaml
# ServiceAccount metadata annotation
azure.workload.identity/client-id: "<CLIENT_ID>"
# Pod template metadata label
azure.workload.identity/use: "true"
# Pod spec
serviceAccountName: api-sa
```

**Q25. How do AKS Workload Identity and Azure DevOps WIF differ?**

**Spoken answer:** "Both use OIDC federation with Microsoft Entra, but they authenticate different workloads. AKS Workload Identity uses the Kubernetes ServiceAccount subject, including namespace and account name, for a Pod accessing an Azure resource. Azure DevOps WIF authenticates the pipeline through its service connection, whose actual issuer and subject should be taken from that connection's configuration. Neither mechanism by itself grants Kubernetes API private-network connectivity or unlimited Azure RBAC permissions."

## Batch 6 — Scaling, upgrades and availability

**Q26. How do HPA and Cluster Autoscaler work together?**

**Spoken answer:** "HPA adjusts application replicas based on configured workload metrics such as CPU utilization. The Kubernetes scheduler tries to place those replicas on eligible worker nodes. If Pods cannot be scheduled because of insufficient node capacity, Cluster Autoscaler may add nodes within the pool's limits. I would validate Pod resource requests, node pool limits and scheduling events, rather than assuming autoscaling fixes selector or taint mismatches."

**Q27. What happens when `nodeSelector` matches no node-pool labels?**

**Spoken answer:** "The scheduler cannot place the Pod because no node satisfies its hard placement constraint. Adding more nodes with the same incorrect labels would not solve the issue. I would compare the Pod selector against actual node labels and correct the intended placement configuration through Git/Helm. I would also check taints and tolerations before validating the newly scheduled Pods."

**Q28. How do you handle an AKS upgrade that is stuck draining nodes?**

**Spoken answer:** "I would inspect the node-drain failure and the application's PodDisruptionBudget before forcing any operation. If the PDB has no allowed disruptions, I would restore unhealthy replicas or add healthy replicas safely if capacity permits. I would validate surge-node quota and subnet capacity as well as the application readiness. I would resume the supported upgrade only after the remaining application replicas can maintain the availability target."

## Batch 7 — Production AKS troubleshooting

**Q29. How do you troubleshoot `CrashLoopBackOff` after a Helm release?**

**Spoken answer:** "CrashLoopBackOff means the container repeatedly fails and Kubernetes backs off before restarting it. I would inspect Pod termination reasons and previous container logs, then check environment variables, Secrets, startup dependencies and probe configuration. If the new release caused production impact, I would restore the last known-good Helm revision and verify the application endpoint. I would then fix the root cause and add preventive rollout checks."

```bash
kubectl describe pod <pod-name>
kubectl logs <pod-name> --previous
helm history <release>
helm rollback <release> <good-revision> --wait
```

**Q30. How do you troubleshoot `OOMKilled` and exit code 137?**

**Spoken answer:** "OOMKilled indicates that the container was terminated due to an out-of-memory condition, with exit code 137 reflecting SIGKILL. Memory requests influence Pod scheduling, while limits constrain maximum runtime memory. I would inspect the Pod's last state and previous logs, assess workload requirements and possible leaks, and check node capacity. I would change requests and limits in Git-managed Helm values only after determining appropriate sizing."

**Q31. A Pod requests 4 CPUs but each node has 2 vCPUs. Will Cluster Autoscaler solve it?**

**Spoken answer:** "No, because no single node of the current SKU has enough allocatable CPU for a four-CPU Pod request. Adding more identical two-vCPU nodes cannot combine capacity to schedule that Pod. I would validate the actual workload request and either right-size the request or use a larger worker-node SKU. Node-pool changes would be reviewed and applied through Terraform."

## Batch 8 — Enterprise design and production decisions

**Q32. When would you prefer private AKS over a public API with authorized IP ranges?**

**Spoken answer:** "For strict production control-plane exposure requirements, I would generally choose a private AKS API, while considering the complexity and operational cost of private connectivity. Customers can still access the application through a separate public Load Balancer and Istio Gateway; they do not use the Kubernetes API server. The Azure DevOps deployment agent must be network-connected to the private endpoint, for example through a VNet-connected self-hosted agent or appropriately connected Managed DevOps Pool. WIF handles authentication but cannot make an unreachable private API reachable."

**Q33. How would you design system, app and CPU-intensive node pools for availability?**

**Spoken answer:** "I would separate critical Kubernetes components into a system pool, general application Pods into a user pool, and CPU-intensive processing into a suitably sized dedicated user pool. Labels and required node affinity direct placement, while taints and matching tolerations can enforce stronger isolation. I would configure HPA and per-pool Cluster Autoscaler limits with realistic resource requests. For high availability, I would distribute replicas across supported zones using topology spread constraints and verify surviving-zone capacity."

**Q34. How would you isolate Dev and Prod Terraform state and deployment permissions?**

**Spoken answer:** "I would reuse infrastructure modules while maintaining separate Dev and Prod root configurations and independent remote states. Each pipeline would use a dedicated WIF service connection with access restricted to the appropriate subscription/resources and state backend. Before planning, I would validate the backend storage account, container, key and Azure subscription. Production apply would run only from a reviewed plan with branch protections and independent approval."

**Q35. Production pipeline plans unexpected deletion while connected to Dev state. What is the safe response?**

**Spoken answer:** "I would stop the pipeline before apply and verify whether anything was already changed. The production WIF connection does not select the state backend, so I would correct the production backend configuration, reinitialize without migrating Dev state and produce a fresh plan. I would verify the Azure subscription and expected resources, and submit the new plan for review. I would enforce backend-specific RBAC and automated configuration assertions to prevent cross-environment state access."

```bash
# Run only after correcting production backend configuration
terraform init -reconfigure
terraform plan -out=tfplan
terraform show tfplan
```

**Q36. A production image has Critical/High vulnerabilities and a failed gate. What do you do?**

**Spoken answer:** "I would block the release by default because it violates our security policy. I would validate findings with development and security teams, prioritize fixes and rescan the corrected artifact. If a release is genuinely business-critical, a narrowly scoped time-bound exception would require the organization's authorized security and business risk approval. I would not permanently disable the scanning gate, and I would track remediation to closure."

```bash
trivy image --severity HIGH,CRITICAL --exit-code 1 "$IMAGE"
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