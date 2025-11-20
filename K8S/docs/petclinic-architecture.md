# Petclinic Platform Architecture & Deployment Reference

## 1. System Overview

- **Workloads**
  - *Petclinic application* – Spring Boot service packaged as a custom Docker image, deployed via `K8S/petclinic-chart`.
  - *PostgreSQL HA clusters* – Managed by CloudNativePG (CNPG) through `K8S/petclinic-db-chart`.
- **Environments** – Dedicated namespaces for `dev`, `test`, and `prod`. Each environment receives its own DB cluster (`db-<env>`) and app namespace (`<env>`).
- **Ingress** – HAProxy Kubernetes Ingress Controller (`haproxytech/kubernetes-ingress`) fronting environment-specific hostnames.
- **Automation** – `K8S/deploy-all.sh` orchestrates namespace creation, operator installs, DB secrets, CNPG clusters, and app releases.

```
┌───────────────┐     ┌───────────────────┐     ┌─────────────────────┐
│ HAProxy LB    │ --> │ petclinic ingress │ --> │ petclinic svc/pods  │
│ (haproxytech) │     └───────────────────┘     └────────┬────────────┘
└──────┬────────┘                                      │
       │                                               │ JDBC
       │ DNS: petclinic-*.devops.local                 ▼
       │                                         ┌───────────────┐
       └────────────────────────────────────────►│ CNPG Cluster  │
                                                 │ (postgres-*)  │
                                                 └───────────────┘
```

## 2. Deployment Flow

1. **Prerequisites**
   - Docker/k3d (or target cluster) running with API access.
   - `kubectl` and `helm` configured.
   - Worker nodes labeled `node-role.kubernetes.io/worker=true` to host CNPG pods.

2. **Bootstrap Script (`./K8S/deploy-all.sh`)**
   1. Ensures namespaces: `haproxy-ingress`, `cnpg-system`, `db-dev/test/prod`, and `dev/test/prod`.
   2. Installs/updates:
      - CNPG operator (`cnpg/cloudnative-pg`).
      - HAProxy ingress controller (`haproxytech/kubernetes-ingress`, optional overrides in `K8S/haproxy-values.yaml`).
   3. Applies secrets per environment (e.g., `K8S/petclinic-db-chart/secrets-prod.yaml`).
   4. Deploys CNPG clusters via Helm (instances, storage, WAL settings in `values-*.yaml`).
   5. Deploys the Petclinic app releases with environment-specific values (ingress host, DB env vars, resources, autoscaling).

3. **Monitoring (Optional)**
   - `kube-prometheus-stack` tarball (`K8S/kube-prometheus-stack-79.5.0.tgz`) enables Prometheus, Alertmanager, Grafana.
   - Apply Prometheus Operator CRDs and install from local tarball when internet access is restricted.

## 3. Configuration Highlights

### Application Chart (`K8S/petclinic-chart`)
- Supports `autoscaling` (HPA) and `vpa`.
- Ingress hosts per env (`petclinic-dev.devops.local`, etc.).
- DB connectivity defined via env vars referencing CNPG services (`postgres-<env>-rw.db-<env>.svc.cluster.local`).
- Scheduling options: node affinity and tolerations for prod isolation.

### Database Chart (`K8S/petclinic-db-chart`)
- Default of three instances per environment for HA.
- Separate storage/WAL PVC sizes per env.
- Secrets provide `pg-superuser` and `pg-app` credentials.
- `scheduling` block ensures pods target worker nodes; optionally add topology spread constraints for resilience.

### Ingress Layer
- HAProxy controller exposes ingress class `haproxy`.
- `K8S/ingress.yaml` provides a manual example mapping `petclinic.local` to the app service.

## 4. Operational Procedures

### Verification
```bash
kubectl get pods -A
kubectl get svc,ingress -A
kubectl get clusters.postgresql.cnpg.io -A
kubectl logs -n prod deploy/petclinic-prod --tail=100
```

### Database Failover
- CNPG automatically promotes replicas; monitor via `kubectl get cluster postgres-prod -n db-prod -o yaml | yq '.status.instances'`.
- Use `kubectl describe cluster postgres-prod -n db-prod` to inspect condition states.

### Scaling
- Adjust app replica/HPA counts in `values-<env>.yaml`.
- Update CNPG `instances` or pod resources via Helm upgrade.

## 5. Security & Secrets

- Secrets are stored as Kubernetes `kubernetes.io/basic-auth` objects (`pg-superuser`, `pg-app`).
- Consider migrating to `ExternalSecret`/Vault integration for production.
- TLS for ingress is optional; configure `ingress.tls` in values files and provide certificates (e.g., via cert-manager).

## 6. Future Work & Enhancements

1. **Observability**
   - Automate Prometheus stack deploy inside `deploy-all.sh` with toggles.
   - Add ServiceMonitors for Petclinic and CNPG to collect metrics.
2. **CI/CD Integration**
   - Wire `deploy-all.sh` (or individual Helm commands) into a GitHub Actions/GitLab pipeline with environment promotion gates.
3. **Secrets Management**
   - Replace static YAML secrets with sealed-secrets or External Secrets Operator backed by Vault.
4. **Disaster Recovery**
   - Enable CNPG backup/restore pipelines (e.g., MinIO/S3 object storage) and document recovery drills.
5. **Ingress Hardening**
   - Apply WAF/Rate limiting policies, and automate TLS certificates per environment.
6. **Cost & Capacity**
   - Parameterize node pools and auto-scaling groups for production with Infrastructure-as-Code (Terraform) and integrate with `deploy-all.sh`.
7. **Multi-tenancy**
   - Convert environment-specific releases into Helmfile/ArgoCD Applications to simplify multi-cluster management.

## 7. Reference Files

| Component | Path |
|-----------|------|
| Automation script | `K8S/deploy-all.sh` |
| Petclinic chart | `K8S/petclinic-chart/` |
| CNPG chart | `K8S/petclinic-db-chart/` |
| Secrets | `K8S/petclinic-db-chart/secrets-*.yaml` |
| Architecture doc (this file) | `K8S/docs/petclinic-architecture.md` |
| Deployment runbook | `K8S/docs/deployment-guide.md` |
| Local monitoring tarball | `K8S/kube-prometheus-stack-79.5.0.tgz` |

Use this document as the canonical reference when onboarding new operators or planning infra changes. Combine it with the deployment guide for day-to-day runbooks and the presentation outline for stakeholder briefings.
