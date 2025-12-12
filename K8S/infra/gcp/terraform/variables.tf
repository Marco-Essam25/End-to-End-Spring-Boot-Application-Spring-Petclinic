variable "project_id" {
  description = "GCP project ID to deploy resources into."
  type        = string
}

variable "region" {
  description = "GCP region for the cluster."
  type        = string
  default     = "us-central1"
}

variable "zones" {
  description = "List of zones to spread masters and workers across."
  type        = list(string)
  default     = ["us-central1-a", "us-central1-b", "us-central1-c"]
}

variable "name_prefix" {
  description = "Prefix added to all resource names."
  type        = string
  default     = "petclinic"
}

variable "master_count" {
  description = "Number of control plane nodes."
  type        = number
  default     = 3
}

variable "worker_count" {
  description = "Number of worker nodes."
  type        = number
  default     = 3
}

variable "bastion_machine_type" {
  description = "Machine type for the bastion host."
  type        = string
  default     = "e2-small"
}

variable "master_machine_type" {
  description = "Machine type for control plane nodes."
  type        = string
  default     = "e2-standard-2"
}

variable "worker_machine_type" {
  description = "Machine type for worker nodes."
  type        = string
  default     = "e2-standard-2"
}

variable "public_subnet_cidr" {
  description = "CIDR for the public subnet (bastion, load balancer)."
  type        = string
  default     = "10.10.0.0/24"
}

variable "control_plane_subnet_cidr" {
  description = "CIDR for the private control plane subnet."
  type        = string
  default     = "10.10.1.0/24"
}

variable "worker_subnet_cidr" {
  description = "CIDR for the private worker subnet."
  type        = string
  default     = "10.10.2.0/24"
}

variable "allowed_ssh_cidrs" {
  description = "CIDRs allowed to SSH into the bastion."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "allowed_api_cidrs" {
  description = "CIDRs allowed to reach the Kubernetes API load balancer."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "allowed_nodeport_cidrs" {
  description = "CIDRs allowed to reach NodePort ranges (if needed)."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "ssh_username" {
  description = "Linux user to provision on instances for SSH."
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key added to instance metadata."
  type        = string
}

variable "instance_image" {
  description = "Base image for nodes and bastion."
  type        = string
  default     = "ubuntu-os-cloud/ubuntu-2204-lts"
}

variable "create_dns_zone" {
  description = "Create a Cloud DNS managed zone for the API endpoint."
  type        = bool
  default     = true
}

variable "dns_zone_name" {
  description = "Cloud DNS managed zone name (must be unique within the project)."
  type        = string
  default     = "petclinic-zone"
}

variable "dns_domain" {
  description = "Base DNS domain (e.g., example.com)."
  type        = string
  default     = "example.com"
}

variable "api_domain" {
  description = "Hostname prefix for the Kubernetes API A record."
  type        = string
  default     = "kubeapi"
}
