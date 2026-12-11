locals {
  kubeconfig = cloudferro_kubernetes_cluster_v1.cluster.kubeconfig
}

# The certificate fields hold base64 kubeconfig data, the providers expect PEM.
provider "kubernetes" {
  host                   = local.kubeconfig.host
  client_certificate     = base64decode(local.kubeconfig.client_certificate)
  client_key             = base64decode(local.kubeconfig.client_key)
  cluster_ca_certificate = base64decode(local.kubeconfig.cluster_ca_certificate)
}

provider "helm" {
  kubernetes = {
    host                   = local.kubeconfig.host
    client_certificate     = base64decode(local.kubeconfig.client_certificate)
    client_key             = base64decode(local.kubeconfig.client_key)
    cluster_ca_certificate = base64decode(local.kubeconfig.cluster_ca_certificate)
  }
}

resource "kubernetes_namespace_v1" "demo" {
  metadata {
    name = "demo"
  }
}

resource "kubernetes_deployment_v1" "nginx" {
  metadata {
    name      = "nginx"
    namespace = kubernetes_namespace_v1.demo.metadata[0].name
  }

  spec {
    replicas = 2

    selector {
      match_labels = { app = "nginx" }
    }

    template {
      metadata {
        labels = { app = "nginx" }
      }

      spec {
        node_selector = { pool = "static" }

        container {
          name  = "nginx"
          image = "nginx:1.27-alpine"

          port {
            container_port = 80
          }
        }
      }
    }
  }

  depends_on = [cloudferro_kubernetes_node_pool_v1.static]
}

resource "helm_release" "podinfo" {
  name       = "podinfo"
  namespace  = kubernetes_namespace_v1.demo.metadata[0].name
  repository = "https://stefanprodan.github.io/podinfo"
  chart      = "podinfo"

  values = [yamlencode({
    replicaCount = 2
    nodeSelector = { pool = "autoscale" }
    tolerations = [{
      key      = "workload"
      operator = "Equal"
      value    = "batch"
      effect   = "NoSchedule"
    }]
  })]

  depends_on = [cloudferro_kubernetes_node_pool_v1.autoscale]
}
