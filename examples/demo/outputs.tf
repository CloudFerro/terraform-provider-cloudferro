output "cluster_id" {
  value = cloudferro_kubernetes_cluster_v1.cluster.id
}

output "static_node_pool_id" {
  value = cloudferro_kubernetes_node_pool_v1.static.id
}

output "autoscale_node_pool_id" {
  value = cloudferro_kubernetes_node_pool_v1.autoscale.id
}

output "kubeconfig" {
  value     = cloudferro_kubernetes_cluster_v1.cluster.kubeconfig.raw
  sensitive = true
}
