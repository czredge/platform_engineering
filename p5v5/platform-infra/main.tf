# Team namespaces: one line per team, the same shape for all.
locals {
  teams = {
    checkout = { cpu = "2", memory = "2Gi", pods = 20 }
    search   = { cpu = "1", memory = "1Gi", pods = 10 }
    payments = { cpu = "1", memory = "2Gi", pods = 10 }
    billing  = { cpu = "1", memory = "1Gi", pods = 10 }
  }
}

module "team" {
  source   = "./modules/team-namespace"
  for_each = local.teams

  name   = each.key
  cpu    = each.value.cpu
  memory = each.value.memory
  pods   = each.value.pods
}
