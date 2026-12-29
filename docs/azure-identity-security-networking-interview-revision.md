# Priority 6 — Azure Identity, Security & Networking Interview Revision Guide

> **Cornell quick-revision format:** The **Cue** column is the interview question. **Notes** contain only two short bullets: the answer and one supporting fact or command. Review the cues without looking at the notes, then summarize each group aloud.
> **Experience boundary:** ReleaseGuard currently uses GitHub, Azure DevOps WIF, Terraform, ACR and Dev AKS for FastAPI, Vite/Nginx and PostgreSQL. Production and advanced enterprise controls are proposed unless verified. **Do not claim unimplemented work.**
> **Scope:** Interview prep only; no Monitoring / Observability / SRE. Existing mock grades are retained when recorded in question headings; unattempted mocks are not graded.

**Original guide context:** Lead DevOps interview companion: 40 preparation Q&A plus 15 strict mock scenarios with model answers (not attempted, no scores). Scope: Identity and security/network engineering; no monitoring/observability/SRE content.

## Cornell cue-and-notes pages

### Cornell page 1 — Batch 1 — Questions 1–5

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q1.** Service principal vs managed identity? | • **Answer:** I use a managed identity for Azure-hosted workloads that support it and a service principal when an application identity is needed across supported environments.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q2.** System-assigned vs user-assigned managed identity? | • **Answer:** A system-assigned identity follows one resource's lifecycle, while a user-assigned identity can be created and managed independently and attached to multiple resources.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q3.** What is Microsoft Entra ID in Azure? | • **Answer:** I use Microsoft Entra ID as the identity and authentication system for users, applications and service principals.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q4.** What is Workload Identity Federation? | • **Answer:** I would authenticate Azure DevOps to Azure using the existing WIF service connection rather than a saved client secret.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q5.** Troubleshoot AADSTS700213? | • **Answer:** I would inspect the actual OIDC token claims and Entra federated credential issuer, subject and audience.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |

**Cornell summary:** I use a managed identity for Azure-hosted workloads that support it and a service principal when an application identity is needed across supported environments.

### Cornell page 2 — Batch 2 — Questions 6–10

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q6.** Why separate Dev and Prod identities? | • **Answer:** I would give Dev and Production distinct identities and scopes so a compromised Dev pipeline cannot deploy to Production.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q7.** What is Azure RBAC scope? | • **Answer:** I would assign the least privilege at the narrowest practical resource scope: resource, resource group or subscription.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q8.** Built-in roles vs custom roles? | • **Answer:** I prefer built-in roles when they satisfy requirements and maintainability. If they are too broad, I would review whether a custom role is justified and maintain it as code with security approval.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q9.** AKS kubelet versus control-plane identity? | • **Answer:** I separate the kubelet identity used for node-level tasks such as ACR pulls from identities used to manage Azure cluster resources.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q10.** AKS Workload Identity for Pods? | • **Answer:** I would federate a Kubernetes service account to a narrowly scoped Entra workload identity for an application needing Azure resources.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |

**Cornell summary:** I would give Dev and Production distinct identities and scopes so a compromised Dev pipeline cannot deploy to Production.

### Cornell page 3 — Batch 3 — Questions 11–15

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q11.** How do you secure Azure Key Vault? | • **Answer:** I would use Entra RBAC or a deliberate access-policy model, restrict networking, and give an identity only necessary secret permissions.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q12.** Key Vault versus Kubernetes Secrets? | • **Answer:** I would use Key Vault as a managed secret store for cloud-managed credentials, while Kubernetes Secrets remain Kubernetes resources consumed by Pods.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q13.** What is a VNet and subnet? | • **Answer:** I would isolate AKS nodes and infrastructure in appropriately sized VNets/subnets and reserve address capacity for upgrades.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q14.** Azure CNI Overlay vs flat Azure CNI? | • **Answer:** Overlay uses a separate Pod CIDR rather than allocating VNet addresses per Pod. I would verify routing, subnet sizing, and network-policy capabilities for the chosen mode.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q15.** What does an NSG control? | • **Answer:** I would use NSG rules to filter network flows at the subnet or NIC boundary. I would examine priority, inbound/outbound direction and effective rules when connectivity fails.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |

**Cornell summary:** I would use Entra RBAC or a deliberate access-policy model, restrict networking, and give an identity only necessary secret permissions.

### Cornell page 4 — Batch 4 — Questions 16–20

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q16.** NSG versus Azure Firewall? | • **Answer:** An NSG provides basic stateful IP/port filtering at network interfaces, while Azure Firewall provides centralized network/application filtering and governance.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q17.** Public versus private endpoints? | • **Answer:** A private endpoint maps supported PaaS services to a private IP inside our VNet; a public endpoint is reachable through public networking subject to controls.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q18.** Private endpoint DNS troubleshooting? | • **Answer:** I would inspect DNS resolution from the actual AKS runner or Pod network, check the private DNS zone and VNet links, and compare the resolved IP to the private endpoint address.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q19.** What is a Private DNS zone? | • **Answer:** I would use Private DNS zones to resolve Azure private endpoint names to private addresses inside linked VNets.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q20.** AKS API private versus public access? | • **Answer:** I would choose private API access where feasible and ensure deployment agents have approved network reachability.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |

**Cornell summary:** An NSG provides basic stateful IP/port filtering at network interfaces, while Azure Firewall provides centralized network/application filtering and governance.

### Cornell page 5 — Batch 5 — Questions 21–25

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q21.** What is authorized IP ranges for AKS? | • **Answer:** I would allow only approved public source addresses to reach a public cluster API endpoint and manage them through Terraform.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q22.** What are route tables and UDRs? | • **Answer:** I would use user-defined routes to control traffic next hops for approved Azure network designs. I would verify that routing does not break AKS, DNS, ACR or platform endpoint access.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q23.** What is NAT Gateway used for? | • **Answer:** I would use NAT Gateway for predictable outbound SNAT for supported subnet workloads. I would consider port availability and public egress requirements alongside Azure Firewall choices.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q24.** Public Load Balancer vs Application Gateway? | • **Answer:** A Standard Load Balancer operates at L4, while Application Gateway provides Layer-7 HTTP routing and optional WAF capabilities.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q25.** How does TLS termination fit the ingress design? | • **Answer:** I would define where TLS is terminated at the gateway and how certificates are managed. I would enforce a supported TLS policy and verify external HTTPS plus backend route behavior.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |

**Cornell summary:** I would allow only approved public source addresses to reach a public cluster API endpoint and manage them through Terraform.

### Cornell page 6 — Batch 6 — Questions 26–30

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q26.** What is Azure Policy? | • **Answer:** I would use Azure Policy to enforce or audit required platform controls across subscriptions, such as permitted configurations or resource locations.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q27.** What is Defender for Cloud in DevSecOps? | • **Answer:** I would evaluate Defender for Cloud recommendations and supported workload protections as another layer of platform security.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q28.** How do you secure Terraform state in Azure Blob? | • **Answer:** I would use a dedicated Azure storage account/container with scoped data-plane access, encryption and secure network rules.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q29.** Terraform WIF troubleshooting? | • **Answer:** I would verify the Azure DevOps service connection, federated credential claims and service identity's Azure role scope.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q30.** How do you avoid storing DB passwords in Terraform state? | • **Answer:** I would use approved Azure mechanisms for generating and delivering secret values, recognizing that some resources may still put sensitive arguments in Terraform state.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |

**Cornell summary:** I would use Azure Policy to enforce or audit required platform controls across subscriptions, such as permitted configurations or resource locations.

### Cornell page 7 — Batch 7 — Questions 31–35

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q31.** What is Azure resource locking? | • **Answer:** I would apply appropriate CanNotDelete locks to critical infrastructure where operationally justified. I would document who can remove the lock and how Terraform changes interact with it.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q32.** How do managed identities authenticate to Key Vault? | • **Answer:** I would grant the workload identity the appropriate Key Vault data role or access-policy permission and use its managed token.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q33.** Troubleshoot 403 Key Vault access? | • **Answer:** I would determine whether 403 comes from RBAC/access policy, firewall/private endpoint restrictions or wrong identity.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q34.** What is ACR private endpoint impact on AKS? | • **Answer:** I would verify node DNS and routing to ACR private endpoints and image pull identity authorization. ACR's login and data endpoints must be accessible as required by the registry configuration.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q35.** ACR RBAC versus ABAC roles? | • **Answer:** For standard ACR roles, AcrPush and AcrPull authorize publishing and pulling. In repository-permissions ABAC mode, I would use scoped repository Writer and Reader roles with conditions.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |

**Cornell summary:** I would apply appropriate CanNotDelete locks to critical infrastructure where operationally justified.

### Cornell page 8 — Batch 8 — Questions 36–40

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q36.** How do you restrict storage account public network access? | • **Answer:** I would use private connectivity and firewall rules as supported by the consuming pipelines and services.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q37.** What is DDoS Protection versus WAF? | • **Answer:** I would distinguish volumetric/network DDoS defenses from web application filtering against HTTP attacks.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q38.** How do you manage Azure network changes safely? | • **Answer:** I would plan routing, DNS and access changes in Terraform with review and staged Dev tests.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q39.** What is separation of duties for Production deployment? | • **Answer:** I would separate code review, pipeline editing, Azure role administration and Production approval wherever practical.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |
| **Q40.** Design identity and networking for ReleaseGuard AKS. | • **Answer:** I would use Terraform-managed networking, scoped identities, WIF for pipelines, kubelet ACR pull and controlled API access.<br>• **Fact:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change… |

**Cornell summary:** I would use private connectivity and firewall rules as supported by the consuming pipelines and services.

### Cornell page 9 — Part B — 15 scenario mock questions with model answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M1.** Azure DevOps WIF token fails AADSTS700213 | • **Answer:** I would identify the exact trust boundary before making a change. Compare actual issuer/subject/audience to federated credential; correct trust, then check RBAC.<br>• **Fact:** State the enforcing control and verify the result. |
| **M2.** Kubelet cannot pull from ABAC-enabled ACR | • **Answer:** I would identify the exact trust boundary before making a change. Inspect registry ABAC mode, grant repository Reader to kubelet identity, and test exact digest pull.<br>• **Fact:** State the enforcing control and verify the result. |
| **M3.** Public AKS API connection suddenly rejected | • **Answer:** I would identify the exact trust boundary before making a change. Check authorized IP ranges and runner egress IP; restore controlled access via Terraform without opening 0.0.0.0/0.<br>• **Fact:** State the enforcing control and verify the result. |
| **M4.** Private endpoint resolves to public IP | • **Answer:** I would identify the exact trust boundary before making a change. Check private DNS zone records and VNet link plus resolver forwarding; validate from the actual client network.<br>• **Fact:** State the enforcing control and verify the result. |
| **M5.** Key Vault returns 403 from AKS Pod | • **Answer:** I would identify the exact trust boundary before making a change. Verify workload identity, data-plane RBAC and vault network ACL separately; don't grant Contributor globally.<br>• **Fact:** State the enforcing control and verify the result. |

**Cornell summary:** I would identify the exact trust boundary before making a change. Compare actual issuer/subject/audience to federated credential; correct trust, then check RBAC.

### Cornell page 10 — Part B — 15 scenario mock questions with model answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M6.** Terraform backend inaccessible after storage firewall change | • **Answer:** I would identify the exact trust boundary before making a change. Check backend storage DNS/firewall and agent location; create an approved private network path and keep state unchanged.<br>• **Fact:** State the enforcing control and verify the result. |
| **M7.** NAT Gateway egress IP differs from allowlist | • **Answer:** I would identify the exact trust boundary before making a change. Inspect subnet NAT association and actual client egress; coordinate allowlist update through IaC.<br>• **Fact:** State the enforcing control and verify the result. |
| **M8.** Ingress 503 after NSG update | • **Answer:** I would identify the exact trust boundary before making a change. Trace LB to Gateway to HTTPRoute and Service; inspect NSG effective flows and ready endpoints.<br>• **Fact:** State the enforcing control and verify the result. |
| **M9.** Unauthorized Dev pipeline obtains Prod ACR push | • **Answer:** I would identify the exact trust boundary before making a change. Audit service-connection permissions and Azure role scope; revoke broad role and isolate Prod identity.<br>• **Fact:** State the enforcing control and verify the result. |
| **M10.** AKS node pool surge fails IP exhaustion | • **Answer:** I would identify the exact trust boundary before making a change. Check subnet free addresses, CNI mode and surge requirements; expand network through Terraform before upgrade.<br>• **Fact:** State the enforcing control and verify the result. |

**Cornell summary:** I would identify the exact trust boundary before making a change.

### Cornell page 11 — Part B — 15 scenario mock questions with model answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M11.** ACR Private Link works from VNet but not hosted runner | • **Answer:** I would identify the exact trust boundary before making a change. Use approved connected runner or approved public registry path; don't assume hosted runner has private network access.<br>• **Fact:** State the enforcing control and verify the result. |
| **M12.** Kubernetes Pod cannot get Key Vault token | • **Answer:** I would identify the exact trust boundary before making a change. Verify service-account annotation, OIDC issuer, federated subject and Azure role plus Pod identity injection.<br>• **Fact:** State the enforcing control and verify the result. |
| **M13.** Overbroad Contributor scope detected | • **Answer:** I would identify the exact trust boundary before making a change. Replace broad assignment with minimum data-plane and deployment roles at resource scope, verify denied operations.<br>• **Fact:** State the enforcing control and verify the result. |
| **M14.** New NSG rule breaks backend DB traffic | • **Answer:** I would identify the exact trust boundary before making a change. Test actual packet path and priority, identify source/destination ports and restore minimum allowed traffic via Terraform.<br>• **Fact:** State the enforcing control and verify the result. |
| **M15.** Design Azure security baseline for 50 teams | • **Answer:** I would identify the exact trust boundary before making a change.<br>• **Fact:** `- task: AzureCLI@2` |

**Cornell summary:** I would identify the exact trust boundary before making a change. Use approved connected runner or approved public registry path; don't assume hosted runner has private network access.

## Last-minute Cornell recall

- **Cause:** Name the failing layer, not only the symptom.
- **Control:** State the precise YAML, IAM, Terraform, Docker, Helm or Kubernetes mechanism that enforces the fix.
- **Proof:** Give one command or observable result that confirms success.
- **ReleaseGuard:** Distinguish current Dev implementation from proposed Production and platform governance.

**Coverage:** 55 original question/scenario cues retained (Q: 40, M: 15). The former long prose and large example blocks were deliberately replaced with concise Cornell notes. GitHub PR diff preserves the original for reference.
