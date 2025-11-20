# Quickstart (dev, test, prod)

## Namespaces
```bash
kubectl create ns ingress-nginx
kubectl create ns db-dev db-test db-prod
kubectl create ns dev test prod
```

## 1) Install NGINX Ingress Controller
```bash
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
helm repo update
helm install ingress-nginx ingress-nginx/ingress-nginx -n ingress-nginx -f ../ingress-nginx-values.yaml
```

## 2) Install Bitnami PostgreSQL HA (one per env)
```bash
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update

# DEV
helm install postgres-dev bitnami/postgresql-ha -n db-dev -f ../postgresql-ha/values-dev.yaml
# TEST
helm install postgres-test bitnami/postgresql-ha -n db-test -f ../postgresql-ha/values-test.yaml
# PROD
helm install postgres-prod bitnami/postgresql-ha -n db-prod -f ../postgresql-ha/values-prod.yaml
```

Verify pgpool Service names created per env (used by the app):
- dev:   `postgres-dev-postgresql-ha-pgpool.db-dev.svc.cluster.local`
- test:  `postgres-test-postgresql-ha-pgpool.db-test.svc.cluster.local`
- prod:  `postgres-prod-postgresql-ha-pgpool.db-prod.svc.cluster.local`

## 3) Label/taint prod nodes (for affinity)
```bash
# optional hard isolation
# kubectl taint nodes <prod-node1> env=prod:NoSchedule
```

## 4) Install the application (one release per env)
```bash
# from inside the petclinic-chart directory

# DEV
helm install petclinic ./ -n dev -f values-dev.yaml

# TEST
helm install petclinic ./ -n test -f values-test.yaml

# PROD (uses affinity)
helm install petclinic ./ -n prod -f values-prod.yaml
```

## 5) DNS (/etc/hosts) for local testing
Map the Ingress external IP to hosts:
- dev:  petclinic-dev.devops.local
- test: petclinic-test.devops.local
- prod: petclinic.devops.local
```

