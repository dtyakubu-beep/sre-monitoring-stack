module "monitoring" {
  source                 = "./modules/monitoring"
  project_name           = var.project_name
  environment            = var.environment
  grafana_admin_password = var.grafana_admin_password
}