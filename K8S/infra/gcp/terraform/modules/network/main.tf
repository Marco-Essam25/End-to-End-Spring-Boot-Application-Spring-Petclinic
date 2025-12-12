locals {
  health_check_cidrs = [
    "35.191.0.0/16",
    "130.211.0.0/22"
  ]
}

resource "google_compute_network" "vpc" {
  name                    = "${var.name_prefix}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "public" {
  name          = "${var.name_prefix}-public"
  ip_cidr_range = var.public_subnet_cidr
  region        = var.region
  network       = google_compute_network.vpc.id
}

resource "google_compute_subnetwork" "private_control_plane" {
  name                     = "${var.name_prefix}-private-control"
  ip_cidr_range            = var.control_plane_subnet_cidr
  region                   = var.region
  network                  = google_compute_network.vpc.id
  private_ip_google_access = true
}

resource "google_compute_subnetwork" "private_workers" {
  name                     = "${var.name_prefix}-private-workers"
  ip_cidr_range            = var.worker_subnet_cidr
  region                   = var.region
  network                  = google_compute_network.vpc.id
  private_ip_google_access = true
}

resource "google_compute_router" "router" {
  name    = "${var.name_prefix}-router"
  region  = var.region
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "nat" {
  name                               = "${var.name_prefix}-nat"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name                    = google_compute_subnetwork.private_control_plane.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }

  subnetwork {
    name                    = google_compute_subnetwork.private_workers.id
    source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
  }
}

resource "google_compute_firewall" "allow_ssh_bastion" {
  name    = "${var.name_prefix}-allow-ssh-bastion"
  network = google_compute_network.vpc.id

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.allowed_ssh_cidrs
  target_tags   = ["bastion"]
}

resource "google_compute_firewall" "allow_internal" {
  name    = "${var.name_prefix}-allow-internal"
  network = google_compute_network.vpc.id

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = [
    var.public_subnet_cidr,
    var.control_plane_subnet_cidr,
    var.worker_subnet_cidr,
  ]
}

resource "google_compute_firewall" "allow_ssh_from_bastion" {
  name    = "${var.name_prefix}-allow-ssh-from-bastion"
  network = google_compute_network.vpc.id

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_tags = ["bastion"]
  target_tags = ["masters", "workers"]
}

resource "google_compute_firewall" "allow_k8s_api" {
  name    = "${var.name_prefix}-allow-k8s-api"
  network = google_compute_network.vpc.id

  allow {
    protocol = "tcp"
    ports    = ["6443"]
  }

  source_ranges = concat(var.allowed_api_cidrs, local.health_check_cidrs)
  target_tags   = ["masters"]
}

resource "google_compute_firewall" "allow_nodeports" {
  name    = "${var.name_prefix}-allow-nodeports"
  network = google_compute_network.vpc.id

  allow {
    protocol = "tcp"
    ports    = ["30000-32767"]
  }

  allow {
    protocol = "udp"
    ports    = ["30000-32767"]
  }

  source_ranges = var.allowed_nodeport_cidrs
  target_tags   = ["workers"]
}
