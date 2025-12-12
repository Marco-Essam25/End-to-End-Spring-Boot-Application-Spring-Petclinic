output "network_id" {
  description = "Self link for the VPC network."
  value       = google_compute_network.vpc.id
}

output "public_subnet_id" {
  description = "Self link for the public subnet."
  value       = google_compute_subnetwork.public.id
}

output "control_plane_subnet_id" {
  description = "Self link for the control plane subnet."
  value       = google_compute_subnetwork.private_control_plane.id
}

output "worker_subnet_id" {
  description = "Self link for the worker subnet."
  value       = google_compute_subnetwork.private_workers.id
}
