# Docker & Containerization — Lead DevOps Interview Revision Guide

> **ReleaseGuard project:** [enterprise-devsecops-azure-aks](https://github.com/ambhoj10/enterprise-devsecops-azure-aks) · **Priority 3** after Azure DevOps YAML, CI/CD strategies, and GitHub Enterprise & Actions.
>
> **Scope:** 40 preparation questions across eight batches, 15 scenario-based mock questions, natural first-person answers, why/how notes, and minimal commands/YAML.
>
> **Truthfulness boundary:** The working ReleaseGuard application is **Python FastAPI backend, Node.js/Vite frontend compiled to assets served by Nginx, and PostgreSQL in Kubernetes**. GitHub hosts the repository; Azure DevOps CI/CD and WIF `sc-azure-dev-wif` connect to Azure; images live in ACR `acrdevsecopsdevci.azurecr.io`, deployed to Dev AKS `aks-devsecops-dev-ci` via Helm. Some enterprise controls (advanced provenance signing, Production approvals, centralized mandated templates, ACR ABAC, automated Prod promotion) are **recommended interview target patterns**, not claims of implementation. Confirm actual chart values, namespace, backend entry point, registry authorization mode and service accounts before executing examples.
>
> **No Monitoring, Observability or SRE content.**
>
> **Important:** The Docker mock interview was presented as 15 questions at once but has **not been answered or scored**. The sample answers here are study answers—not evaluations or invented grades.

## Contents
- [Part A — 40 questions, eight batches](#part-a--40-questions-eight-batches)
- [Part B — 15 scenario mock questions and model answers](#part-b--15-scenario-mock-questions-and-model-answers)
- [Part C — Interview quick-reference configurations](#part-c--interview-quick-reference-configurations)
- [Part D — Enterprise failure patterns and tradeoffs](#part-d--enterprise-failure-patterns-and-tradeoffs)
- [Part E — Official documentation and scope](#part-e--official-documentation-and-scope)

## Part A — 40 questions, eight batches

## Batch 1 — Fundamentals, Dockerfiles and ACR (Q1–Q5)

### Q1. What is Docker, and how is it different from a VM?

**Spoken answer:** “I use Docker to package an application and its runtime dependencies into portable images. Linux containers share the host kernel and isolate processes using namespaces and cgroups, unlike VMs that include separate guest operating systems. ReleaseGuard packages the FastAPI backend and Vite/Nginx frontend separately, and AKS runs the resulting images.”

**Why / how:** Docker Desktop on an ARM Mac runs Linux containers through a Linux VM; containers still need runtime hardening.

**Minimal command / configuration:**

```text
docker version; docker info; docker ps -a
```

### Q2. How would you write a secure Dockerfile for FastAPI?

**Spoken answer:** “I would use an approved slim Python base, copy requirements before source code and install locked dependencies to reuse cache. I would avoid embedding credentials, run Uvicorn as a non-root UID and publish only the required port. CI would validate the image and scan it before ACR publishing.”

**Why / how:** Assume app/main.py exposes app and requirements.txt includes uvicorn; base digest and dependency locks need approved values.

**Minimal command / configuration:**

```text
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt && useradd -u 10001 -m appuser
COPY --chown=10001:10001 . .
USER 10001
EXPOSE 8000
CMD ["uvicorn","app.main:app","--host","0.0.0.0","--port","8000"]
```

### Q3. What is a multi-stage Docker build, and how does Vite use it?

**Spoken answer:** “I would build the frontend using Node.js and npm in a builder stage, then copy only the generated Vite dist directory into an approved Nginx runtime image. This removes compilers and development packages from the serving image and reduces its attack surface. I would also verify the API route and SPA fallback configuration rather than assume stock Nginx fits ReleaseGuard.”

**Why / how:** Assumes npm run build writes dist/ and the Vite build uses a lockfile.

**Minimal command / configuration:**

```text
FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build
FROM nginx:stable-alpine
COPY --from=build /app/dist/ /usr/share/nginx/html/
EXPOSE 80
```

### Q4. Why are Docker builds slow after minor source changes?

**Spoken answer:** “I would inspect Dockerfile order and the build context. A COPY . . before dependency installation invalidates later cache layers whenever source files change, forcing pip or npm installation again. I would copy dependency manifests first, install dependencies, and only then copy application code, while excluding unnecessary files via .dockerignore.”

**Why / how:** On Microsoft-hosted agents local cache is often lost between runs; consider approved BuildKit registry cache.

**Minimal command / configuration:**

```text
docker build --progress=plain -t releaseguard-backend:dev ./app/backend
```

### Q5. How do you build, tag, push and verify an image in ACR?

**Spoken answer:** “I would build the exact tested image, scan it and authenticate to ACR with the approved Azure DevOps WIF identity. I would push a traceable tag and capture the registry manifest digest, which is the artifact reference passed to CD. I would never rebuild it separately for Production.”

**Why / how:** Azure DevOps sc-azure-dev-wif identifies cloud access; ACR RBAC determines push rights.

**Minimal command / configuration:**

```text
az acr login --name acrdevsecopsdevci
docker build -t acrdevsecopsdevci.azurecr.io/releaseguard-backend:v200 ./app/backend
docker push acrdevsecopsdevci.azurecr.io/releaseguard-backend:v200
az acr manifest show-metadata --registry acrdevsecopsdevci --name releaseguard-backend:v200 --query digest -o tsv
```

## Batch 2 — Dockerfile syntax, process model, networks and storage (Q6–Q10)

### Q6. What are main Dockerfile instructions, and COPY versus ADD?

**Spoken answer:** “I use FROM to pick a base, WORKDIR to set the directory, RUN for build steps, USER for runtime identity, and CMD or ENTRYPOINT for process execution. I prefer COPY for normal application files because its behavior is explicit. ADD is useful only when I intentionally need features such as local tar extraction or remote resources.”

**Why / how:** EXPOSE is documentation of a port, not a publish directive.

**Minimal command / configuration:**

```text
COPY requirements.txt /app/
ADD application.tar.gz /app/ # expands a local tar
```

### Q7. ENTRYPOINT versus CMD and exec versus shell form?

**Spoken answer:** “ENTRYPOINT defines the main executable, while CMD supplies defaults or default arguments. In exec form, the executable receives signals directly, which matters for Uvicorn shutdown; shell form may introduce /bin/sh as PID 1. I would use exec-form CMD or ENTRYPOINT and explicitly test overrides.”

**Why / how:** With ENTRYPOINT+CMD in exec form, docker run arguments replace CMD and append to ENTRYPOINT.

**Minimal command / configuration:**

```text
ENTRYPOINT ["uvicorn","app.main:app"]
CMD ["--host","0.0.0.0","--port","8000"]
```

### Q8. How do bridge, host and none Docker networks differ?

**Spoken answer:** “I would use a user-defined bridge for local FastAPI-to-PostgreSQL communication because container names resolve via Docker DNS. Host networking shares the host network namespace and none disables normal external networking. For AKS, I would use Pod networking and Services instead of manually creating Docker bridge networks.”

**Why / how:** localhost inside backend points to backend, not db; -p publishes ports; EXPOSE alone does not.

**Minimal command / configuration:**

```text
docker network create releaseguard-net
docker network inspect releaseguard-net
```

### Q9. How do volumes differ from bind mounts and writable layers?

**Spoken answer:** “I would store transient container changes in its writable layer, source-code development files in an appropriate bind mount and persistent PostgreSQL data in a named volume. Volumes survive removal of an individual container. In ReleaseGuard AKS, PostgreSQL persistence is provided by a managed-csi Kubernetes PVC rather than Docker volumes.”

**Why / how:** A persistent volume does not replace a backup.

**Minimal command / configuration:**

```text
docker volume create releaseguard-pgdata
docker run --name db -e POSTGRES_PASSWORD='<local-password>' --mount source=releaseguard-pgdata,target=/var/lib/postgresql/data postgres:16
```

### Q10. How do Docker CPU and memory limits compare with Kubernetes requests and limits?

**Spoken answer:** “I would constrain local containers using --cpus and --memory and set AKS resource requests and limits in Helm. Requests influence scheduling, while limits constrain consumption. CPU overuse normally causes throttling, whereas memory exhaustion can lead to an OOM kill.”

**Why / how:** Exit 137 means SIGKILL; confirm OOMKilled before asserting its cause.

**Minimal command / configuration:**

```text
docker run --cpus 1 --memory 512m releaseguard-backend:dev
# AKS resources: requests cpu:250m memory:256Mi; limits cpu:1 memory:512Mi
```

## Batch 3 — Image scanning, digests, diagnosis and health probes (Q11–Q15)

### Q11. What Docker image security controls would you apply?

**Spoken answer:** “I would use approved minimal base images, lock dependencies, exclude sensitive build files and configure non-root runtime execution. I would run Sonatype policy checks for dependencies and Trivy vulnerability checks on the built image with a blocking policy. Only approved artifacts would be pushed to ACR and referenced by digest in AKS.”

**Why / how:** Image scan is not the complete security boundary; enforce access to publish and deploy.

**Minimal command / configuration:**

```text
docker image inspect releaseguard-backend:dev --format '{{.Config.User}}'
```

### Q12. How does Trivy block container publishing?

**Spoken answer:** “I would run Trivy against the exact built image before ACR push and use a nonzero exit code on blocking vulnerability findings. I would separate Sonatype dependency-policy evaluation from image scanning and preserve the evidence with the CI run. A failing scan must stop the publish step instead of being marked continueOnError.”

**Why / how:** Scanning a different tag or agent-local image invalidates the security gate.

**Minimal command / configuration:**

```text
trivy image --scanners vuln --severity HIGH,CRITICAL --exit-code 1 releaseguard-backend:v200
```

### Q13. What is the difference between tag, Git SHA and image digest?

**Spoken answer:** “A Git SHA identifies a source revision, and a Docker tag is a mutable label. The ACR SHA256 manifest digest identifies the exact artifact reference. I would capture the approved digest during CI and use it in both Dev and Production deployments to implement build once, deploy many.”

**Why / how:** Multi-arch index digest and platform manifest digest can differ.

**Minimal command / configuration:**

```text
acrdevsecopsdevci.azurecr.io/releaseguard-backend@sha256:<approved-digest>
```

### Q14. How would you troubleshoot a container exiting immediately?

**Spoken answer:** “I would start with docker ps -a, logs and inspect to determine its actual exit code and error. I would then validate CMD/ENTRYPOINT, imported Python packages, mounted files, configuration and database reachability. On AKS I would inspect previous logs and Pod events, and reproduce with the exact image locally if possible.”

**Why / how:** SIGKILL exit 137 is not inherently proof of OOM.

**Minimal command / configuration:**

```text
docker ps -a
docker logs --tail 100 releaseguard-backend
docker inspect releaseguard-backend --format '{{.State.ExitCode}} {{.State.OOMKilled}}'
```

### Q15. Docker HEALTHCHECK versus Kubernetes startup/readiness/liveness?

**Spoken answer:** “Docker HEALTHCHECK marks a container healthy or unhealthy for Docker consumers; Kubernetes does not automatically adopt it as a probe. Startup probes allow initialization, readiness determines when traffic is routed, and liveness triggers container restart when the configured health check repeatedly fails. I would choose FastAPI endpoints that separate process liveness from database-dependent readiness.”

**Why / how:** Avoid a liveness probe that restarts every replica when PostgreSQL is temporarily unavailable.

**Minimal command / configuration:**

```text
startupProbe: {httpGet: {path: /health/live, port: 8000}, failureThreshold: 12, periodSeconds: 5}
readinessProbe: {httpGet: {path: /health/ready, port: 8000}, periodSeconds: 5}
livenessProbe: {httpGet: {path: /health/live, port: 8000}, periodSeconds: 10}
```

## Batch 4 — Compose, overlay2, secrets, platforms and caching (Q16–Q20)

### Q16. What is Docker Compose, and how would ReleaseGuard use it?

**Spoken answer:** “I would define FastAPI, Vite/Nginx and PostgreSQL services in compose.yaml for repeatable local integration tests. The backend would reach PostgreSQL by its Compose service DNS name, and the database would use a named volume. I would wait for a real PostgreSQL health check rather than relying on container start order. AKS uses Helm-managed Kubernetes resources, not Compose.”

**Why / how:** The frontend must be configured to reach the appropriate browser-accessible /api route.

**Minimal command / configuration:**

```text
docker compose config --quiet
docker compose up -d --build
docker compose down # retains named volumes
```

### Q17. How do image layers and overlay2 work?

**Spoken answer:** “Docker images contain reusable read-only layers, with a per-container writable layer on top. Classic overlay2 uses Linux OverlayFS and copy-on-write to represent modifications without rewriting lower image layers. I would not store PostgreSQL state in this disposable container layer. Modern Docker configurations may use a containerd snapshotter instead.”

**Why / how:** An image's deleted secret can remain recoverable in an earlier layer.

**Minimal command / configuration:**

```text
docker image history releaseguard-backend:dev
docker info --format '{{.Driver}}'
docker system df
```

### Q18. How do you handle build-time versus runtime secrets?

**Spoken answer:** “I would supply private package credentials through BuildKit secret mounts, not Dockerfile ARG or ENV, because those can leak through metadata or layers. At runtime, I would inject files or centrally controlled secrets with minimum exposure. In ReleaseGuard, Kubernetes Secrets and Sealed Secrets are used for PostgreSQL authentication.”

**Why / how:** Temporary secret mounts do not prevent disclosure if a build step itself prints or copies the secret.

**Minimal command / configuration:**

```text
RUN --mount=type=secret,id=pip_conf,target=/etc/pip.conf pip install -r requirements.txt
# docker buildx build --secret id=pip_conf,src=./private/pip.conf ...
```

### Q19. How do you build AMD64 and ARM64 images?

**Spoken answer:** “I would inspect the architecture of AKS nodes and the image index before publishing. Using Buildx I can build linux/amd64 and linux/arm64 variants and push one registry reference holding a multi-platform index. I would test both architectures and capture the approved index digest for deployment.”

**Why / how:** An ARM-based Mac can produce ARM64 images that fail on an AMD64-only node.

**Minimal command / configuration:**

```text
docker buildx build --platform linux/amd64,linux/arm64 -t acrdevsecopsdevci.azurecr.io/releaseguard-backend:v200 --push ./app/backend
docker buildx imagetools inspect acrdevsecopsdevci.azurecr.io/releaseguard-backend:v200
```

### Q20. How do you optimize image size and hosted-agent build performance?

**Spoken answer:** “I would remove build dependencies from the runtime via multi-stage Dockerfiles, prefer approved slim images and exclude node_modules and virtual environments from the build context. I would order layers to maximize cache hits and measure image sizes. On disposable Azure Pipelines agents, I would consider trusted registry-backed BuildKit caching instead of assuming local cache persistence.”

**Why / how:** Never trade off security scans or necessary runtime dependencies for a smaller image.

**Minimal command / configuration:**

```text
docker image ls
docker image history releaseguard-frontend:dev
# buildx --cache-from type=registry,ref=<cache> --cache-to type=registry,ref=<cache>,mode=max
```

## Batch 5 — Runtime permissions, read-only filesystems and shutdown (Q21–Q25)

### Q21. Which container runtime controls protect ReleaseGuard?

**Spoken answer:** “I would require non-root execution, disallow privilege escalation, drop unnecessary capabilities and use RuntimeDefault seccomp. I would enable a read-only root filesystem when the application supports it and provision only explicit writable paths. I would back these controls with AKS security policy and least-privilege identities.”

**Why / how:** Avoid mounting Docker sockets or using privileged containers.

**Minimal command / configuration:**

```text
docker run --user 10001:10001 --cap-drop ALL --security-opt no-new-privileges:true --read-only --tmpfs /tmp:rw,nosuid,size=64m releaseguard-backend:dev
```

### Q22. Non-root Docker USER versus Rootless Docker?

**Spoken answer:** “USER 10001 controls the application process UID inside its container, while Docker Rootless mode runs the Docker daemon and containers without host-root privileges. These address different boundaries. I would use non-root runtime configuration in ReleaseGuard's Dockerfile and AKS security context, without falsely claiming the underlying AKS runtime is Rootless Docker.”

**Why / how:** AKS uses containerd as its runtime; inspect the environment rather than extrapolate from macOS.

**Minimal command / configuration:**

```text
USER 10001
# Docker Engine inspection: docker info --format '{{json .SecurityOptions}}'
```

### Q23. What are capabilities, and why avoid privileged mode?

**Spoken answer:** “Linux capabilities split traditional root permissions into individual privileges. I would drop all capabilities for FastAPI and add back only an explicitly justified one. Privileged mode grants extremely broad host access and should not be used to fix ordinary file permissions.”

**Why / how:** FastAPI listening on port 8000 does not normally require privileged-port binding capability.

**Minimal command / configuration:**

```text
securityContext:
  allowPrivilegeEscalation: false
  privileged: false
  capabilities:
    drop: [ALL]
  seccompProfile:
    type: RuntimeDefault
```

### Q24. How do you implement read-only root filesystems?

**Spoken answer:** “I would set readOnlyRootFilesystem on the backend container and create an emptyDir for transient paths such as /tmp. I would test that logs go to stdout/stderr and ensure the chosen Nginx image has writable cache and PID paths where required. PostgreSQL must use a persistent PVC for database files.”

**Why / how:** emptyDir is ephemeral and the volume size should be controlled.

**Minimal command / configuration:**

```text
securityContext:
  readOnlyRootFilesystem: true
volumeMounts:
  - {name: tmp, mountPath: /tmp}
# pod volumes: - {name: tmp, emptyDir: {sizeLimit: 64Mi}}
```

### Q25. How do PID 1, SIGTERM and graceful shutdown work?

**Spoken answer:** “I would run Uvicorn in exec-form CMD so the application receives SIGTERM and can finish active requests. Docker stop gives a grace period before SIGKILL, while Kubernetes controls Pod termination timing independently. In a rollout I would pair proper shutdown with readiness and adequate healthy replicas.”

**Why / how:** Default stop timeout on Linux Docker Engine is commonly 10s; Kubernetes has its own terminationGracePeriodSeconds.

**Minimal command / configuration:**

```text
CMD ["uvicorn","app.main:app","--host","0.0.0.0","--port","8000"]
docker stop --timeout 30 releaseguard-backend
```

## Batch 6 — Image pulls, connectivity, disk and AKS troubleshooting (Q26–Q30)

### Q26. How do you troubleshoot AKS ImagePullBackOff from ACR?

**Spoken answer:** “I would inspect the Pod events and verify whether the error is authorization, image-not-found, DNS or timeout. I would confirm that the exact tag or digest exists in ACR and that the AKS kubelet identity has suitable pull rights. I would verify registry network restrictions before making a controlled Terraform change.”

**Why / how:** AcrPull is typical for legacy RBAC; ABAC repositories use Container Registry Repository Reader. CI push identity is separate from kubelet pull identity.

**Minimal command / configuration:**

```text
kubectl describe pod <pod> -n <namespace>
az acr repository show-tags -n acrdevsecopsdevci --repository releaseguard-backend -o table
az aks show -g rg-devsecops-dev-ci -n aks-devsecops-dev-ci --query identityProfile.kubeletidentity.objectId -o tsv
```

### Q27. Why does an image fail on AKS with exec format error?

**Spoken answer:** “I would compare the image platform with the node CPU architecture. An ARM64 image built on a Mac can fail on AMD64 AKS nodes. I would rebuild using Buildx for linux/amd64 or a tested multi-platform index, and also check invalid entrypoint scripts if platforms match.”

**Why / how:** A script missing a valid shebang can also cause exec format error.

**Minimal command / configuration:**

```text
kubectl get nodes -o custom-columns=NAME:.metadata.name,ARCH:.status.nodeInfo.architecture
docker buildx imagetools inspect <image>
```

### Q28. How do you debug FastAPI-to-PostgreSQL networking?

**Spoken answer:** “I would verify service names and DNS first because localhost inside a container refers to itself, not PostgreSQL. Then I would test the database TCP port, Kubernetes Service selectors and EndpointSlices, followed by database authentication. In AKS I would check relevant network restrictions without trying to manipulate Docker bridge networks on nodes.”

**Why / how:** TCP success doesn't prove DB credentials are correct.

**Minimal command / configuration:**

```text
docker network inspect releaseguard-net
kubectl get svc,endpointslices -n <namespace>
python -c "import socket;socket.create_connection(('db',5432),5)"
```

### Q29. How do you handle Docker disk and build-cache exhaustion?

**Spoken answer:** “I would inspect disk usage to identify unused images, stopped containers, build cache or volumes. I would prune only disposable resources on an approved build agent, preserving database volumes and any images needed for rollback. For AKS nodes, I would investigate containerd and kubelet storage behavior rather than run Docker cleanup commands.”

**Why / how:** docker system prune -a can delete images; never blindly prune volumes on a database host.

**Minimal command / configuration:**

```text
docker system df -v
docker builder du
docker builder prune
docker image prune
```

### Q30. How do you troubleshoot and recover a crashing AKS container?

**Spoken answer:** “I would check Pod events, prior logs, termination reason and image configuration, then narrow the issue to dependencies, UID permissions, network settings, probes or memory limits. I would test a corrected image in Dev. During a Production incident I would restore the previous approved Helm release or artifact and verify application functionality.”

**Why / how:** Rollback is a recovery action; actual root cause needs separate remediation.

**Minimal command / configuration:**

```text
kubectl describe pod <pod> -n <namespace>
kubectl logs <pod> -n <namespace> --previous
helm history <release> -n <namespace>
helm rollback <release> <healthy-revision> -n <namespace> --wait --timeout 5m
```

## Batch 7 — Security incidents and supply-chain controls (Q31–Q35)

### Q31. How do you respond to a compromised base image across teams?

**Spoken answer:** “I would inventory affected deployed digests and the upstream package or base-image lineage. I would assess impact, approve a patched base, rebuild and scan each dependent image and test the new digests. I would roll out approved replacements and update the organization base-image policy.”

**Why / how:** Changing a tag does not patch an existing deployed digest; rebuilding is required.

**Minimal command / configuration:**

```text
trivy image --scanners vuln --severity HIGH,CRITICAL --exit-code 1 <affected-image>
docker buildx build --pull --platform linux/amd64 -t <new-image> --load ./app/backend
```

### Q32. What if a secret was embedded in an image layer?

**Spoken answer:** “I would assume compromise, revoke the exposed credential and restrict access to affected images and build artifacts. Removing the file in a later layer does not eliminate earlier-layer contents. I would rebuild cleanly with BuildKit secret mounts, inspect exposure and verify source and CI policy corrections.”

**Why / how:** Deleting a registry tag cannot retract copies already downloaded or cached.

**Minimal command / configuration:**

```text
docker history --no-trunc <image>
# RUN --mount=type=secret,id=pip_conf,target=/etc/pip.conf pip install ...
```

### Q33. Why is docker.sock or privileged mode unsafe in a CI container?

**Spoken answer:** “Docker socket access can let code control the host daemon, start privileged containers and mount host paths. Privileged mode also broadens host device and capability access. I would avoid both for untrusted CI, prefer disposable isolated builders and keep image publishing permissions separate from build execution.”

**Why / how:** Even a read-only bind mount of the Docker socket can expose a modifiable API.

**Minimal command / configuration:**

```text
# NEVER grant untrusted jobs: -v /var/run/docker.sock:/var/run/docker.sock --privileged
```

### Q34. How do you protect against malicious Dockerfile modifications in PRs?

**Spoken answer:** “A Dockerfile is executable build logic, so a malicious RUN command can execute during PR validation. I would build untrusted changes only on isolated disposable agents without cloud publishing credentials, then enforce scans and source review before privileged publishing. A protected WIF service connection would only be accessible to approved publish pipelines.”

**Why / how:** Docker build --check is useful but cannot prove absence of malicious commands; --network=none is not a complete sandbox.

**Minimal command / configuration:**

```text
docker buildx build --check ./app/backend
# Azure publish credentials: only protected post-merge job
```

### Q35. How do you verify image signatures and build provenance?

**Spoken answer:** “I would link every approved image digest to its source commit, CI run and security findings, then sign the digest with a trusted key or workload identity. Before Production I would validate the signature, trusted signer and provenance claims and deploy only the verified digest. Where supported, admission policies can block images without the required evidence.”

**Why / how:** Signatures prove signer authorization, not vulnerability-free software. This is proposed, not yet implemented ReleaseGuard.

**Minimal command / configuration:**

```text
cosign sign --key /secure/signing/cosign.key <image>@sha256:<digest>
cosign verify --key /secure/trusted/cosign.pub <image>@sha256:<digest>
```

## Batch 8 — Enterprise standardization, governance and architecture (Q36–Q40)

### Q36. How do you enforce image governance across 50 application teams?

**Spoken answer:** “I would provide approved base images, Dockerfile examples and centralized Azure DevOps templates for tests, Sonatype, Trivy and publishing. I would use Required template checks on protected pipeline resources, GitHub reviews and CODEOWNERS, and restrict ACR publication identity. Security exceptions would be reviewed and time-bound.”

**Why / how:** Template reuse alone is voluntary; required checks and cloud authorization must prevent bypass.

**Minimal command / configuration:**

```text
extends:
  template: templates/container-ci.yml@platform
  parameters:
    dockerfile: app/backend/Dockerfile
```

### Q37. How would you secure ACR publishing, pulling and retention?

**Spoken answer:** “I would give publishing access only to approved CI identities and pulling access only to the AKS kubelet identity, using least-privilege RBAC or repository-scoped ABAC. I would disable unnecessary administrative credentials and protect released digests from overwrite and deletion. I would set retention carefully so approved Dev, Production and rollback artifacts remain available.”

**Why / how:** Registry ABAC-enabled roles differ from standard AcrPush/AcrPull roles; do not assume the existing registry mode.

**Minimal command / configuration:**

```text
az acr show -n acrdevsecopsdevci --query '{admin:adminUserEnabled,mode:roleAssignmentMode}' -o json
az acr manifest list-metadata --registry acrdevsecopsdevci --name releaseguard-backend -o table
```

### Q38. How would you build centrally governed container CI in Azure DevOps?

**Spoken answer:** “I would use shared templates requiring FastAPI/Vite tests, SonarQube, Sonatype policy checks and a Trivy scan of the built image. Only the approved WIF-backed publishing job would authenticate to ACR after all blocking gates pass. I would preserve source SHA, pipeline run and the registry digest as release evidence.”

**Why / how:** For cross-job stages, don't assume Docker images from one Microsoft-hosted agent exist on the next; use an explicit transfer or registry strategy.

**Minimal command / configuration:**

```text
- task: AzureCLI@2
  inputs:
    azureSubscription: sc-azure-dev-wif
    scriptType: bash
    scriptLocation: inlineScript
    inlineScript: |
      set -euo pipefail
      # tests/security must already have passed
      az acr login --name acrdevsecopsdevci
```

### Q39. How do you promote Docker images from Dev to Production AKS?

**Spoken answer:** “I would build and scan once in CI, publish the image to ACR and capture its approved SHA256 digest. Dev CD would deploy that digest, and Production CD would reuse the exact same digest following approval and verification. I would validate rollout and restore the prior healthy Helm revision if needed.”

**Why / how:** Helm chart must support image digest; --atomic is a Helm 3 failure rollback control.

**Minimal command / configuration:**

```text
helm upgrade --install releaseguard-backend ./helm/backend -n <namespace> --set image.repository=<registry/repo> --set image.digest=sha256:<digest> --atomic --wait --timeout 5m
```

### Q40. Design an enterprise Docker/ACR/AKS delivery platform for ReleaseGuard.

**Spoken answer:** “I would protect GitHub source and use standardized Azure DevOps CI to validate FastAPI, Vite and dependency security, then build and Trivy-scan both runtime images. Only authorized WIF-backed jobs would publish approved images to ACR, retaining immutable digests and release evidence. Terraform would manage Azure infrastructure, and Helm would deploy the exact verified digest to AKS with separate environment approvals, least privilege and recovery controls.”

**Why / how:** Distinguish actual ReleaseGuard implementation from proposed enterprise governance, provenance and Production practices.

**Minimal command / configuration:**

```text
GitHub PR → ADO tests/SonarQube/Sonatype → Docker/Trivy → ACR digest → Dev Helm → approved Production Helm
```

## Part B — 15 scenario mock questions and model answers

**Scoring when the mock is actually taken:** Technical accuracy /4, practical implementation /3, clarity and Lead-level reasoning /3, totaling 10 per question (maximum 150). **Current score: Not attempted.** These are the original 15 scenario prompts with model answers to study after attempting them independently.

### M1. Docker caching and .dockerignore compromise

**Interviewer scenario:** FastAPI Dockerfile uses COPY . . before pip install; minor changes rebuild dependencies and .env/.git/.venv are in context.

**Model spoken answer:** “I would copy the dependency manifest first, install dependencies, then copy only necessary source. I would exclude .env, .git, .venv and temporary files with a Dockerfile-specific or context .dockerignore and verify context with a BuildKit build. I would use non-root execution, pinned dependencies and a blocking Trivy scan before publishing.”

**Key command / enforcement:**

```text
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
# .dockerignore: .env* / .git / .venv
```

### M2. Vite/Nginx image is 1.2 GB

**Interviewer scenario:** A Vite frontend image includes Node.js, node_modules and dev tools in the runtime.

**Model spoken answer:** “I would use a Node.js build stage with npm ci and npm run build, then copy dist only into approved Nginx runtime. I would use .dockerignore and approved base image digests, then check file serving, routing and vulnerabilities before release.”

**Key command / enforcement:**

```text
FROM node:22-alpine AS build
# npm ci; npm run build
FROM nginx:stable-alpine
COPY --from=build /app/dist/ /usr/share/nginx/html/
```

### M3. FastAPI exits immediately

**Interviewer scenario:** A newly built backend exits soon after container creation.

**Model spoken answer:** “I would inspect docker ps -a, logs and exit code, check the declared ENTRYPOINT and CMD and verify module paths, installed packages and environment. I would reproduce using the exact image and then validate an approved replacement.”

**Key command / enforcement:**

```text
docker logs --tail 100 releaseguard-backend
docker inspect releaseguard-backend --format '{{.State.ExitCode}} {{.State.Error}}'
```

### M4. Backend OOMKilled exit 137

**Interviewer scenario:** Pod memory limit is 512Mi and process exits with 137.

**Model spoken answer:** “I would confirm termination reason OOMKilled rather than infer it from 137 alone, inspect actual memory requirements and application behavior, and determine whether memory usage must be corrected or limits and requests adjusted. I would test the new resource settings and rollout health.”

**Key command / enforcement:**

```text
kubectl describe pod <pod> -n <namespace>
kubectl get pod <pod> -n <namespace> -o jsonpath='{.status.containerStatuses[*].lastState.terminated.reason}'
```

### M5. FastAPI cannot connect to PostgreSQL

**Interviewer scenario:** App reports connection refused and database host configuration is uncertain.

**Model spoken answer:** “I would check Docker network/Compose service DNS or, in AKS, Service DNS and EndpointSlices. I would test port 5432 and only then authentication and database startup/readiness. I would avoid using localhost for a different container.”

**Key command / enforcement:**

```text
kubectl get svc,endpointslices -n <namespace>
python -c "import socket;socket.create_connection(('db',5432),5)"
```

### M6. ImagePullBackOff from ACR

**Interviewer scenario:** AKS cannot pull an approved backend digest.

**Model spoken answer:** “I would read Pod events for exact status, verify image existence, then check kubelet managed identity RBAC or ABAC repository reader authorization and registry connectivity. I would correct infrastructure through Terraform-managed changes and confirm the Pod pulls successfully.”

**Key command / enforcement:**

```text
kubectl describe pod <pod> -n <namespace>
az acr repository show-tags -n acrdevsecopsdevci --repository releaseguard-backend -o table
```

### M7. ARM64 image deployed to AMD64 AKS

**Interviewer scenario:** Image built on an ARM Mac fails with exec format error.

**Model spoken answer:** “I would check the index and AKS node architecture, rebuild for linux/amd64 or multi-platform and validate it in Dev. If architectures match I would check the entrypoint executable, script format and shebang.”

**Key command / enforcement:**

```text
docker buildx imagetools inspect <image>
kubectl get nodes -o custom-columns=ARCH:.status.nodeInfo.architecture
```

### M8. Azure secret copied into Docker layer

**Interviewer scenario:** Developer uses ARG and RUN to write a credential then deletes it in a later layer.

**Model spoken answer:** “I would treat the secret as exposed, revoke it, restrict affected images and investigate access. I would rebuild from clean layers with BuildKit secret mounts, scan for leaks and protect CI from repeating the issue.”

**Key command / enforcement:**

```text
# RUN --mount=type=secret,id=pip_conf,target=/etc/pip.conf pip install ...
```

### M9. Privileged Docker socket container

**Interviewer scenario:** A CI workload requests --privileged and /var/run/docker.sock mount.

**Model spoken answer:** “I would explain that socket access can control the host Docker daemon and privileged mode undermines isolation. I would use isolated disposable builders without host daemon access and restrict Azure publish identities. No application should gain host privileges to solve ordinary permission failures.”

**Key command / enforcement:**

```text
docker run --user 10001 --cap-drop ALL --security-opt no-new-privileges:true <image>
```

### M10. PostgreSQL data disappears on recreate

**Interviewer scenario:** Local database uses writable container layer instead of persistent storage.

**Model spoken answer:** “I would move PostgreSQL data to a named Docker volume locally, and on AKS to a PVC mounted by the PostgreSQL Helm StatefulSet. I would confirm the volume survives a container recreation and protect it from accidental prune commands.”

**Key command / enforcement:**

```text
docker volume create releaseguard-pgdata
# AKS PVC: storageClassName: managed-csi; 5Gi
```

### M11. FastAPI receives traffic before ready

**Interviewer scenario:** New FastAPI Pod is reachable while initialization is incomplete.

**Model spoken answer:** “I would add startup for initialization, readiness for traffic eligibility and liveness for unrecoverable process failures. I would ensure liveness is not tightly dependent on PostgreSQL and test rollout behavior and Pod readiness before deployment.”

**Key command / enforcement:**

```text
readinessProbe:
  httpGet: {path: /health/ready, port: 8000}
  periodSeconds: 5
```

### M12. Developer removes Trivy from publishing pipeline

**Interviewer scenario:** Image pushed to ACR after application team deletes security step.

**Model spoken answer:** “I would require centralized approved templates and Required template checks on the Azure publishing resource, backed by restricted WIF identity access. I would configure blocking Sonatype and Trivy checks as dependencies, protect YAML edits and verify the digest evidence at promotion.”

**Key command / enforcement:**

```text
extends:
  template: templates/container-ci.yml@platform
# enforce Required template check on protected resource
```

### M13. Same source rebuilt into different Dev and Prod images

**Interviewer scenario:** Both stages rebuild commit abc123 but upstream base layer changed.

**Model spoken answer:** “I would avoid rebuilding on promotion. CI would capture the approved ACR image digest, Dev would deploy it, and Production would retrieve the same immutable digest from the authorized release metadata. I would verify actual runtime image identity in AKS.”

**Key command / enforcement:**

```text
kubectl get deployment releaseguard-backend -n <namespace> -o jsonpath='{.spec.template.spec.containers[*].image}'
```

### M14. Compromised base image affects 20 teams

**Interviewer scenario:** Vulnerable base image upstream is found across an application fleet.

**Model spoken answer:** “I would inventory affected image digests with provenance/SBOM, assess exploitation risk, approve patched base images and rebuild dependent applications. I would rerun security gates, validate in Dev and promote new approved digests. I would update organization base-image policy.”

**Key command / enforcement:**

```text
trivy image --severity HIGH,CRITICAL --exit-code 1 <image>
```

### M15. Design enterprise container platform for 50 teams

**Interviewer scenario:** Leadership asks for controlled source-to-AKS container delivery architecture.

**Model spoken answer:** “I would enforce protected GitHub PRs and centrally governed Azure DevOps CI, using Sonatype and Trivy blocking policies and least-privilege Azure identity. I would publish once to ACR, preserve digests and security evidence, deploy through Helm with protected environments and build rollback paths. Terraform would own infrastructure and image lifecycle would retain approved rollback artifacts.”

**Key command / enforcement:**

```text
GitHub PR → ADO tests/security → ACR digest → Dev Helm → approved Production Helm
```

## Part C — Interview quick-reference configurations

### 1. Hardened FastAPI Dockerfile (illustrative)

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt \
    && useradd --create-home --uid 10001 appuser
COPY --chown=10001:10001 . .
USER 10001
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

The illustrative base tag and dependency references must be replaced with approved, pinned versions/digests in a governed pipeline. Verify that `app.main:app` is the real entry point and that runtime paths are writable or mounted as needed.

### 2. Two-stage Vite/Nginx Dockerfile

```dockerfile
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

FROM nginx:stable-alpine
COPY --from=build /app/dist/ /usr/share/nginx/html/
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

Apply the real ReleaseGuard Nginx SPA routing and `/api` configuration, appropriate non-root hardening and tested runtime write paths before use.

### 3. Recommended build-context exclusions

```text
.git
.env
.env.*
.venv/
__pycache__/
.pytest_cache/
node_modules/
dist/
*.pyc
*.log
```

Keep required files in the context; adjust filters per frontend/backend. `.dockerignore` is not a substitute for secrets governance.

### 4. Local Compose — PostgreSQL and backend

```yaml
name: releaseguard
services:
  db:
    image: postgres:16
    environment:
      POSTGRES_DB: releaseguard
      POSTGRES_USER: releaseguard
      POSTGRES_PASSWORD_FILE: /run/secrets/db_password
    secrets: [db_password]
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U releaseguard -d releaseguard"]
      interval: 5s
      timeout: 3s
      retries: 10

  backend:
    build: ./app/backend
    depends_on:
      db:
        condition: service_healthy
    ports:
      - "127.0.0.1:8000:8000"
    # Supply a compatible database credential/configuration securely.
secrets:
  db_password:
    file: ./private/db_password.txt
volumes:
  pgdata:
```

The private password file must be gitignored and access-controlled. The backend configuration is deliberately omitted until it supports reading the password securely.

### 5. AKS runtime restriction and probes

```yaml
# Container fragment inside a Helm-managed Deployment
name: backend
image: acrdevsecopsdevci.azurecr.io/releaseguard-backend@sha256:<approved-digest>
securityContext:
  runAsNonRoot: true
  runAsUser: 10001
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
  capabilities:
    drop: [ALL]
  seccompProfile:
    type: RuntimeDefault
resources:
  requests:
    cpu: 250m
    memory: 256Mi
  limits:
    cpu: "1"
    memory: 512Mi
startupProbe:
  httpGet: {path: /health/live, port: 8000}
  periodSeconds: 5
  failureThreshold: 12
readinessProbe:
  httpGet: {path: /health/ready, port: 8000}
  periodSeconds: 5
livenessProbe:
  httpGet: {path: /health/live, port: 8000}
  periodSeconds: 10
volumeMounts:
  - {name: tmp, mountPath: /tmp}
# Under spec.template.spec.volumes:
# - {name: tmp, emptyDir: {sizeLimit: 64Mi}}
```

Requires real /health endpoints and volume mounts matching the application and Helm chart. The health paths are proposed, not proof they are implemented.

### 6. WIF-backed Azure DevOps image build, scan and publish fragment

```yaml
steps:
  - task: AzureCLI@2
    displayName: Scan and publish approved backend image
    inputs:
      azureSubscription: sc-azure-dev-wif
      scriptType: bash
      scriptLocation: inlineScript
      inlineScript: |
        set -euo pipefail
        IMAGE=acrdevsecopsdevci.azurecr.io/releaseguard-backend
        TAG="$(Build.BuildId)"
        docker build -t "$IMAGE:$TAG" ./app/backend
        trivy image --scanners vuln --severity HIGH,CRITICAL --exit-code 1 "$IMAGE:$TAG"
        az acr login --name acrdevsecopsdevci
        docker push "$IMAGE:$TAG"
        DIGEST=$(az acr manifest show-metadata --registry acrdevsecopsdevci \
          --name "releaseguard-backend:$TAG" --query digest -o tsv)
        echo "Approved digest: $DIGEST"
```

**Prerequisites:** Trivy installed, all unit/integration/SonarQube/Sonatype blocking gates succeeded, Azure WIF identity has scoped ACR publishing rights, and image digest is stored as trusted release metadata. This is a template fragment, not a claim of live workflow configuration.

### 7. Immutable image promotion and Helm 3 rollback

```bash
# Never substitute a tag when an approved digest exists.
IMAGE=acrdevsecopsdevci.azurecr.io/releaseguard-backend
DIGEST=sha256:<approved-digest>

# Illustrative Helm chart: values fields need matching template support.
helm upgrade --install releaseguard-backend ./helm/backend \
  --namespace <namespace> \
  --set image.repository="$IMAGE" \
  --set image.digest="$DIGEST" \
  --atomic --wait --timeout 5m

kubectl get deployment releaseguard-backend -n <namespace> \
  -o jsonpath='{.spec.template.spec.containers[*].image}'
helm history <helm-release> -n <namespace>
helm rollback <helm-release> <healthy-revision> -n <namespace> --wait --timeout 5m
```

Helm 3 `--atomic` rolls back a failed upgrade and implies waiting. Validate any restored release and its image digest; rollback image must still be retained in ACR.

### 8. Troubleshooting commands you should know immediately

```bash
docker ps -a
docker logs --tail 100 <container>
docker inspect <container> --format 'Exit={{.State.ExitCode}} OOM={{.State.OOMKilled}}'
docker network inspect <network>
docker system df -v
docker builder du
docker buildx imagetools inspect <registry/repo:tag>

kubectl describe pod <pod> -n <namespace>
kubectl logs <pod> -n <namespace> --previous
kubectl get svc,endpointslices -n <namespace>
kubectl get nodes -o custom-columns=NAME:.metadata.name,ARCH:.status.nodeInfo.architecture
kubectl rollout status deployment/<deployment> -n <namespace> --timeout=300s
```

## Part D — Enterprise failure patterns and tradeoffs

| Symptom | First test | Correct Lead DevOps response |
|---|---|---|
| CI builds slow after one Python file change | Dockerfile COPY/RUN order | Dependency manifests first; control context and remote BuildKit cache |
| ACR unauthorized or forbidden | Pod events, kubelet identity and ACR permission mode | Least privilege AcrPull or repository reader, not broad Contributor |
| ARM64 image fails on AMD64 AKS | Compare image platforms and node architecture | Rebuild/test for target architecture |
| Exit 137 | Container termination reason | Confirm OOMKilled before changing memory |
| Backend cannot connect to db | DNS, Service/EndpointSlice, port, credentials | Fix the failing layer, not random restarts |
| Secret deleted in later Docker layer | Earlier layers and distribution history | Revoke credential, rebuild clean, restrict artifact |
| Scan step removed but push succeeds | CI dependencies and publishing permission | Enforce centrally, restrict WIF/ACR trust |
| Production rebuilt image differs from Dev | Compare registry SHA256 digests | Build once and promote by digest |
| Disk pressure | Images/cache/volumes inventory | Prune disposable cache only; protect database volumes |
| Unsigned artifact reaches AKS | Provenance, signer and admission controls | Trust verified digest and signer identity; implement policy as approved |

### Five interview distinctions to memorize

1. **Git SHA ≠ image tag ≠ registry digest.** Only the approved digest identifies the exact promoted artifact.
2. **Non-root USER ≠ Docker Rootless Engine.** Different privilege boundaries; AKS uses containerd.
3. **Docker HEALTHCHECK ≠ Kubernetes probes.** Readiness removes traffic; liveness restarts; startup allows initialization.
4. **Dockerfile security lint ≠ safe untrusted build.** Malicious RUN instructions still execute in the builder; isolate PR runners.
5. **Scanning ≠ enforcement.** Sonatype/Trivy must exit nonzero on policy breach, and only approved cloud identities can publish images.

## Part E — Official documentation and scope

- [Dockerfile reference](https://docs.docker.com/reference/dockerfile/)
- [Docker build best practices](https://docs.docker.com/build/building/best-practices/)
- [Multi-stage builds](https://docs.docker.com/build/building/multi-stage/)
- [Build secrets](https://docs.docker.com/build/building/secrets/)
- [Multi-platform builds](https://docs.docker.com/build/building/multi-platform/)
- [Docker storage drivers](https://docs.docker.com/engine/storage/drivers/)
- [Docker Compose startup order](https://docs.docker.com/compose/how-tos/startup-order/)
- [Trivy image scanning](https://trivy.dev/latest/docs/target/container_image/)
- [Kubernetes probes](https://kubernetes.io/docs/concepts/configuration/liveness-readiness-startup-probes/)
- [Azure ACR RBAC and ABAC](https://learn.microsoft.com/en-us/azure/container-registry/container-registry-rbac-built-in-roles-overview)
- [Azure DevOps approvals and checks](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/approvals)

**Practice status:** 40 preparation questions complete; 15 Docker mock scenarios listed and model answers documented. No actual Docker mock responses or scores yet. Complete the mock before adding score breakdowns or a focused re-test chapter.

**Repository workflow:** Work on a feature branch, submit PR, merge through normal review. Once the remote PR is merged, use `git switch main`, `git pull --ff-only origin main`, `git status`, and `git log -1 --oneline` before subsequent work.
