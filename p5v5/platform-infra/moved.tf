# The refactor moved these resources into the module. Tell OpenTofu, so it
# updates the state instead of destroying and recreating them.
moved {
  from = kubernetes_namespace_v1.checkout
  to   = module.team["checkout"].kubernetes_namespace_v1.this
}
moved {
  from = kubernetes_resource_quota_v1.checkout
  to   = module.team["checkout"].kubernetes_resource_quota_v1.this
}
moved {
  from = kubernetes_namespace_v1.search
  to   = module.team["search"].kubernetes_namespace_v1.this
}
moved {
  from = kubernetes_resource_quota_v1.search
  to   = module.team["search"].kubernetes_resource_quota_v1.this
}
