# Priority 8 — DORA Metrics & DevOps Transformation Interview Revision Guide

> **Cornell quick notes:** Cover the Notes column, recall each Cue, then review the one-line answer and one fact. Original question numbering is preserved. Mock answers are study examples, not graded attempts.
> **ReleaseGuard:** Actual Dev GitHub/Azure DevOps WIF/Terraform/ACR/AKS; Production and advanced governance are proposed unless verified. No Monitoring, Observability or SRE.

### Cornell page 1 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q1.** What are DORA metrics? | • **Answer:** I use DORA delivery indicators to evaluate software delivery outcomes rather than just pipeline activity.<br>• **Fact:** Document each metric's exact event source and denominator. |
| **Q2.** How is deployment frequency calculated? | • **Answer:** I would count successful deployments to the agreed target environment per time period.<br>• **Fact:** successful Production deployments / period |
| **Q3.** How do you measure lead time for changes? | • **Answer:** I would use an agreed start event such as commit creation and end event when that change reaches Production.<br>• **Fact:** Production deployment timestamp minus source commit timestamp |
| **Q4.** What is change failure rate? | • **Answer:** I would count Production deployments that introduce a failure requiring remediation or rollback and divide by all Production deployments in the same period.<br>• **Fact:** failing Production changes / total Production changes |
| **Q5.** What is failed-deployment recovery time? | • **Answer:** I would measure elapsed time from a deployment-caused disruption to restoration of acceptable service.<br>• **Fact:** time restored - deployment-failure detection time |

**Summary:** I use DORA delivery indicators to evaluate software delivery outcomes rather than just pipeline activity.

### Cornell page 2 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q6.** What is deployment rework rate? | • **Answer:** I would track the proportion of deployed changes spent correcting recent work when using newer DORA measurement approaches.<br>• **Fact:** qualifying rework deployments / defined relevant deployments |
| **Q7.** How does reliability relate to DORA? | • **Answer:** I would discuss reliability or meeting service expectations as a complementary outcome, not assume deployment speed alone means engineering excellence.<br>• **Fact:** Delivery speed balanced with stability and customer outcomes. |
| **Q8.** Why do definitions matter? | • **Answer:** I would agree on deployment target, failure classification, commit scope and time window across all teams.<br>• **Fact:** One release can include multiple commits and services. |
| **Q9.** How would you collect deployment data from Azure DevOps? | • **Answer:** I would obtain authorized pipeline deployment records including environment, status, commit, run and completion timestamp.<br>• **Fact:** ADO deployment job/run data → normalized event table |
| **Q10.** How would you connect GitHub commits to deployments? | • **Answer:** I would record the Git commit SHA and build run ID with the ACR image digest. CD should emit the same digest and commit to its deployment record.<br>• **Fact:** commit SHA → CI run → ACR digest → CD run |

**Summary:** I would track the proportion of deployed changes spent correcting recent work when using newer DORA measurement approaches.

### Cornell page 3 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q11.** Why use medians and percentiles? | • **Answer:** I would look at distributions because a few long-running changes can distort arithmetic averages.<br>• **Fact:** median(lead-time hours), P90(lead-time hours) |
| **Q12.** Can deployment frequency be gamed? | • **Answer:** Teams can split releases or run no-op deployments just to increase counts. I would count meaningful successful delivery events consistently and pair throughput with failure and rework measures.<br>• **Fact:** Check change content and actual environment promotion. |
| **Q13.** How do you identify failure caused by a deployment? | • **Answer:** I would correlate approved Production deployment records with verified incident or rollback evidence and review causal attribution.<br>• **Fact:** Deployment record + impact classification + owner |
| **Q14.** Why not use only pipeline success rate? | • **Answer:** Pipeline success percentage describes CI execution health, not speed, customer impact or recovery of Production changes.<br>• **Fact:** CI status != successful customer delivery |
| **Q15.** How would you report DORA for multiple repos? | • **Answer:** I would create a normalized event schema keyed by repo, service, commit, environment and digest.<br>• **Fact:** {service,env,commit,digest,completed_at,result} |

**Summary:** I would look at distributions because a few long-running changes can distort arithmetic averages.

### Cornell page 4 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q16.** How do you avoid measuring Dev like Production? | • **Answer:** I would explicitly tag environment tier and define qualifying deployment events.<br>• **Fact:** environment=production qualifier |
| **Q17.** How does a rollback affect change failure rate? | • **Answer:** I would generally investigate a rollback as evidence that a deployed change failed, subject to agreed classification rules.<br>• **Fact:** release ID + rollback-to revision + failure classification |
| **Q18.** Does a hotfix count as a deployment? | • **Answer:** A successful hotfix promoted to Production is a Production deployment event under typical definitions.<br>• **Fact:** hotfix source SHA + approval + release record |
| **Q19.** How do you handle bundled changes? | • **Answer:** I would track each included commit or PR to the first Production deployment containing it.<br>• **Fact:** Many commits → one approved image digest |
| **Q20.** What are common data quality issues? | • **Answer:** I would flag missing source SHAs, mutable image tags, inconsistent timezone handling, manual Production releases and duplicated events.<br>• **Fact:** Validation: SHA present; UTC timestamp; digest unique |

**Summary:** I would explicitly tag environment tier and define qualifying deployment events.

### Cornell page 5 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q21.** How does trunk-based development influence DORA? | • **Answer:** I would encourage small reviewed changes merged frequently with mandatory CI checks to reduce batching and lead time.<br>• **Fact:** Small PRs → faster approved deployments |
| **Q22.** How do feature flags affect deployment frequency? | • **Answer:** I would distinguish shipping an artifact to Production from enabling a feature for users.<br>• **Fact:** deployment != feature exposure |
| **Q23.** How can a release train affect metrics? | • **Answer:** A weekly release train can produce longer lead time even when CI is fast. I would measure waiting time for approvals and batching separately from execution time.<br>• **Fact:** Lead time = queue + review + build + deployment delays |
| **Q24.** How would you reduce change failure rate? | • **Answer:** I would improve unit and integration coverage, required Sonatype/SonarQube/Trivy gates, small changes and canary validation.<br>• **Fact:** Quality gates + small batch size + verified rollback |
| **Q25.** How would you improve deployment recovery time? | • **Answer:** I would preserve approved image digests, automate safe Helm rollback where supported, and document ownership and verification steps.<br>• **Fact:** helm rollback &lt;release> &lt;healthy-revision> --wait |

**Summary:** I would encourage small reviewed changes merged frequently with mandatory CI checks to reduce batching and lead time.

### Cornell page 6 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q26.** What is a good DORA target? | • **Answer:** I would avoid imposing universal numeric targets without business context. I would establish a credible baseline and agree on incremental improvements that preserve quality.<br>• **Fact:** Team-specific baseline + trend + risk checks |
| **Q27.** How do DORA metrics relate to SPACE? | • **Answer:** DORA delivery signals and SPACE developer-productivity dimensions answer different questions.<br>• **Fact:** DORA != individual productivity |
| **Q28.** How can Backstage display delivery metrics? | • **Answer:** I would expose authorized links or service-level delivery summaries in the catalog, tied to the correct Component owner.<br>• **Fact:** Catalog Component → delivery reporting link |
| **Q29.** How can automated pipeline gates impact lead time? | • **Answer:** Security and tests may add compute time but can reduce costly rework and failure.<br>• **Fact:** Parallel tests; publish needs all required security gates |
| **Q30.** How do you ensure DORA is not misused? | • **Answer:** I would measure teams and systems, not use metrics to punish individuals. I would publish definitions and encourage improvement experiments over leaderboard competition.<br>• **Fact:** No per-engineer DORA rankings |

**Summary:** I would avoid imposing universal numeric targets without business context. I would establish a credible baseline and agree on incremental improvements that preserve quality.

### Cornell page 7 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q31.** How do you design a DORA data pipeline? | • **Answer:** I would capture CI/CD release events, source lineage and classified failures through approved APIs, normalize IDs and calculate agreed aggregates.<br>• **Fact:** event ingest → normalize → validate → aggregate |
| **Q32.** How do you handle timezone and clock skew? | • **Answer:** I would store timestamps in UTC with an unambiguous event ordering. I would account for source commit times that may be inaccurate and disclose the chosen authoritative event source.<br>• **Fact:** UTC ISO8601 timestamp; server-side event if available |
| **Q33.** How do you detect duplicate deployment records? | • **Answer:** I would define a stable event key such as pipeline run, environment and deployment attempt.<br>• **Fact:** (runId, environment, attempt) |
| **Q34.** How do you separate release success from availability? | • **Answer:** I would distinguish the deployment tool's success from actual post-release acceptance checks.<br>• **Fact:** Helm rollout + API smoke checks |
| **Q35.** How would you classify canary failures? | • **Answer:** I would identify whether the canary reached Production users and caused impact under the team's agreed failure definition.<br>• **Fact:** canary status + user impact + policy |

**Summary:** I would capture CI/CD release events, source lineage and classified failures through approved APIs, normalize IDs and calculate agreed aggregates.

### Cornell page 8 — Preparation questions

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **Q36.** How do you handle emergency approvals? | • **Answer:** I would retain the emergency-change record, reviewers and deployment lineage. Faster authorization should not bypass all security controls.<br>• **Fact:** emergency release + approved digest |
| **Q37.** How do you calculate change lead time across squashed PRs? | • **Answer:** I would choose an agreed event for change creation and link the squashed merge commit to the original PR and Production artifact.<br>• **Fact:** PR ID → merge SHA → artifact digest |
| **Q38.** What are leading versus lagging measures? | • **Answer:** I would use PR size and queue time as diagnostic inputs while DORA delivery outcomes show resulting performance.<br>• **Fact:** PR queue time vs Production lead time |
| **Q39.** How do you run a DORA improvement experiment? | • **Answer:** I would set a baseline, change one delivery practice—such as immutable image promotion—and measure impact across a defined interval.<br>• **Fact:** baseline → intervention → comparison |
| **Q40.** Design delivery metrics for ReleaseGuard. | • **Answer:** I would trace GitHub commits through Azure DevOps CI, ACR digest and approved AKS deployment records.<br>• **Fact:** source SHA → ADO run → digest → deployment event |

**Summary:** I would retain the emergency-change record, reviewers and deployment lineage. Faster authorization should not bypass all security controls.

### Cornell page 9 — Mock scenarios

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **M1.** Frequency spikes after no-op redeploys | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M2.** Lead time looks negative | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M3.** Two Production releases share one tag | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M4.** One incident counted five times | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M5.** Team splits releases to game metric | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |

**Summary:** I would inspect the original release event lineage and the metric's documented definition.

### Cornell page 10 — Mock scenarios

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **M6.** Weekly release train has long lead time | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M7.** PR approval slows pipeline but reduces failures | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M8.** Hotfix rollback counted as successful delivery | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M9.** CI green but Production broken | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M10.** Dev-only project asked for Production DORA | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |

**Summary:** I would inspect the original release event lineage and the metric's documented definition.

### Cornell page 11 — Mock scenarios

| Cue / Interview question | Notes (two concise bullets) |
|---|---|
| **M11.** Canary aborted before customer exposure | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M12.** Backstage shows a team's wrong service data | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M13.** Different teams use different change start times | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M14.** Recovery duration includes investigation after restoration | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |
| **M15.** Design enterprise DORA program for 50 teams | • **Answer:** I would inspect the original release event lineage and the metric's documented definition.<br>• **Fact:** Check approved source, identity and verified outcome. |

**Summary:** I would inspect the original release event lineage and the metric's documented definition.

## Final Cornell recall

- **What?** Identify the expected mechanism.
- **How?** Name one enforcing control or command.
- **Proof?** Verify an observable result.
- **Truth boundary:** Distinguish implemented Dev features from proposed Production controls.

**Coverage:** 55 original questions/scenarios preserved as cues.
