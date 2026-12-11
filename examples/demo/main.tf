terraform {
  required_providers {
    cloudferro = {
      source = "cloudferro/cloudferro"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.36"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
  }
}

# Connection settings come from CLOUDFERRO_HOST or CLOUDFERRO_REGION,
# CLOUDFERRO_TOKEN and CLOUDFERRO_CERT, see README.md.
provider "cloudferro" {}

resource "cloudferro_kubernetes_cluster_v1" "cluster" {
  name    = var.cluster_name
  version = var.kubernetes_version

  control_plane = {
    flavor = var.control_plane_flavor
    size   = var.control_plane_size
  }

  allowed_cidrs = var.allowed_cidrs
}

resource "cloudferro_kubernetes_node_pool_v1" "static" {
  cluster_id = cloudferro_kubernetes_cluster_v1.cluster.id
  name       = "static"
  flavor     = var.static_pool_flavor
  size       = var.static_pool_size

  volume_size_gib = var.volume_size_gib
  volume_type     = var.volume_type

  labels = [
    { key = "pool", value = "static" },
  ]
}

resource "cloudferro_kubernetes_node_pool_v1" "autoscale" {
  cluster_id = cloudferro_kubernetes_cluster_v1.cluster.id
  name       = "autoscale"
  flavor     = var.autoscale_pool_flavor
  autoscale  = true
  size_min   = var.autoscale_pool_size_min
  size_max   = var.autoscale_pool_size_max

  volume_size_gib = var.volume_size_gib
  volume_type     = var.volume_type

  labels = [
    { key = "pool", value = "autoscale" },
    { key = "workload", value = "batch" },
  ]

  taints = [
    { key = "workload", value = "batch", effect = "NoSchedule" },
  ]
}
