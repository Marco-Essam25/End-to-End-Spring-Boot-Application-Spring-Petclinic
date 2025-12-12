output "bastion_public_ip" {
  description = "Public IP for the bastion host."
  value       = module.instances.bastion_public_ip
}

output "api_load_balancer_ip" {
  description = "External IP for the Kubernetes API load balancer."
  value       = module.lb.api_load_balancer_ip
}

output "api_dns_name" {
  description = "DNS name for the Kubernetes API (if Cloud DNS was created)."
  value       = module.lb.api_dns_name
}

output "master_private_ips" {
  description = "Private IPs for control plane nodes."
  value       = module.instances.master_private_ips
}

output "worker_private_ips" {
  description = "Private IPs for worker nodes."
  value       = module.instances.worker_private_ips
}

output "control_plane_subnet_cidr" {
  description = "Control plane subnet CIDR."
  value       = var.control_plane_subnet_cidr
}

output "worker_subnet_cidr" {
  description = "Worker subnet CIDR."
  value       = var.worker_subnet_cidr
}

output "public_subnet_cidr" {
  description = "Public subnet CIDR."
  value       = var.public_subnet_cidr
}
