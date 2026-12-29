# Docker & Containerization — Lead DevOps Interview Revision Guide

> **Cornell quick-revision format:** The **Cue** column is the interview question. **Notes** contain only two short bullets: the answer and one supporting fact or command. Review the cues without looking at the notes, then summarize each group aloud.
> **Experience boundary:** ReleaseGuard currently uses GitHub, Azure DevOps WIF, Terraform, ACR and Dev AKS for FastAPI, Vite/Nginx and PostgreSQL. Production and advanced enterprise controls are proposed unless verified. **Do not claim unimplemented work.**
> **Scope:** Interview prep only; no Monitoring / Observability / SRE. Existing mock grades are retained when recorded in question headings; unattempted mocks are not graded.

**Original guide context:** ReleaseGuard project: enterprise-devsecops-azure-aks · Priority 3 after Azure DevOps YAML, CI/CD strategies, and GitHub Enterprise & Actions. Scope: 40 preparation questions across eight batches, 15 scenario-based mock questions, natural first-person answers, why/how notes, and minimal commands/YAML. Truthfulness boundary: The working ReleaseGuard application is Python FastAPI backend, Node.js/Vite frontend compiled to assets served by Nginx, and PostgreSQL in Kubernetes.

## Cornell cue-and-notes pages

### Cornell page 1 — Batch 1 — Fundamentals, Dockerfiles and ACR (Q1–Q5)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q1.** What is Docker, and how is it different from a VM? | • **Answer:** I use Docker to package an application and its runtime dependencies into portable images.<br>• **Fact:** ```text docker version; docker info; docker ps -a |
| **Q2.** How would you write a secure Dockerfile for FastAPI? | • **Answer:** I would use an approved slim Python base, copy requirements before source code and install locked dependencies to reuse cache.<br>• **Fact:** ```text FROM python:3.12-slim |
| **Q3.** What is a multi-stage Docker build, and how does Vite use it? | • **Answer:** I would build the frontend using Node.js and npm in a builder stage, then copy only the generated Vite dist directory into an approved Nginx runtime image.<br>• **Fact:** ```text FROM node:22-alpine AS build |
| **Q4.** Why are Docker builds slow after minor source changes? | • **Answer:** I would inspect Dockerfile order and the build context. A COPY . . before dependency installation invalidates later cache layers whenever source files change, forcing pip or npm installation again.<br>• **Fact:** ```text docker build --progress=plain -t releaseguard-backend:dev ./app/backend |
| **Q5.** How do you build, tag, push and verify an image in ACR? | • **Answer:** I would build the exact tested image, scan it and authenticate to ACR with the approved Azure DevOps WIF identity.<br>• **Fact:** ```text az acr login --name acrdevsecopsdevci |

**Cornell summary:** I use Docker to package an application and its runtime dependencies into portable images.

### Cornell page 2 — Batch 2 — Dockerfile syntax, process model, networks and storage (Q6–Q10)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q6.** What are main Dockerfile instructions, and COPY versus ADD? | • **Answer:** I use FROM to pick a base, WORKDIR to set the directory, RUN for build steps, USER for runtime identity, and CMD or ENTRYPOINT for process execution.<br>• **Fact:** ```text COPY requirements.txt /app/ |
| **Q7.** ENTRYPOINT versus CMD and exec versus shell form? | • **Answer:** ENTRYPOINT defines the main executable, while CMD supplies defaults or default arguments.<br>• **Fact:** ```text ENTRYPOINT ["uvicorn","app.main:app"] |
| **Q8.** How do bridge, host and none Docker networks differ? | • **Answer:** I would use a user-defined bridge for local FastAPI-to-PostgreSQL communication because container names resolve via Docker DNS.<br>• **Fact:** ```text docker network create releaseguard-net |
| **Q9.** How do volumes differ from bind mounts and writable layers? | • **Answer:** I would store transient container changes in its writable layer, source-code development files in an appropriate bind mount and persistent PostgreSQL data in a named volume.<br>• **Fact:** ```text docker volume create releaseguard-pgdata |
| **Q10.** How do Docker CPU and memory limits compare with Kubernetes requests and limits? | • **Answer:** I would constrain local containers using --cpus and --memory and set AKS resource requests and limits in Helm.<br>• **Fact:** ```text docker run --cpus 1 --memory 512m releaseguard-backend:dev |

**Cornell summary:** I use FROM to pick a base, WORKDIR to set the directory, RUN for build steps, USER for runtime identity, and CMD or ENTRYPOINT for process execution.

### Cornell page 3 — Batch 3 — Image scanning, digests, diagnosis and health probes (Q11–Q15)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q11.** What Docker image security controls would you apply? | • **Answer:** I would use approved minimal base images, lock dependencies, exclude sensitive build files and configure non-root runtime execution.<br>• **Fact:** ```text docker image inspect releaseguard-backend:dev --format '{{.Config.User}} |
| **Q12.** How does Trivy block container publishing? | • **Answer:** I would run Trivy against the exact built image before ACR push and use a nonzero exit code on blocking vulnerability findings.<br>• **Fact:** ```text trivy image --scanners vuln --severity HIGH,CRITICAL --exit-code 1 releaseguard-backend:v200 |
| **Q13.** What is the difference between tag, Git SHA and image digest? | • **Answer:** A Git SHA identifies a source revision, and a Docker tag is a mutable label. The ACR SHA256 manifest digest identifies the exact artifact reference.<br>• **Fact:** ```text acrdevsecopsdevci.azurecr.io/releaseguard-backend@sha256:&lt;approved-digest&gt; |
| **Q14.** How would you troubleshoot a container exiting immediately? | • **Answer:** I would start with docker ps -a, logs and inspect to determine its actual exit code and error.<br>• **Fact:** ```text docker ps -a |
| **Q15.** Docker HEALTHCHECK versus Kubernetes startup/readiness/liveness? | • **Answer:** Docker HEALTHCHECK marks a container healthy or unhealthy for Docker consumers; Kubernetes does not automatically adopt it as a probe.<br>• **Fact:** ```text startupProbe: {httpGet: {path: /health/live, port: 8000}, failureThreshold: 12, periodSeconds: 5} |

**Cornell summary:** I would use approved minimal base images, lock dependencies, exclude sensitive build files and configure non-root runtime execution.

### Cornell page 4 — Batch 4 — Compose, overlay2, secrets, platforms and caching (Q16–Q20)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q16.** What is Docker Compose, and how would ReleaseGuard use it? | • **Answer:** I would define FastAPI, Vite/Nginx and PostgreSQL services in compose.yaml for repeatable local integration tests.<br>• **Fact:** ```text docker compose config --quiet |
| **Q17.** How do image layers and overlay2 work? | • **Answer:** Docker images contain reusable read-only layers, with a per-container writable layer on top.<br>• **Fact:** ```text docker image history releaseguard-backend:dev |
| **Q18.** How do you handle build-time versus runtime secrets? | • **Answer:** I would supply private package credentials through BuildKit secret mounts, not Dockerfile ARG or ENV, because those can leak through metadata or layers.<br>• **Fact:** ```text RUN --mount=type=secret,id=pipconf,target=/etc/pip.conf pip install -r requirements.txt |
| **Q19.** How do you build AMD64 and ARM64 images? | • **Answer:** I would inspect the architecture of AKS nodes and the image index before publishing.<br>• **Fact:** ```text docker buildx build --platform linux/amd64,linux/arm64 -t acrdevsecopsdevci.azurecr.io/releaseguard-backend:v200 --push… |
| **Q20.** How do you optimize image size and hosted-agent build performance? | • **Answer:** I would remove build dependencies from the runtime via multi-stage Dockerfiles, prefer approved slim images and exclude nodemodules and virtual environments from the build context.<br>• **Fact:** ```text docker image ls |

**Cornell summary:** I would define FastAPI, Vite/Nginx and PostgreSQL services in compose.yaml for repeatable local integration tests.

### Cornell page 5 — Batch 5 — Runtime permissions, read-only filesystems and shutdown (Q21–Q25)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q21.** Which container runtime controls protect ReleaseGuard? | • **Answer:** I would require non-root execution, disallow privilege escalation, drop unnecessary capabilities and use RuntimeDefault seccomp.<br>• **Fact:** ```text docker run --user 10001:10001 --cap-drop ALL --security-opt no-new-privileges:true --read-only --tmpfs… |
| **Q22.** Non-root Docker USER versus Rootless Docker? | • **Answer:** USER 10001 controls the application process UID inside its container, while Docker Rootless mode runs the Docker daemon and containers without host-root privileges.<br>• **Fact:** ```text USER 10001 |
| **Q23.** What are capabilities, and why avoid privileged mode? | • **Answer:** Linux capabilities split traditional root permissions into individual privileges. I would drop all capabilities for FastAPI and add back only an explicitly justified one.<br>• **Fact:** ```text securityContext: |
| **Q24.** How do you implement read-only root filesystems? | • **Answer:** I would set readOnlyRootFilesystem on the backend container and create an emptyDir for transient paths such as /tmp.<br>• **Fact:** ```text securityContext: |
| **Q25.** How do PID 1, SIGTERM and graceful shutdown work? | • **Answer:** I would run Uvicorn in exec-form CMD so the application receives SIGTERM and can finish active requests.<br>• **Fact:** ```text CMD ["uvicorn","app.main:app","--host","0.0.0.0","--port","8000"] |

**Cornell summary:** I would require non-root execution, disallow privilege escalation, drop unnecessary capabilities and use RuntimeDefault seccomp.

### Cornell page 6 — Batch 6 — Image pulls, connectivity, disk and AKS troubleshooting (Q26–Q30)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q26.** How do you troubleshoot AKS ImagePullBackOff from ACR? | • **Answer:** I would inspect the Pod events and verify whether the error is authorization, image-not-found, DNS or timeout.<br>• **Fact:** ```text kubectl describe pod &lt;pod&gt; -n &lt;namespace&gt; |
| **Q27.** Why does an image fail on AKS with exec format error? | • **Answer:** I would compare the image platform with the node CPU architecture. An ARM64 image built on a Mac can fail on AMD64 AKS nodes.<br>• **Fact:** ```text kubectl get nodes -o custom-columns=NAME:.metadata.name,ARCH:.status.nodeInfo.architecture |
| **Q28.** How do you debug FastAPI-to-PostgreSQL networking? | • **Answer:** I would verify service names and DNS first because localhost inside a container refers to itself, not PostgreSQL.<br>• **Fact:** ```text docker network inspect releaseguard-net |
| **Q29.** How do you handle Docker disk and build-cache exhaustion? | • **Answer:** I would inspect disk usage to identify unused images, stopped containers, build cache or volumes.<br>• **Fact:** ```text docker system df -v |
| **Q30.** How do you troubleshoot and recover a crashing AKS container? | • **Answer:** I would check Pod events, prior logs, termination reason and image configuration, then narrow the issue to dependencies, UID permissions, network settings, probes or memory limits.<br>• **Fact:** ```text kubectl describe pod &lt;pod&gt; -n &lt;namespace&gt; |

**Cornell summary:** I would inspect the Pod events and verify whether the error is authorization, image-not-found, DNS or timeout.

### Cornell page 7 — Batch 7 — Security incidents and supply-chain controls (Q31–Q35)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q31.** How do you respond to a compromised base image across teams? | • **Answer:** I would inventory affected deployed digests and the upstream package or base-image lineage. I would assess impact, approve a patched base, rebuild and scan each dependent image and test the new digests.<br>• **Fact:** ```text trivy image --scanners vuln --severity HIGH,CRITICAL --exit-code 1 &lt;affected-image&gt; |
| **Q32.** What if a secret was embedded in an image layer? | • **Answer:** I would assume compromise, revoke the exposed credential and restrict access to affected images and build artifacts.<br>• **Fact:** ```text docker history --no-trunc &lt;image&gt; |
| **Q33.** Why is docker.sock or privileged mode unsafe in a CI container? | • **Answer:** Docker socket access can let code control the host daemon, start privileged containers and mount host paths.<br>• **Fact:** ```text |
| **Q34.** How do you protect against malicious Dockerfile modifications in PRs? | • **Answer:** A Dockerfile is executable build logic, so a malicious RUN command can execute during PR validation.<br>• **Fact:** ```text docker buildx build --check ./app/backend |
| **Q35.** How do you verify image signatures and build provenance? | • **Answer:** I would link every approved image digest to its source commit, CI run and security findings, then sign the digest with a trusted key or workload identity.<br>• **Fact:** ```text cosign sign --key /secure/signing/cosign.key &lt;image&gt;@sha256:&lt;digest&gt; |

**Cornell summary:** I would inventory affected deployed digests and the upstream package or base-image lineage.

### Cornell page 8 — Batch 8 — Enterprise standardization, governance and architecture (Q36–Q40)

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **Q36.** How do you enforce image governance across 50 application teams? | • **Answer:** I would provide approved base images, Dockerfile examples and centralized Azure DevOps templates for tests, Sonatype, Trivy and publishing.<br>• **Fact:** ```text extends: |
| **Q37.** How would you secure ACR publishing, pulling and retention? | • **Answer:** I would give publishing access only to approved CI identities and pulling access only to the AKS kubelet identity, using least-privilege RBAC or repository-scoped ABAC.<br>• **Fact:** ```text az acr show -n acrdevsecopsdevci --query '{admin:adminUserEnabled,mode:roleAssignmentMode}' -o json |
| **Q38.** How would you build centrally governed container CI in Azure DevOps? | • **Answer:** I would use shared templates requiring FastAPI/Vite tests, SonarQube, Sonatype policy checks and a Trivy scan of the built image.<br>• **Fact:** ```text - task: AzureCLI@2 |
| **Q39.** How do you promote Docker images from Dev to Production AKS? | • **Answer:** I would build and scan once in CI, publish the image to ACR and capture its approved SHA256 digest.<br>• **Fact:** ```text helm upgrade --install releaseguard-backend ./helm/backend -n &lt;namespace&gt; --set image.repository=&lt;registry/repo&gt; --set… |
| **Q40.** Design an enterprise Docker/ACR/AKS delivery platform for ReleaseGuard. | • **Answer:** I would protect GitHub source and use standardized Azure DevOps CI to validate FastAPI, Vite and dependency security, then build and Trivy-scan both runtime images.<br>• **Fact:** ```text GitHub PR → ADO tests/SonarQube/Sonatype → Docker/Trivy → ACR digest → Dev Helm → approved Production Helm |

**Cornell summary:** I would provide approved base images, Dockerfile examples and centralized Azure DevOps templates for tests, Sonatype, Trivy and publishing.

### Cornell page 9 — Part B — 15 scenario mock questions and model answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M1.** Docker caching and .dockerignore compromise | • **Answer:** I would copy the dependency manifest first, install dependencies, then copy only necessary source.<br>• **Fact:** State the enforcing control and verify the result. |
| **M2.** Vite/Nginx image is 1.2 GB | • **Answer:** I would use a Node.js build stage with npm ci and npm run build, then copy dist only into approved Nginx runtime.<br>• **Fact:** State the enforcing control and verify the result. |
| **M3.** FastAPI exits immediately | • **Answer:** I would inspect docker ps -a, logs and exit code, check the declared ENTRYPOINT and CMD and verify module paths, installed packages and environment.<br>• **Fact:** `docker logs --tail 100 releaseguard-backend` |
| **M4.** Backend OOMKilled exit 137 | • **Answer:** I would confirm termination reason OOMKilled rather than infer it from 137 alone, inspect actual memory requirements and application behavior, and determine whether memory usage must be corrected or…<br>• **Fact:** `kubectl describe pod &lt;pod&gt; -n &lt;namespace&gt;` |
| **M5.** FastAPI cannot connect to PostgreSQL | • **Answer:** I would check Docker network/Compose service DNS or, in AKS, Service DNS and EndpointSlices. I would test port 5432 and only then authentication and database startup/readiness.<br>• **Fact:** `kubectl get svc,endpointslices -n &lt;namespace&gt;` |

**Cornell summary:** I would copy the dependency manifest first, install dependencies, then copy only necessary source.

### Cornell page 10 — Part B — 15 scenario mock questions and model answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M6.** ImagePullBackOff from ACR | • **Answer:** I would read Pod events for exact status, verify image existence, then check kubelet managed identity RBAC or ABAC repository reader authorization and registry connectivity.<br>• **Fact:** `kubectl describe pod &lt;pod&gt; -n &lt;namespace&gt;` |
| **M7.** ARM64 image deployed to AMD64 AKS | • **Answer:** I would check the index and AKS node architecture, rebuild for linux/amd64 or multi-platform and validate it in Dev.<br>• **Fact:** `docker buildx imagetools inspect &lt;image&gt;` |
| **M8.** Azure secret copied into Docker layer | • **Answer:** I would treat the secret as exposed, revoke it, restrict affected images and investigate access.<br>• **Fact:** State the enforcing control and verify the result. |
| **M9.** Privileged Docker socket container | • **Answer:** I would explain that socket access can control the host Docker daemon and privileged mode undermines isolation.<br>• **Fact:** `docker run --user 10001 --cap-drop ALL --security-opt no-new-privileges:true &lt;image&gt;` |
| **M10.** PostgreSQL data disappears on recreate | • **Answer:** I would move PostgreSQL data to a named Docker volume locally, and on AKS to a PVC mounted by the PostgreSQL Helm StatefulSet.<br>• **Fact:** `docker volume create releaseguard-pgdata` |

**Cornell summary:** I would read Pod events for exact status, verify image existence, then check kubelet managed identity RBAC or ABAC repository reader authorization and registry connectivity.

### Cornell page 11 — Part B — 15 scenario mock questions and model answers

| Cue / Interview question | Notes (two short bullets) |
|---|---|
| **M11.** FastAPI receives traffic before ready | • **Answer:** I would add startup for initialization, readiness for traffic eligibility and liveness for unrecoverable process failures.<br>• **Fact:** `readinessProbe:` |
| **M12.** Developer removes Trivy from publishing pipeline | • **Answer:** I would require centralized approved templates and Required template checks on the Azure publishing resource, backed by restricted WIF identity access.<br>• **Fact:** `extends:` |
| **M13.** Same source rebuilt into different Dev and Prod images | • **Answer:** I would avoid rebuilding on promotion. CI would capture the approved ACR image digest, Dev would deploy it, and Production would retrieve the same immutable digest from the authorized release metadata.<br>• **Fact:** `kubectl get deployment releaseguard-backend -n &lt;namespace&gt; -o jsonpath='{.spec.template.spec.containers[].image}'` |
| **M14.** Compromised base image affects 20 teams | • **Answer:** I would inventory affected image digests with provenance/SBOM, assess exploitation risk, approve patched base images and rebuild dependent applications.<br>• **Fact:** `trivy image --severity HIGH,CRITICAL --exit-code 1 &lt;image&gt;` |
| **M15.** Design enterprise container platform for 50 teams | • **Answer:** I would enforce protected GitHub PRs and centrally governed Azure DevOps CI, using Sonatype and Trivy blocking policies and least-privilege Azure identity.<br>• **Fact:** `GitHub PR → ADO tests/security → ACR digest → Dev Helm → approved Production Helm` |

**Cornell summary:** I would add startup for initialization, readiness for traffic eligibility and liveness for unrecoverable process failures.

## Last-minute Cornell recall

- **Cause:** Name the failing layer, not only the symptom.
- **Control:** State the precise YAML, IAM, Terraform, Docker, Helm or Kubernetes mechanism that enforces the fix.
- **Proof:** Give one command or observable result that confirms success.
- **ReleaseGuard:** Distinguish current Dev implementation from proposed Production and platform governance.

**Coverage:** 55 original question/scenario cues retained (Q: 40, M: 15). The former long prose and large example blocks were deliberately replaced with concise Cornell notes. GitHub PR diff preserves the original for reference.
