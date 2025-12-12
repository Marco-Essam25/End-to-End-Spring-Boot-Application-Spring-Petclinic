output "bastion_public_ip" {
  description = "Public IP of the bastion."
  value       = google_compute_instance.bastion.network_interface[0].access_config[0].nat_ip
}

output "master_private_ips" {
  description = "Private IPs of master nodes."
  value = [
    for m in google_compute_instance.masters :
    m.network_interface[0].network_ip
  ]
}

output "worker_private_ips" {
  description = "Private IPs of worker nodes."
  value = [
    for w in google_compute_instance.workers :
    w.network_interface[0].network_ip
  ]
}

output "masters" {
  description = "Masters with metadata for load balancer."
  value = [
    for m in google_compute_instance.masters : {
      self_link = m.self_link
      zone      = m.zone
      ip        = m.network_interface[0].network_ip
    }
  ]
}

output "workers" {
  description = "Workers with metadata."
  value = [
    for w in google_compute_instance.workers : {
      self_link = w.self_link
      zone      = w.zone
      ip        = w.network_interface[0].network_ip
    }
  ]
}
