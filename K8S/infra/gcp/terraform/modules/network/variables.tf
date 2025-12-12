variable "name_prefix" {
  description = "Prefix added to all network resources."
  type        = string
}

variable "region" {
  description = "GCP region."
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR for the public subnet."
  type        = string
}

variable "control_plane_subnet_cidr" {
  description = "CIDR for the control plane subnet."
  type        = string
}

variable "worker_subnet_cidr" {
  description = "CIDR for the worker subnet."
  type        = string
}

variable "allowed_ssh_cidrs" {
  description = "CIDRs allowed to SSH into the bastion."
  type        = list(string)
}

variable "allowed_api_cidrs" {
  description = "CIDRs allowed to access the Kubernetes API load balancer."
  type        = list(string)
}

variable "allowed_nodeport_cidrs" {
  description = "CIDRs allowed to access NodePorts on workers."
  type        = list(string)
}
