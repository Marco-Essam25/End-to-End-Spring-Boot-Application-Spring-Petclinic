# Full Deployment Guide

This guide expands on `K8S/deploy-all.sh` and documents the manual steps required to bootstrap a brand-new cluster.

## 1. Tools and context

- `kubectl version --client`
- `helm version`
- `kubectl config current-context` should point to the destination cluster.

## 2. Prepare the cluster

1. Make sure your ingress controller ports are exposed (see `k3d cluster create ... --port '8080:80@loadbalancer'` for local setups).
2. Label worker nodes so CloudNativePG can avoid the control plane:

   ```bash
   kubectl label node k3d-atoscluster-agent-0 node-role.kubernetes.io/worker=true
   kubectl label node k3d-atoscluster-agent-1 node-role.kubernetes.io/worker=true
   ```

3. Create namespaces:

   ```bash
   kubectl create ns haproxy-ingress || true
   kubectl create ns cnpg-system || true
   kubectl create ns db-dev db-test db-prod || true
   kubectl create ns dev test prod || true
   ```

## 3. Install controllers

```bash
helm repo add cnpg https://cloudnative-pg.github.io/charts --force-update
helm repo add haproxytech https://haproxytech.github.io/helm-charts --force-update
helm repo update

helm upgrade --install cnpg cnpg/cloudnative-pg -n cnpg-system --create-namespace
helm upgrade --install haproxy-ingress haproxytech/kubernetes-ingress -n haproxy-ingress --create-namespace \
  -f K8S/haproxy-values.yaml  # optional override file
```

## 4. Seed database secrets

Apply the bundled secret manifests to the matching DB namespaces:

```bash
kubectl apply -n db-dev  -f K8S/petclinic-db-chart/secrets-dev.yaml
kubectl apply -n db-test -f K8S/petclinic-db-chart/secrets-test.yaml
kubectl apply -n db-prod -f K8S/petclinic-db-chart/secrets-prod.yaml
```

## 5. Deploy PostgreSQL clusters

```bash
helm upgrade --install postgres-dev  K8S/petclinic-db-chart -n db-dev  -f K8S/petclinic-db-chart/values-dev.yaml
helm upgrade --install postgres-test K8S/petclinic-db-chart -n db-test -f K8S/petclinic-db-chart/values-test.yaml
helm upgrade --install postgres-prod K8S/petclinic-db-chart -n db-prod -f K8S/petclinic-db-chart/values-prod.yaml
```

Verification:

```bash
kubectl get clusters.postgresql.cnpg.io -A
kubectl get pods -n db-prod -o wide
kubectl get endpoints -n db-prod postgres-prod-rw
```

## 6. Deploy the Petclinic app

Install one Helm release per environment:

```bash
cd K8S/petclinic-chart

helm upgrade --install petclinic-dev  . -n dev  -f values-dev.yaml
helm upgrade --install petclinic-test . -n test -f values-test.yaml
helm upgrade --install petclinic-prod . -n prod -f values-prod.yaml
```

Each values file injects the correct `SPRING_DATASOURCE_*` settings pointing to the matching CloudNativePG service (e.g., `postgres-prod-rw.db-prod.svc.cluster.local`).

## 7. Configure ingress and DNS

- Ensure your ingress controller exposes port 80/443 (for local k3d, map to host port 8080).
- Update `/etc/hosts` to resolve:
  - `petclinic-dev.devops.local`
  - `petclinic-test.devops.local`
  - `petclinic.devops.local`

## 8. Health checks

```bash
kubectl get pods -n prod
kubectl logs -n prod deploy/petclinic-prod --tail=100
kubectl port-forward -n prod svc/petclinic-prod 8080:80 &
curl -sf http://localhost:8080/actuator/health
kubectl exec -n prod deploy/petclinic-prod -- \
  bash -c 'apt-get update && apt-get install -y postgresql-client && \
           psql "$SPRING_DATASOURCE_URL" -c "select now()"'
```

## 9. Troubleshooting tips

- **DB pods on wrong nodes**: re-label agent nodes and delete the CNPG pods so they reschedule.
- **Image pull errors**: ensure nodes have outbound access to `ghcr.io` and `docker.io`.
- **Ingress connectivity**: confirm `kubectl get ingress -A` shows addresses and that your local hosts file matches the load balancer IP/port.

For a completely automated run, use `./K8S/deploy-all.sh`. The manual steps above are helpful when you need to customize or debug a specific stage.
