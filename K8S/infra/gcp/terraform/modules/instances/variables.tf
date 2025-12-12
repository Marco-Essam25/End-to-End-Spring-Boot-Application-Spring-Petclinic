variable "name_prefix" {
  description = "Prefix added to instance resources."
  type        = string
}

variable "region" {
  description = "GCP region."
  type        = string
}

variable "zones" {
  description = "Zones to distribute instances across."
  type        = list(string)
}

variable "master_count" {
  description = "Number of control plane nodes."
  type        = number
}

variable "worker_count" {
  description = "Number of worker nodes."
  type        = number
}

variable "bastion_machine_type" {
  description = "Machine type for bastion."
  type        = string
}

variable "master_machine_type" {
  description = "Machine type for masters."
  type        = string
}

variable "worker_machine_type" {
  description = "Machine type for workers."
  type        = string
}

variable "instance_image" {
  description = "Base image for instances."
  type        = string
}

variable "ssh_username" {
  description = "SSH username for metadata keys."
  type        = string
}

variable "ssh_public_key_path" {
  description = "Path to SSH public key."
  type        = string
}

variable "public_subnetwork_id" {
  description = "Public subnet self link."
  type        = string
}

variable "control_subnetwork_id" {
  description = "Control plane subnet self link."
  type        = string
}

variable "worker_subnetwork_id" {
  description = "Worker subnet self link."
  type        = string
}
