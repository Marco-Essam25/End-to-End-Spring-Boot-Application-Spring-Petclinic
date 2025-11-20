# Petclinic Kubernetes Stack

This directory contains everything needed to stand up the Petclinic application and its PostgreSQL databases across the `dev`, `test`, and `prod` environments. The deployment uses:

- **CloudNativePG** (`K8S/petclinic-db-chart`) to run highly-available PostgreSQL clusters.
- **Petclinic Helm chart** (`K8S/petclinic-chart`) to ship the Spring Boot application with ingress/HPA/VPA toggles.
- **Ingress controller** (default: `ingress-haproxy`) and optional standalone manifests such as `K8S/ingress.yaml`.

## Prerequisites

- `kubectl` and `helm` installed and pointing at the target cluster.
- Container runtime/cluster with enough nodes (label agent nodes with `node-role.kubernetes.io/worker=true` so the DB chart schedules there).
- Network access for pulling container images (GitHub Container Registry for CloudNativePG/PostgreSQL + Docker Hub for Petclinic).

## One-command bootstrap

From the repository root run:

```bash
./K8S/deploy-all.sh
```

The script is idempotent. It:

1. Creates the namespaces (`ingress-haproxy`, `cnpg-system`, `db-*`, and the app namespaces).
2. Installs or upgrades the CloudNativePG operator.
3. Installs the ingress controller (skip via `SKIP_INGRESS_CONTROLLER=true ./K8S/deploy-all.sh` if you already have one).
4. Applies the database secrets (`K8S/petclinic-db-chart/secrets-*.yaml`), deploys the three PostgreSQL clusters, then deploys the Petclinic application for each environment.

Optional flags:

- `SKIP_DB_RELEASES=true` — leave existing DB clusters in place while still updating the operator/ingress.
- `SKIP_APP_RELEASES=true` — only prep infra and DB.

## Verification checklist

```bash
kubectl get pods -A
kubectl get svc -n prod
kubectl logs -n prod deploy/petclinic-prod --tail=50
kubectl get clusters.postgresql.cnpg.io -A
```

Update `/etc/hosts` (or DNS) to point `petclinic-dev.devops.local`, `petclinic-test.devops.local`, and `petclinic.devops.local` at your ingress load balancer IP/port.

## More documentation

- `K8S/docs/deployment-guide.md` — detailed, manual install steps and troubleshooting notes.
- `K8S/petclinic-db-chart/README.md` — CloudNativePG chart reference.
- `K8S/petclinic-chart/README.md` — Petclinic Helm chart values, probes, ingress options, and overrides.
