# Team namespaces, written by hand: one block per team.
resource "kubernetes_namespace_v1" "checkout" {
  metadata {
    name   = "checkout"
    labels = { team = "checkout" }
  }
}

resource "kubernetes_resource_quota_v1" "checkout" {
  metadata {
    name      = "team-quota"
    namespace = kubernetes_namespace_v1.checkout.metadata[0].name
  }
  spec {
    hard = { "requests.cpu" = "2", "requests.memory" = "2Gi", "limits.memory" = "4Gi", pods = "20" }
  }
}

resource "kubernetes_namespace_v1" "search" {
  metadata {
    name   = "search"
    labels = { team = "search" }
  }
}

resource "kubernetes_resource_quota_v1" "search" {
  metadata {
    name      = "team-quota"
    namespace = kubernetes_namespace_v1.search.metadata[0].name
  }
  spec {
    hard = { "requests.cpu" = "1", "requests.memory" = "1Gi", "limits.memory" = "2Gi", pods = "10" }
  }
}
