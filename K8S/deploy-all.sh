#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_CHART="${SCRIPT_DIR}/petclinic-chart"
DB_CHART="${SCRIPT_DIR}/petclinic-db-chart"
HAPROXY_VALUES="${SCRIPT_DIR}/haproxy-values.yaml"

ENVIRONMENTS=(dev test prod)
INGRESS_NAMESPACE="haproxy-ingress"
CNPG_NAMESPACE="cnpg-system"
DB_RELEASE_PREFIX="postgres"
APP_RELEASE_PREFIX="petclinic"

SKIP_INGRESS_CONTROLLER="${SKIP_INGRESS_CONTROLLER:-false}"
SKIP_DB_RELEASES="${SKIP_DB_RELEASES:-false}"
SKIP_APP_RELEASES="${SKIP_APP_RELEASES:-false}"

require_tool() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Error: '$1' is required but not installed or not on PATH." >&2
    exit 1
  fi
}

log() {
  printf '\n[%s] %s\n' "$(date +%H:%M:%S)" "$*"
}

ensure_namespace() {
  local ns="$1"
  if kubectl get namespace "$ns" >/dev/null 2>&1; then
    log "Namespace '${ns}' already exists."
  else
    log "Creating namespace '${ns}'."
    kubectl create namespace "$ns"
  fi
}

apply_db_secrets() {
  local env="$1"
  local ns="db-${env}"
  local secret_file="${DB_CHART}/secrets-${env}.yaml"
  if [[ ! -f "${secret_file}" ]]; then
    echo "Error: missing secrets file '${secret_file}'." >&2
    exit 1
  fi
  log "Applying database secrets for '${env}' (${secret_file})."
  kubectl apply -n "${ns}" -f "${secret_file}"
}

install_cnpg_operator() {
  log "Installing/Updating CloudNativePG operator."
  helm repo add cnpg https://cloudnative-pg.github.io/charts --force-update >/dev/null
  helm upgrade --install cnpg cnpg/cloudnative-pg \
    -n "${CNPG_NAMESPACE}" \
    --create-namespace
}

install_ingress_controller() {
  if [[ "${SKIP_INGRESS_CONTROLLER,,}" == "true" ]]; then
    log "Skipping ingress controller installation (SKIP_INGRESS_CONTROLLER=true)."
    return
  fi

  log "Installing/Updating HAProxy Kubernetes Ingress controller."
  helm repo add haproxytech https://haproxytech.github.io/helm-charts --force-update >/dev/null

  local helm_args=()
  if [[ -f "${HAPROXY_VALUES}" ]]; then
    helm_args=(-f "${HAPROXY_VALUES}")
  fi

  helm upgrade --install haproxy-ingress haproxytech/kubernetes-ingress \
    -n "${INGRESS_NAMESPACE}" \
    --create-namespace \
    "${helm_args[@]}"
}

install_db_release() {
  local env="$1"
  local ns="db-${env}"
  local release="${DB_RELEASE_PREFIX}-${env}"
  local values_file="${DB_CHART}/values-${env}.yaml"
  if [[ ! -f "${values_file}" ]]; then
    echo "Error: missing DB values file '${values_file}'." >&2
    exit 1
  fi
  log "Deploying CloudNativePG cluster '${release}' in namespace '${ns}'."
  helm upgrade --install "${release}" "${DB_CHART}" \
    -n "${ns}" \
    --create-namespace \
    -f "${values_file}"
}

install_app_release() {
  local env="$1"
  local ns="${env}"
  local release="${APP_RELEASE_PREFIX}-${env}"
  local values_file="${APP_CHART}/values-${env}.yaml"
  if [[ ! -f "${values_file}" ]]; then
    echo "Error: missing app values file '${values_file}'." >&2
    exit 1
  fi
  log "Deploying Petclinic release '${release}' into namespace '${ns}'."
  helm upgrade --install "${release}" "${APP_CHART}" \
    -n "${ns}" \
    --create-namespace \
    -f "${values_file}"
}

verify_tools() {
  require_tool kubectl
  require_tool helm
}

main() {
  verify_tools

  log "Ensuring core namespaces exist."
  ensure_namespace "${INGRESS_NAMESPACE}"
  ensure_namespace "${CNPG_NAMESPACE}"
  for env in "${ENVIRONMENTS[@]}"; do
    ensure_namespace "db-${env}"
    ensure_namespace "${env}"
  done

  install_cnpg_operator
  install_ingress_controller

  if [[ "${SKIP_DB_RELEASES,,}" != "true" ]]; then
    for env in "${ENVIRONMENTS[@]}"; do
      apply_db_secrets "${env}"
      install_db_release "${env}"
    done
  else
    log "Skipping database releases (SKIP_DB_RELEASES=true)."
  fi

  if [[ "${SKIP_APP_RELEASES,,}" != "true" ]]; then
    for env in "${ENVIRONMENTS[@]}"; do
      install_app_release "${env}"
    done
  else
    log "Skipping application releases (SKIP_APP_RELEASES=true)."
  fi

  log "Deployment workflow completed."
  echo "Next steps:"
  echo "  - Label your worker nodes (e.g., 'kubectl label node <node> node-role.kubernetes.io/worker=true')."
  echo "  - Map ingress hosts to the cluster load balancer IP in /etc/hosts."
  echo "  - Run 'kubectl get pods -A' to verify everything is healthy."
}

main "$@"
