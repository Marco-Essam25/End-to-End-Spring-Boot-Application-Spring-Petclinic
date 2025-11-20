# Petclinic DB Chart (CloudNativePG)

This Helm chart deploys a **CloudNativePG** PostgreSQL HA Cluster for the Petclinic app.

## Prerequisites

1) Install the operator (once per cluster):

```
helm repo add cnpg https://cloudnative-pg.github.io/charts
helm repo update
helm upgrade --install cnpg cnpg/cloudnative-pg -n cnpg-system --create-namespace
```

2) Create the namespaces and apply secrets (keep secrets in separate files as you prefer):

Example secrets (type `kubernetes.io/basic-auth`):

```yaml
# secrets/dev/pg-superuser.secret.yaml
apiVersion: v1
kind: Secret
type: kubernetes.io/basic-auth
metadata:
  name: pg-superuser
  namespace: db-dev
stringData:
  username: postgres
  password: changeMeDevSuper
---
# secrets/dev/pg-app.secret.yaml
apiVersion: v1
kind: Secret
type: kubernetes.io/basic-auth
metadata:
  name: pg-app
  namespace: db-dev
stringData:
  username: petclinic
  password: changeMeDevApp
```

Apply them:

```
kubectl create ns db-dev  || true
kubectl create ns db-test || true
kubectl create ns db-prod || true

kubectl apply -f secrets/dev/    -n db-dev
kubectl apply -f secrets/test/   -n db-test
kubectl apply -f secrets/prod/   -n db-prod
```

## Install

```
# dev
helm upgrade --install postgres-dev  ./petclinic-db-chart -f petclinic-db-chart/values-dev.yaml

# test
helm upgrade --install postgres-test ./petclinic-db-chart -f petclinic-db-chart/values-test.yaml

# prod
helm upgrade --install postgres-prod ./petclinic-db-chart -f petclinic-db-chart/values-prod.yaml
```

## Connect from Petclinic

Use the `-rw` service for read/write:

```
jdbc:postgresql://<clusterName>-rw.<namespace>.svc.cluster.local:5432/petclinic
```

Example (prod):

```
jdbc:postgresql://postgres-prod-rw.db-prod.svc.cluster.local:5432/petclinic
```

And inject credentials from the `pg-app` secret:

```yaml
env:
  - name: SPRING_DATASOURCE_USERNAME
    valueFrom:
      secretKeyRef:
        name: pg-app
        key: username
  - name: SPRING_DATASOURCE_PASSWORD
    valueFrom:
      secretKeyRef:
        name: pg-app
        key: password
```

## Notes

- Storage class defaults to `local-path`. Change `storage.className` / `walStorage.className` to your CSI.
- Adjust `instances`, sizes, and resources as needed.
