# Petclinic Helm Chart

This chart deploys the Spring Petclinic application for the `dev`, `test`, and `prod` environments. Each environment receives its own release (e.g., `petclinic-prod`) with ingress, HPA/VPA, probes, and database credentials sourced from CloudNativePG services.

For a one-click experience run `./K8S/deploy-all.sh` from the repo root. The script installs namespaces, the CloudNativePG operator, all PostgreSQL clusters, the ingress controller, and finally this chart for every environment.

## Manual quickstart

### Namespaces
```bash
kubectl create ns dev test prod || true
```

### Dependencies
1. Install the ingress controller (default: HAProxy):
   ```bash
   helm repo add haproxytech https://haproxytech.github.io/helm-charts --force-update
   helm upgrade --install haproxy-ingress haproxytech/kubernetes-ingress -n haproxy-ingress --create-namespace
   ```
2. Install CloudNativePG (if not already):
   ```bash
   helm repo add cnpg https://cloudnative-pg.github.io/charts --force-update
   helm upgrade --install cnpg cnpg/cloudnative-pg -n cnpg-system --create-namespace
   ```
3. Provision databases via the companion chart:
   ```bash
   helm upgrade --install postgres-dev  ../petclinic-db-chart -n db-dev  -f ../petclinic-db-chart/values-dev.yaml
   helm upgrade --install postgres-test ../petclinic-db-chart -n db-test -f ../petclinic-db-chart/values-test.yaml
   helm upgrade --install postgres-prod ../petclinic-db-chart -n db-prod -f ../petclinic-db-chart/values-prod.yaml
   ```

### Deploy the application
Run the chart from `K8S/petclinic-chart`:

```bash
# DEV
helm upgrade --install petclinic-dev  . -n dev  -f values-dev.yaml

# TEST
helm upgrade --install petclinic-test . -n test -f values-test.yaml

# PROD
helm upgrade --install petclinic-prod . -n prod -f values-prod.yaml
```

Each values file injects the correct Postgres service endpoint, secrets (`pg-app`), and ingress host. If you label prod nodes (`kubectl label node <node> nodepool=prod`) or taint them, adjust `affinity`/`tolerations` in the values file accordingly.

### DNS / ingress hosts

Add entries for `petclinic-dev.devops.local`, `petclinic-test.devops.local`, and `petclinic.devops.local` to `/etc/hosts` (or configure DNS) so they resolve to your ingress load balancer IP/port.

## Values overview

- `image.*` — container image reference (defaults to Docker Hub `marcoessam25/petclinic:latest`).
- `env`/`envFrom` — add Spring overrides, credentials, or configmaps.
- `ingress.*` — host, class, TLS secrets per environment (disabled by default in dev/test).
- `resources`, `autoscaling`, and `vpa` — toggle HPA/VPA behavior separately per env.
- `affinity`/`tolerations` — keep prod workloads on specific node pools.

See `values.yaml`, `values-dev.yaml`, `values-test.yaml`, and `values-prod.yaml` for concrete examples.
