# One team's namespace and its quota. Every team gets the same shape.
variable "name" {
  type = string
}
variable "cpu" {
  type        = string
  description = "total CPU the team's pods may request"
}
variable "memory" {
  type        = string
  description = "total memory the team's pods may request"
}
variable "pods" {
  type    = number
  default = 10
}

resource "kubernetes_namespace_v1" "this" {
  metadata {
    name   = var.name
    labels = { team = var.name }
  }
}

resource "kubernetes_resource_quota_v1" "this" {
  metadata {
    name      = "team-quota"
    namespace = kubernetes_namespace_v1.this.metadata[0].name
  }
  spec {
    hard = {
      "requests.cpu"    = var.cpu
      "requests.memory" = var.memory
      "limits.memory"   = "${tonumber(trimsuffix(var.memory, "Gi")) * 2}Gi"
      pods              = var.pods
    }
  }
}

output "namespace" {
  value = kubernetes_namespace_v1.this.metadata[0].name
}
