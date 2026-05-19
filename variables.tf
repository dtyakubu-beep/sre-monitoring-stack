variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-2"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "sre-portfolio"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

variable "eks_cluster_name" {
  description = "Name of the EKS cluster to deploy monitoring into"
  type        = string
  default     = "sre-portfolio-cluster"
}

variable "grafana_admin_password" {
  description = "Grafana admin password"
  type        = string
  sensitive   = true
}