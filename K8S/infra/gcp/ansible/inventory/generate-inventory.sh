#!/usr/bin/env bash
set -euo pipefail

TF_DIR="${TF_DIR:-../terraform}"
OUT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! command -v jq >/dev/null 2>&1; then
  echo "jq is required to generate inventory. Install jq and retry." >&2
  exit 1
fi

if ! command -v terraform >/dev/null 2>&1; then
  echo "terraform binary is required in PATH to read outputs." >&2
  exit 1
fi

TF_OUTPUT="$(terraform -chdir="$TF_DIR" output -json)"

BASTION_IP=$(echo "$TF_OUTPUT" | jq -r '.bastion_public_ip.value')
API_IP=$(echo "$TF_OUTPUT" | jq -r '.api_load_balancer_ip.value')
API_DNS=$(echo "$TF_OUTPUT" | jq -r '.api_dns_name.value')
MASTERS=$(echo "$TF_OUTPUT" | jq -r '.master_private_ips.value[]')
WORKERS=$(echo "$TF_OUTPUT" | jq -r '.worker_private_ips.value[]')

API_ENDPOINT="${API_DNS:-$API_IP}:6443"

{
  echo "[bastion]"
  echo "bastion ansible_host=${BASTION_IP}"
  echo
  echo "[master]"
  idx=1
  for ip in $MASTERS; do
    echo "master-${idx} ansible_host=${ip}"
    idx=$((idx + 1))
  done
  echo
  echo "[worker]"
  idx=1
  for ip in $WORKERS; do
    echo "worker-${idx} ansible_host=${ip}"
    idx=$((idx + 1))
  done
  echo
  echo "[all:vars]"
  echo "ansible_ssh_common_args='-o ProxyJump=ubuntu@${BASTION_IP}'"
  echo "api_endpoint=\"${API_ENDPOINT}\""
  echo "pod_network_cidr=\"10.244.0.0/16\""
} > "${OUT_DIR}/hosts.ini"

echo "Inventory written to ${OUT_DIR}/hosts.ini"
