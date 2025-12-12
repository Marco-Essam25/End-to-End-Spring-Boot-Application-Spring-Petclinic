variable "name_prefix" {
  description = "Prefix added to load balancer resources."
  type        = string
}

variable "region" {
  description = "GCP region."
  type        = string
}

variable "api_port" {
  description = "Port for the Kubernetes API."
  type        = number
  default     = 6443
}

variable "network_id" {
  description = "Network self link for instance groups."
  type        = string
}

variable "master_instances" {
  description = "List of master instance objects with self_link and zone."
  type = list(object({
    self_link = string
    zone      = string
    ip        = string
  }))
}

variable "create_dns_zone" {
  description = "Whether to create Cloud DNS managed zone."
  type        = bool
  default     = true
}

variable "dns_zone_name" {
  description = "Cloud DNS zone name."
  type        = string
}

variable "dns_domain" {
  description = "Base domain."
  type        = string
}

variable "api_domain" {
  description = "API host prefix."
  type        = string
}
