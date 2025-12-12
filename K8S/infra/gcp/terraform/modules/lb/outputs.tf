output "api_load_balancer_ip" {
  description = "External IP for the Kubernetes API load balancer."
  value       = google_compute_address.api_lb.address
}

output "api_dns_name" {
  description = "DNS name for the Kubernetes API (if Cloud DNS was created)."
  value       = var.create_dns_zone ? "${var.api_domain}.${var.dns_domain}" : ""
}
