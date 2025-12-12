resource "google_compute_instance" "bastion" {
  name         = "${var.name_prefix}-bastion"
  machine_type = var.bastion_machine_type
  zone         = var.zones[0]
  tags         = ["bastion"]

  boot_disk {
    initialize_params {
      image = var.instance_image
      size  = 20
    }
  }

  network_interface {
    subnetwork = var.public_subnetwork_id
    access_config {}
  }

  metadata = {
    ssh-keys = "${var.ssh_username}:${file(var.ssh_public_key_path)}"
  }
}

resource "google_compute_instance" "masters" {
  count        = var.master_count
  name         = "${var.name_prefix}-master-${count.index + 1}"
  machine_type = var.master_machine_type
  zone         = element(var.zones, count.index % length(var.zones))
  tags         = ["k8s", "masters"]

  boot_disk {
    initialize_params {
      image = var.instance_image
      size  = 50
    }
  }

  network_interface {
    subnetwork = var.control_subnetwork_id
  }

  metadata = {
    ssh-keys = "${var.ssh_username}:${file(var.ssh_public_key_path)}"
  }
}

resource "google_compute_instance" "workers" {
  count        = var.worker_count
  name         = "${var.name_prefix}-worker-${count.index + 1}"
  machine_type = var.worker_machine_type
  zone         = element(var.zones, count.index % length(var.zones))
  tags         = ["k8s", "workers"]

  boot_disk {
    initialize_params {
      image = var.instance_image
      size  = 50
    }
  }

  network_interface {
    subnetwork = var.worker_subnetwork_id
  }

  metadata = {
    ssh-keys = "${var.ssh_username}:${file(var.ssh_public_key_path)}"
  }
}
