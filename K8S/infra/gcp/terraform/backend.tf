terraform {
  backend "gcs" {
    bucket = "petclinic-state-bucket"  # change to your bucket, must exist
    prefix = "petclinic-kubeadm/state"
  }
}
