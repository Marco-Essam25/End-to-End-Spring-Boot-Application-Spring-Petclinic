locals {
  masters_by_zone = {
    for zone in distinct([for m in var.master_instances : m.zone]) :
    zone => [for m in var.master_instances : m.self_link if m.zone == zone]
  }
}

resource "google_compute_address" "api_lb" {
  name         = "${var.name_prefix}-api-lb"
  region       = var.region
  address_type = "EXTERNAL"
}

resource "google_compute_instance_group" "master_groups" {
  for_each = local.masters_by_zone

  name        = "${var.name_prefix}-master-ig-${replace(each.key, ".", "-")}"
  description = "Masters in ${each.key}"
  zone        = each.key
  network     = var.network_id
  instances   = each.value
}

resource "google_compute_region_health_check" "api" {
  name                = "${var.name_prefix}-api-hc"
  region              = var.region
  timeout_sec         = 5
  check_interval_sec  = 10
  healthy_threshold   = 2
  unhealthy_threshold = 3

  tcp_health_check {
    port = var.api_port
  }
}

resource "google_compute_region_backend_service" "api" {
  name                  = "${var.name_prefix}-api"
  region                = var.region
  load_balancing_scheme = "EXTERNAL"
  protocol              = "TCP"
  health_checks         = [google_compute_region_health_check.api.id]
  session_affinity      = "NONE"

  dynamic "backend" {
    for_each = google_compute_instance_group.master_groups

    content {
      group = backend.value.self_link
    }
  }
}

resource "google_compute_forwarding_rule" "api" {
  name                  = "${var.name_prefix}-api"
  region                = var.region
  ip_address            = google_compute_address.api_lb.address
  load_balancing_scheme = "EXTERNAL"
  port_range            = tostring(var.api_port)
  ip_protocol           = "TCP"
  backend_service       = google_compute_region_backend_service.api.id
}

resource "google_dns_managed_zone" "this" {
  count       = var.create_dns_zone ? 1 : 0
  name        = var.dns_zone_name
  dns_name    = "${var.dns_domain}."
  description = "DNS zone for the Kubernetes API endpoint"
}

resource "google_dns_record_set" "api" {
  count        = var.create_dns_zone ? 1 : 0
  name         = "${var.api_domain}.${var.dns_domain}."
  type         = "A"
  ttl          = 300
  managed_zone = google_dns_managed_zone.this[0].name
  rrdatas      = [google_compute_address.api_lb.address]
}
