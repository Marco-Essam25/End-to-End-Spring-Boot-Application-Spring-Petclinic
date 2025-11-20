# Petclinic Platform – Executive Presentation

## Slide 1 – Vision
- Deliver Petclinic across dev/test/prod with consistent Kubernetes tooling.
- Keep database HA, enforce environment isolation, and automate repeatable installs.
- Provide a foundation for observability and future scale.

## Slide 2 – High-Level Architecture
- HAProxy ingress ↔ Petclinic Helm releases ↔ CloudNativePG clusters.
- Separate namespaces per environment; automation script handles the full stack.
- Optional monitoring stack (Prometheus/Grafana) sourced locally for air-gapped installs.

## Slide 3 – Deployment Workflow
1. Run `./K8S/deploy-all.sh`.
2. Script creates namespaces, installs CNPG + HAProxy, applies secrets.
3. Helm upgrades deploy PostgreSQL clusters and Petclinic app per environment.
4. Verification via `kubectl get pods -A`, ingress DNS mapping, health checks.

## Slide 4 – Security & Operations
- Secrets per env (`pg-superuser`, `pg-app`) with potential move to Vault/ESO.
- Node labels keep DB pods on workers; affinity ensures prod workloads stay isolated.
- HPA/VPA toggles per env for right-sizing; CNPG manages DB failover automatically.

## Slide 5 – Current Tooling
- Helm charts under `K8S/petclinic-chart` & `K8S/petclinic-db-chart`.
- Automation script + documentation (`K8S/README.md`, `K8S/docs/deployment-guide.md`).
- Local `kube-prometheus-stack` tarball for offline monitoring installs.

## Slide 6 – Future Work
- Integrate monitoring deployment into the automation script.
- Enhance secrets management (sealed secrets / External Secrets).
- Add automated backups & DR for CloudNativePG clusters.
- Implement CI/CD promotion flow with GitOps tooling (ArgoCD/Flux).
- Introduce SLO-based alerting and dashboards for app & DB.

## Slide 7 – Call to Action
- Align on observability and DR priorities for the next iteration.
- Decide on secrets/PKI strategy before production rollout.
- Schedule rehearsal of full deployment + failover drill using the new documentation.
