# Priority 6 — Azure Identity, Security & Networking Interview Revision Guide

> **Lead DevOps interview companion:** 40 preparation Q&A plus 15 strict mock scenarios with model answers (not attempted, no scores). **ReleaseGuard:** Dev AKS `aks-devsecops-dev-ci`, RG `rg-devsecops-dev-ci`, ACR `acrdevsecopsdevci`, Azure DevOps WIF connection `sc-azure-dev-wif`; Terraform-managed Dev. Distinguish implemented state from proposed Production/private endpoint and network security designs.
>
> **Scope:** Identity and security/network engineering; no monitoring/observability/SRE content.

## Part A — 40 preparation questions

## Batch 1 — Questions 1–5

### Q1. Service principal vs managed identity?

**Spoken answer:** “I use a managed identity for Azure-hosted workloads that support it and a service principal when an application identity is needed across supported environments. I prefer short-lived tokens or federation rather than client secrets. I assign only the necessary Azure RBAC roles.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az identity show -g <rg> -n <identity>
```

### Q2. System-assigned vs user-assigned managed identity?

**Spoken answer:** “A system-assigned identity follows one resource's lifecycle, while a user-assigned identity can be created and managed independently and attached to multiple resources. I choose based on ownership, blast radius and lifecycle needs. I avoid sharing a high-privilege identity broadly.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az identity list -g <rg> -o table
```

### Q3. What is Microsoft Entra ID in Azure?

**Spoken answer:** “I use Microsoft Entra ID as the identity and authentication system for users, applications and service principals. I separate authentication from Azure RBAC authorization. Pipeline and kubelet identities need explicit Azure permissions after authenticating.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az ad sp show --id <app-id>
```

### Q4. What is Workload Identity Federation?

**Spoken answer:** “I would authenticate Azure DevOps to Azure using the existing WIF service connection rather than a saved client secret. The token exchange trusts a configured issuer, subject and audience, and Azure RBAC limits permitted actions. I would verify the service connection and narrow the federated trust.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
sc-azure-dev-wif → AzureCLI@2
```

### Q5. Troubleshoot AADSTS700213?

**Spoken answer:** “I would inspect the actual OIDC token claims and Entra federated credential issuer, subject and audience. A typo, changed service connection or unsupported trust format can cause no matching federated credential. I would correct the trust and verify RBAC separately.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az ad app federated-credential list --id <application-object-id>
```

## Batch 2 — Questions 6–10

### Q6. Why separate Dev and Prod identities?

**Spoken answer:** “I would give Dev and Production distinct identities and scopes so a compromised Dev pipeline cannot deploy to Production. I would enforce protected approvals for Production and restrict who can use each service connection. I would verify no alternative identity has broad contributor rights.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az role assignment list --assignee <principal-object-id> --all -o table
```

### Q7. What is Azure RBAC scope?

**Spoken answer:** “I would assign the least privilege at the narrowest practical resource scope: resource, resource group or subscription. Role inheritance applies downward from parent scopes, so I check inherited assignments. I would avoid Contributor at subscription scope for a simple ACR push.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az role assignment list --scope <resource-id> --include-inherited
```

### Q8. Built-in roles vs custom roles?

**Spoken answer:** “I prefer built-in roles when they satisfy requirements and maintainability. If they are too broad, I would review whether a custom role is justified and maintain it as code with security approval. I would test actual allowed and denied operations.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az role definition list --name AcrPull
```

### Q9. AKS kubelet versus control-plane identity?

**Spoken answer:** “I separate the kubelet identity used for node-level tasks such as ACR pulls from identities used to manage Azure cluster resources. I verify the correct principal receives pull permission. I would not reuse the CI publishing identity for node image pulling.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query identityProfile.kubeletidentity
```

### Q10. AKS Workload Identity for Pods?

**Spoken answer:** “I would federate a Kubernetes service account to a narrowly scoped Entra workload identity for an application needing Azure resources. I would configure the OIDC issuer and service-account subject and restrict token access. I would not give every Pod the node identity.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
kubectl get serviceaccount -n <namespace>
```

## Batch 3 — Questions 11–15

### Q11. How do you secure Azure Key Vault?

**Spoken answer:** “I would use Entra RBAC or a deliberate access-policy model, restrict networking, and give an identity only necessary secret permissions. I would separate secret administration from secret consumption. I would avoid exporting secrets into logs or Terraform state when possible.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az keyvault show -n <vault> --query properties.enableRbacAuthorization
```

### Q12. Key Vault versus Kubernetes Secrets?

**Spoken answer:** “I would use Key Vault as a managed secret store for cloud-managed credentials, while Kubernetes Secrets remain Kubernetes resources consumed by Pods. I would choose a supported CSI or synchronization approach when integration is required, with clear rotation handling. Our current ReleaseGuard PostgreSQL uses a Kubernetes Secret and Sealed Secrets.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
kubectl get secret releaseguard-postgresql-auth -n <namespace> -o name
```

### Q13. What is a VNet and subnet?

**Spoken answer:** “I would isolate AKS nodes and infrastructure in appropriately sized VNets/subnets and reserve address capacity for upgrades. I would distinguish node address allocation from overlay Pod address ranges. I would provision the design through Terraform.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az network vnet subnet list -g <rg> --vnet-name <vnet> -o table
```

### Q14. Azure CNI Overlay vs flat Azure CNI?

**Spoken answer:** “Overlay uses a separate Pod CIDR rather than allocating VNet addresses per Pod. I would verify routing, subnet sizing, and network-policy capabilities for the chosen mode. I would not infer Pod addresses are directly routable in the VNet like node addresses.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query networkProfile
```

### Q15. What does an NSG control?

**Spoken answer:** “I would use NSG rules to filter network flows at the subnet or NIC boundary. I would examine priority, inbound/outbound direction and effective rules when connectivity fails. NSGs do not replace Pod-level policy.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az network nsg rule list -g <rg> --nsg-name <nsg> -o table
```

## Batch 4 — Questions 16–20

### Q16. NSG versus Azure Firewall?

**Spoken answer:** “An NSG provides basic stateful IP/port filtering at network interfaces, while Azure Firewall provides centralized network/application filtering and governance. I would choose based on egress inspection, cross-network requirements and cost. I would avoid claiming an NSG can perform every firewall function.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az network firewall list -g <rg> -o table
```

### Q17. Public versus private endpoints?

**Spoken answer:** “A private endpoint maps supported PaaS services to a private IP inside our VNet; a public endpoint is reachable through public networking subject to controls. I would use private endpoints when exposure requirements justify them and validate DNS. I would not confuse Private Link with an internal Kubernetes Service.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az network private-endpoint list -g <rg> -o table
```

### Q18. Private endpoint DNS troubleshooting?

**Spoken answer:** “I would inspect DNS resolution from the actual AKS runner or Pod network, check the private DNS zone and VNet links, and compare the resolved IP to the private endpoint address. I would validate TCP access after name resolution. I would not fix private connectivity by using public DNS records as a shortcut.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
nslookup <service-fqdn>
```

### Q19. What is a Private DNS zone?

**Spoken answer:** “I would use Private DNS zones to resolve Azure private endpoint names to private addresses inside linked VNets. I would control zone links and records through Terraform. Hybrid resolvers may need forwarding configuration.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az network private-dns link vnet list -g <rg> -z <zone> -o table
```

### Q20. AKS API private versus public access?

**Spoken answer:** “I would choose private API access where feasible and ensure deployment agents have approved network reachability. If a public API is used, I would restrict authorized IP ranges and identity permissions. Public customer ingress is a separate networking concern.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query apiServerAccessProfile
```

## Batch 5 — Questions 21–25

### Q21. What is authorized IP ranges for AKS?

**Spoken answer:** “I would allow only approved public source addresses to reach a public cluster API endpoint and manage them through Terraform. I would validate CI agent egress IPs rather than guess. This restricts network reachability but does not replace Kubernetes auth.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query apiServerAccessProfile.authorizedIpRanges
```

### Q22. What are route tables and UDRs?

**Spoken answer:** “I would use user-defined routes to control traffic next hops for approved Azure network designs. I would verify that routing does not break AKS, DNS, ACR or platform endpoint access. Changes belong in Terraform with staged validation.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az network route-table route list -g <rg> --route-table-name <table> -o table
```

### Q23. What is NAT Gateway used for?

**Spoken answer:** “I would use NAT Gateway for predictable outbound SNAT for supported subnet workloads. I would consider port availability and public egress requirements alongside Azure Firewall choices. It does not replace inbound application load balancing.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az network nat gateway list -g <rg> -o table
```

### Q24. Public Load Balancer vs Application Gateway?

**Spoken answer:** “A Standard Load Balancer operates at L4, while Application Gateway provides Layer-7 HTTP routing and optional WAF capabilities. For the current ReleaseGuard design, public Standard LB forwards to the Azure-managed Istio Gateway. I would not insert a second Application Gateway without a documented requirement.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
kubectl get gateway,httproute -A
```

### Q25. How does TLS termination fit the ingress design?

**Spoken answer:** “I would define where TLS is terminated at the gateway and how certificates are managed. I would enforce a supported TLS policy and verify external HTTPS plus backend route behavior. I would avoid trusting an HTTP-only Dev setup as Production-grade TLS.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
kubectl get gateway -n <namespace> -o yaml
```

## Batch 6 — Questions 26–30

### Q26. What is Azure Policy?

**Spoken answer:** “I would use Azure Policy to enforce or audit required platform controls across subscriptions, such as permitted configurations or resource locations. I would distinguish deny effects from audit effects and assign scope deliberately. I would evaluate the policy impact before rollout.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az policy assignment list --scope <scope> -o table
```

### Q27. What is Defender for Cloud in DevSecOps?

**Spoken answer:** “I would evaluate Defender for Cloud recommendations and supported workload protections as another layer of platform security. I would not substitute its findings for Sonatype/Trivy CI gates. Recommendations must be triaged and tied to resource owners.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az security pricing list -o table
```

### Q28. How do you secure Terraform state in Azure Blob?

**Spoken answer:** “I would use a dedicated Azure storage account/container with scoped data-plane access, encryption and secure network rules. I would enable appropriate versioning and recovery safeguards and avoid committing backend credentials. I would rely on native blob lease locking during Terraform operations.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
terraform init -input=false; terraform state list
```

### Q29. Terraform WIF troubleshooting?

**Spoken answer:** “I would verify the Azure DevOps service connection, federated credential claims and service identity's Azure role scope. I would distinguish a token-exchange failure from a 403 authorization error. I would not introduce a long-lived secret merely to bypass OIDC.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az account show -o json
```

### Q30. How do you avoid storing DB passwords in Terraform state?

**Spoken answer:** “I would use approved Azure mechanisms for generating and delivering secret values, recognizing that some resources may still put sensitive arguments in Terraform state. I would protect the state and consider provider-supported passwordless authentication where available. I would never claim sensitive=true removes a value from state.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
terraform show -json <plan> # protect output
```

## Batch 7 — Questions 31–35

### Q31. What is Azure resource locking?

**Spoken answer:** “I would apply appropriate CanNotDelete locks to critical infrastructure where operationally justified. I would document who can remove the lock and how Terraform changes interact with it. A lock isn't a replacement for least privilege or state protection.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az lock list --resource-group <rg> -o table
```

### Q32. How do managed identities authenticate to Key Vault?

**Spoken answer:** “I would grant the workload identity the appropriate Key Vault data role or access-policy permission and use its managed token. I would ensure the workload actually runs in a trusted Azure identity context. I would verify both authorization and network reachability.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az role assignment list --assignee <object-id> --scope <vault-id>
```

### Q33. Troubleshoot 403 Key Vault access?

**Spoken answer:** “I would determine whether 403 comes from RBAC/access policy, firewall/private endpoint restrictions or wrong identity. I would inspect audit evidence and the vault's network settings. I would apply a narrow fix rather than grant blanket administrator privileges.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az keyvault show -n <vault> --query properties.networkAcls
```

### Q34. What is ACR private endpoint impact on AKS?

**Spoken answer:** “I would verify node DNS and routing to ACR private endpoints and image pull identity authorization. ACR's login and data endpoints must be accessible as required by the registry configuration. I would test pull failures from actual AKS nodes rather than developer machines.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
kubectl describe pod <pod> -n <namespace>
```

### Q35. ACR RBAC versus ABAC roles?

**Spoken answer:** “For standard ACR roles, AcrPush and AcrPull authorize publishing and pulling. In repository-permissions ABAC mode, I would use scoped repository Writer and Reader roles with conditions. I would inspect the registry authorization mode first, because role behavior differs.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az acr show -n acrdevsecopsdevci --query roleAssignmentMode
```

## Batch 8 — Questions 36–40

### Q36. How do you restrict storage account public network access?

**Spoken answer:** “I would use private connectivity and firewall rules as supported by the consuming pipelines and services. I would verify the Terraform runner can still reach its backend before changing public access. I would test plan/lock behavior after the change.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
az storage account show -g <rg> -n <account> --query publicNetworkAccess
```

### Q37. What is DDoS Protection versus WAF?

**Spoken answer:** “I would distinguish volumetric/network DDoS defenses from web application filtering against HTTP attacks. I would place protection according to architecture, budget and risk. A WAF does not replace authenticated APIs or secure application code.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
Azure DDoS plan / Application Gateway WAF policy
```

### Q38. How do you manage Azure network changes safely?

**Spoken answer:** “I would plan routing, DNS and access changes in Terraform with review and staged Dev tests. I would preserve a break-glass recovery method and verify application ingress, ACR and cluster API access afterward. I would avoid undocumented portal drift.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
terraform plan -out=tfplan; terraform show tfplan
```

### Q39. What is separation of duties for Production deployment?

**Spoken answer:** “I would separate code review, pipeline editing, Azure role administration and Production approval wherever practical. I would ensure a single application team cannot unilaterally disable security and publish a Prod image. I would audit exceptional bypass use.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
Azure DevOps Required template checks + protected service connections
```

### Q40. Design identity and networking for ReleaseGuard AKS.

**Spoken answer:** “I would use Terraform-managed networking, scoped identities, WIF for pipelines, kubelet ACR pull and controlled API access. The public app ingress would follow Standard LB to Azure-managed Istio Gateway and HTTPRoutes, with internal Service boundaries and protected secrets. I would validate DNS, egress and subnet capacity before Production scale-out.”

**Why/how:** Authenticate the correct principal; verify authorization and network reachability independently; implement the minimum change through approved Terraform or pipeline governance.

**Minimal command:**

```text
Public Standard LB → managed Istio → HTTPRoute; no mandatory extra ILB
```

## Part B — 15 scenario mock questions with model answers

> **Mock score:** Not attempted. When taken: 4 accuracy + 3 implementation + 3 Lead reasoning = 10 each.

### M1. Azure DevOps WIF token fails AADSTS700213

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Compare actual issuer/subject/audience to federated credential; correct trust, then check RBAC. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `az ad app federated-credential list --id <app-object-id>`

### M2. Kubelet cannot pull from ABAC-enabled ACR

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Inspect registry ABAC mode, grant repository Reader to kubelet identity, and test exact digest pull. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `az acr show -n acrdevsecopsdevci --query roleAssignmentMode`

### M3. Public AKS API connection suddenly rejected

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Check authorized IP ranges and runner egress IP; restore controlled access via Terraform without opening 0.0.0.0/0. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query apiServerAccessProfile`

### M4. Private endpoint resolves to public IP

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Check private DNS zone records and VNet link plus resolver forwarding; validate from the actual client network. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `nslookup <service-fqdn>`

### M5. Key Vault returns 403 from AKS Pod

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Verify workload identity, data-plane RBAC and vault network ACL separately; don't grant Contributor globally. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `az keyvault show -n <vault> --query properties`

### M6. Terraform backend inaccessible after storage firewall change

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Check backend storage DNS/firewall and agent location; create an approved private network path and keep state unchanged. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `terraform init -reconfigure`

### M7. NAT Gateway egress IP differs from allowlist

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Inspect subnet NAT association and actual client egress; coordinate allowlist update through IaC. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `az network nat gateway list -g <rg>`

### M8. Ingress 503 after NSG update

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Trace LB to Gateway to HTTPRoute and Service; inspect NSG effective flows and ready endpoints. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `kubectl get gateway,httproute,svc,endpointslices -A`

### M9. Unauthorized Dev pipeline obtains Prod ACR push

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Audit service-connection permissions and Azure role scope; revoke broad role and isolate Prod identity. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `az role assignment list --assignee <principal-id> --all`

### M10. AKS node pool surge fails IP exhaustion

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Check subnet free addresses, CNI mode and surge requirements; expand network through Terraform before upgrade. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `az aks nodepool show -g rg-devsecops-dev-ci --cluster-name aks-devsecops-dev-ci -n <pool>`

### M11. ACR Private Link works from VNet but not hosted runner

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Use approved connected runner or approved public registry path; don't assume hosted runner has private network access. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `nslookup <acr-fqdn>`

### M12. Kubernetes Pod cannot get Key Vault token

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Verify service-account annotation, OIDC issuer, federated subject and Azure role plus Pod identity injection. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `kubectl describe serviceaccount <sa> -n <ns>`

### M13. Overbroad Contributor scope detected

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Replace broad assignment with minimum data-plane and deployment roles at resource scope, verify denied operations. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `az role assignment list --assignee <principal> --all`

### M14. New NSG rule breaks backend DB traffic

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Test actual packet path and priority, identify source/destination ports and restore minimum allowed traffic via Terraform. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `az network nsg rule list -g <rg> --nsg-name <nsg>`

### M15. Design Azure security baseline for 50 teams

**Model spoken answer:** “I would identify the exact trust boundary before making a change. Use distinct environment identities, policy-as-code, private connectivity where justified, scoped RBAC, WIF and guarded network/IaC changes. I would verify the permission or network fix in Dev and preserve authorization evidence before rollout.”

**Check:** `Identity + RBAC + VNet/NSG + protected pipelines + Terraform`

## Part C — Practical reference

### Pipeline authentication (Azure DevOps WIF)

```yaml
- task: AzureCLI@2
  inputs:
    azureSubscription: sc-azure-dev-wif
    scriptType: bash
    scriptLocation: inlineScript
    inlineScript: az account show -o table
```

### Identity and ACR

```bash
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query identityProfile.kubeletidentity.objectId -o tsv
az acr show -n acrdevsecopsdevci --query '{admin:adminUserEnabled,mode:roleAssignmentMode}'
az role assignment list --assignee <principal-object-id> --all -o table
```

### Network checks

```bash
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query networkProfile
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query apiServerAccessProfile
az network nsg list -g rg-devsecops-dev-ci -o table
az network private-endpoint list -g <rg> -o table
```

**Do not run role-assignment or network changes manually in ReleaseGuard** when Terraform is the source of truth. Azure DevOps WIF issuer formats are evolving: check current Microsoft guidance before hardcoding issuer values in new federation configurations. Kubernetes RBAC, Azure RBAC, registry RBAC/ABAC and network ACLs are independent controls.

## Official sources
- [Azure Identity overview](https://learn.microsoft.com/en-us/entra/identity/)
- [Azure workload identity federation](https://learn.microsoft.com/en-us/azure/devops/pipelines/release/configure-workload-identity)
- [Azure security and networking](https://learn.microsoft.com/en-us/azure/architecture/framework/security/)
- [AKS networking](https://learn.microsoft.com/en-us/azure/aks/concepts-network)
- [Azure Private Link](https://learn.microsoft.com/en-us/azure/private-link/private-link-overview)
- [ACR permissions](https://learn.microsoft.com/en-us/azure/container-registry/container-registry-rbac-built-in-roles-overview)

After PR merge: `git switch main && git pull --ff-only origin main && git status && git log -1 --oneline`.
