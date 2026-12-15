# ADR-001: Environment and Implementation Strategy

## Status
Accepted

## Context
The project aims to implement a secure, maintainable,
cost-effective enterprise DevSecOps platform on Azure.

## Decision
- Design development and production environments together.
- Implement and validate development end to end first.
- Provision production only after development validation.
- Use reusable Terraform modules and separate state containers.
- Use separate environment-specific WIF service connections.
- Use restricted public AKS for development.
- Use private AKS for production.
- Use Azure CNI Overlay with Cilium.
- Use Microsoft-hosted Azure DevOps agents for development.
- Evaluate network-integrated agents or GitOps for production.
- Reuse Helm charts and pipeline templates.
- Follow the Build Once, Deploy Many principle.
- Reserve non-overlapping network ranges for future expansion.

## Network Address Plan
- Future Hub VNet: 10.0.0.0/16
- Dev VNet: 10.10.0.0/16
- Prod VNet: 10.20.0.0/16

## Security and Cost Trade-offs
- Initial Terraform state storage uses a public endpoint
  with Entra ID authentication and container-level RBAC.
- Shared key authentication and anonymous access are disabled.
- AKS API authorized IP ranges must be finalized before
  development cluster provisioning.
- Production private networking and high availability
  will be implemented in a later phase.
- Monthly budget target is INR 2000.
- Azure budgets provide alerts, not hard spending limits.

## Consequences
- Reduced initial infrastructure costs.
- Reduced implementation complexity.
- Consistent architecture across environments.
- Production-specific connectivity, security and recovery
  require separate validation before production release.
