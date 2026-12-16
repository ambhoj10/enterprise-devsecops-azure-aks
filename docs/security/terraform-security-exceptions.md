# Terraform Security Exceptions

## Overview

This document records temporary security exceptions for the Terraform bootstrap layer of the Enterprise DevSecOps project.

These exceptions apply only to the learning and development environment and do not constitute production security approval.

## Security Findings

| Finding | Severity | Description | Decision |
|---|---|---|---|
| AZU-0012 | Critical | Storage network default action allows access | Temporary exception for Microsoft-hosted Azure DevOps agents |
| AZU-0010 | High | Trusted Microsoft services bypass disabled | Retain configuration to avoid unnecessary network bypass |
| AZU-0057 | Medium | Storage diagnostic logging | Implement during monitoring phase |
| AZU-0060 | Medium | Customer-managed encryption key not configured | Retain Microsoft-managed encryption for development |
| AZU-0058 | Low | Geo-redundant storage not configured | Retain ZRS for development; review production DR requirements |

## Existing Security Controls

- Microsoft Entra ID authentication
- Container-level RBAC
- Shared key authentication disabled
- Anonymous blob access disabled
- HTTPS enforced
- Minimum TLS 1.2
- Infrastructure encryption enabled
- Zone-redundant storage
- Blob versioning enabled
- Blob and container soft delete with 14-day retention
- Azure CanNotDelete management lock
- Terraform prevent_destroy lifecycle protection

## Residual Risks

The storage endpoint remains publicly reachable. Authentication and authorization controls restrict data access but do not provide network isolation.

## Remediation Plan

- Implement storage diagnostic logging during the monitoring phase.
- Review private endpoints and network-integrated deployment agents before production.
- Review customer-managed encryption keys and disaster recovery requirements.
- Reassess all exceptions before production deployment.
- Do not introduce blanket security scan suppressions.

## Status

Open — Development environment only.

Production deployment is blocked until critical security risks are remediated.
