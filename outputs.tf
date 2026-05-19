output "monitoring_namespace" {
  description = "Monitoring namespace"
  value       = module.monitoring.monitoring_namespace
}

output "grafana_service" {
  description = "Grafana service name"
  value       = module.monitoring.grafana_service_name
}

output "prometheus_service" {
  description = "Prometheus service name"
  value       = module.monitoring.prometheus_service_name
}