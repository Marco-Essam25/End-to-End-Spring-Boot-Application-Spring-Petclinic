# GCP Kubeadm Cluster (3x Masters, 3x Workers)

This stack provisions the GCP network, bastion, API load balancer, and six VM nodes with Terraform, then bootstraps Kubernetes with Ansible and kubeadm. It keeps masters/workers on private subnets, reachable via a bastion jump host.

## Topology
- VPC with one public subnet (bastion + LB) and two private subnets (masters, workers).
- Bastion: `e2-small` with public IP; SSH restricted by firewall.
- Control plane: three `e2-standard-2` nodes across zones.
- Workers: three `e2-standard-2` nodes across zones.
- External TCP load balancer on port 6443 targeting all masters.
- Cloud NAT for private node egress; optional Cloud DNS zone + A record for the API endpoint.

## Prereqs
- `terraform >= 1.5`, `ansible >= 2.14`, `jq`, `gcloud` authenticated for the target project.
- SSH key pair available locally (referenced by `ssh_public_key_path`).

## Terraform (K8S/infra/gcp/terraform)
1. Copy `terraform.tfvars.example` to `terraform.tfvars` and fill in:
   - `project_id`, `ssh_public_key_path`, optional `dns_domain`/`dns_zone_name`.
   - Tighten `allowed_ssh_cidrs` and `allowed_api_cidrs` for your source IPs.
2. (Recommended) Set up remote state:
   - Create a GCS bucket (once): `gsutil mb -p <project_id> -l <region> -b on gs://<tf-state-bucket>`
   - Copy `backend.tf.example` to `backend.tf` and set `bucket` (and optional `prefix`).
2. Initialize/apply:
   ```bash
   terraform -chdir=K8S/infra/gcp/terraform init
   terraform -chdir=K8S/infra/gcp/terraform apply
   ```
3. Note outputs:
   - `bastion_public_ip`, `api_load_balancer_ip`, `api_dns_name`, `master_private_ips`, `worker_private_ips`.

## Ansible (K8S/infra/gcp/ansible)
1. Generate inventory from Terraform outputs:
   ```bash
   cd K8S/infra/gcp/ansible/inventory
   ./generate-inventory.sh
   ```
   The inventory sets `ProxyJump` through the bastion and points the API endpoint to the DNS name or LB IP.
2. Run the playbook chain:
   ```bash
   cd ..
   ansible-playbook site.yml
   ```
   - `01-prepare-nodes` installs containerd+kube binaries and sysctl settings.
   - `02-init-control-plane` runs `kubeadm init` on master-1, uploads certs, creates join commands, and applies Calico CNI.
   - `03-join-control-plane` adds the two remaining masters.
   - `04-join-workers` joins all workers.
3. Verify from the bastion (after Ansible completes):
   ```bash
   ssh ubuntu@<bastion_public_ip>
   kubectl get nodes
   kubectl get po -A
   ```

## Notes
- Machines default to `e2-small` for bastion and `e2-standard-2` for masters/workers per request; adjust sizes in `variables.tf` if needed.
- The external TCP load balancer fronts the API server. For private-only access, constrain `allowed_api_cidrs` and rely on VPN/peering.
- Cloud DNS is optional; disable by setting `create_dns_zone = false`.
- Calico manifest is pulled from GitHub; ensure outbound access (NAT provided). Swap out with an offline mirror if required.
