terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.10"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zones[0]
}

module "network" {
  source = "./modules/network"

  name_prefix              = var.name_prefix
  region                   = var.region
  public_subnet_cidr       = var.public_subnet_cidr
  control_plane_subnet_cidr = var.control_plane_subnet_cidr
  worker_subnet_cidr       = var.worker_subnet_cidr
  allowed_ssh_cidrs        = var.allowed_ssh_cidrs
  allowed_api_cidrs        = var.allowed_api_cidrs
  allowed_nodeport_cidrs   = var.allowed_nodeport_cidrs
}

module "instances" {
  source = "./modules/instances"

  name_prefix            = var.name_prefix
  region                 = var.region
  zones                  = var.zones
  master_count           = var.master_count
  worker_count           = var.worker_count
  bastion_machine_type   = var.bastion_machine_type
  master_machine_type    = var.master_machine_type
  worker_machine_type    = var.worker_machine_type
  instance_image         = var.instance_image
  ssh_username           = var.ssh_username
  ssh_public_key_path    = var.ssh_public_key_path
  public_subnetwork_id   = module.network.public_subnet_id
  control_subnetwork_id  = module.network.control_plane_subnet_id
  worker_subnetwork_id   = module.network.worker_subnet_id
}

module "lb" {
  source = "./modules/lb"

  name_prefix     = var.name_prefix
  region          = var.region
  api_port        = 6443
  network_id      = module.network.network_id
  master_instances = module.instances.masters

  create_dns_zone = var.create_dns_zone
  dns_zone_name   = var.dns_zone_name
  dns_domain      = var.dns_domain
  api_domain      = var.api_domain
}
