# Enterprise DevSecOps — Interview Guide

Version 0.3 | Phases 1–3 | Lead DevOps / DevSecOps Engineer

Use these answers as talking points, not scripts. Explain the decision, implementation and trade-off in your own words. This is a personal lab, not a production deployment.

## Phase 1 — Architecture and design

**1. Explain your project.** I am building an Azure DevSecOps platform with GitHub, Azure DevOps YAML pipelines, Terraform and planned AKS application deployments. The foundation and secure pipeline integration are implemented; application delivery and monitoring are next.

**2. Why Azure DevOps rather than GitHub Actions?** Both are capable. I chose Azure DevOps for its service connections, resource-level checks and enterprise delivery governance.

**3. Why design Dev and Prod together?** Consistent architecture and reusable modules reduce redesign. Deploying Dev first reduces cost and risk.

**4. How do you isolate environments?** Separate state containers are implemented. Separate VNets, subnets and environment identities are planned, with non-overlapping address ranges and future hub-and-spoke support.

**5. How do you control costs?** Subscription budget alerts at INR 2,000, minimal infrastructure and planned on-demand AKS usage. Alerts are not spending caps.

## Phase 2 — Terraform bootstrap

**6. What is bootstrapping?** Creating the foundation that other Terraform deployments depend on: resource group, storage, state containers, access, lock and budget.

**7. How do you create a backend that does not exist?** Start with local state and Azure CLI authentication, create the backend, verify access, then run `terraform init -migrate-state`.

**8. Why remote state?** Centralized infrastructure records, collaboration, locking and recovery.

**9. How does Azure state locking work?** Blob leases prevent concurrent operations on the same state.

**10. How is state secured?** Entra authentication, scoped RBAC, disabled shared keys and anonymous blob access, encryption, versioning, soft delete and a management lock. The lock does not protect blob data-plane deletes.

**11. Why separate state containers?** Different lifecycles and scoped data-plane permissions reduce accidental cross-environment changes. They share a storage account in this lab.

**12. What if apply fails halfway?** Inspect state and actual resources, generate a fresh plan, and resolve the remaining issue. I used this approach when creating the storage lock failed transiently.

**13. How do you detect drift?** Terraform plan refreshes resource information and compares actual and desired configuration. Investigate unexpected changes before applying.

**14. Why commit the provider lock file?** It records provider selections and checksums for reproducible, verifiable installations.

**15. Is the backend production-ready?** No. Public network access is a documented lab exception for hosted agents. Private connectivity, diagnostics and recovery testing remain open.

## Phase 3 — Azure DevOps and security

**16. What is WIF?** Workload Identity Federation enables short-lived Azure authentication without storing a permanent client secret.

**17. How does WIF work?** Azure DevOps obtains an OIDC token. Entra validates issuer, subject and audience against the federated credential and exchanges it for an access token.

**18. Authentication versus authorization?** WIF establishes identity; Azure RBAC determines permitted actions.

**19. Which RBAC roles did you assign?** Contributor on the bootstrap resource group, Storage Blob Data Contributor on the bootstrap container and Cost Management Reader at subscription scope. Full bootstrap apply permissions are intentionally not granted.

**20. Why is Contributor insufficient for state access?** Management-plane access differs from blob data-plane access, which requires a suitable data role.

**21. Why Microsoft-hosted agents?** Managed ephemeral execution without maintaining agent infrastructure. Private production access requires a different connectivity design.

**22. Variable Groups versus Key Vault?** Variable Groups hold shared pipeline configuration. Key Vault provides dedicated secret lifecycle management and auditing. Key Vault is planned for application secrets; WIF avoids Azure client secrets.

**23. Explain the bootstrap pipeline.** Manual main-branch run: checkout, install pinned Terraform and Trivy with checksum verification, format check, reporting-only IaC scan, WIF authentication, remote init, validate and plan. No apply.

**24. How do you restrict unauthorized branches?** GitHub main ruleset and Azure DevOps Branch control on the service connection and Variable Group. Checks are external to YAML.

**25. What is defense in depth?** Independent layers: protected branch, YAML conditions, resource checks, WIF and scoped RBAC. No single layer is sufficient.

**26. How did you test security?** Main passed both checks; temporary test/branch-control removed the YAML condition and failed both resource checks before execution (build 57). The test branch was deleted without merging.

**27. How did you fix provider checksum mismatch?** Generate lock-file checksums for macOS ARM64 and Linux AMD64 with `terraform providers lock -platform=darwin_arm64 -platform=linux_amd64`, commit and run fresh from main.

**28. Why did local and pipeline plans differ?** Pipeline budget email configuration differed from local inputs. Aligning the variable resolved the proposed notification update; both plans showed no changes.

**29. Why Trivy?** One tool supports IaC, image, dependency, filesystem secret and Kubernetes scanning. Only bootstrap IaC reporting is implemented so far.

**30. Does the pipeline block vulnerabilities?** Not yet. Reporting mode is a documented lab decision; blocking gates and production remediation are pending.

## Senior-level follow-ups

**Why are branch checks outside YAML important?** A branch author can modify YAML but cannot ordinarily change resource administrator checks. Our negative test demonstrates this for the configured resources.

**Does WIF eliminate all secrets?** No. It eliminates stored Azure client secrets for this authentication flow; application secrets still need secure handling.

**Does a successful plan guarantee apply success?** No. Permissions, quota, concurrency and changes between plan and apply can still cause failures.

**Is this production governance?** No. Independent approvals, mandatory CI gates, private connectivity, diagnostics and recovery validation remain pending. Zero reviewer approvals is a solo-lab choice.

## Revision technique

For every question, recall three things: why we chose it, how we implemented it, and one limitation. Use the implementation guide and repository for exact commands. Update this guide after each validated phase.
