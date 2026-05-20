# sre-monitoring-stack

Production-grade observability stack deployed into the SRE portfolio EKS cluster using Terraform and Helm. Provides full visibility into cluster and application health through Prometheus, Grafana, and Alertmanager.

## Overview

This repository manages the complete observability stack as code using the Terraform Helm provider. The stack is deployed into a dedicated `monitoring` namespace on the EKS cluster provisioned by [sre-infra-aws](https://github.com/dtyakubu-beep/sre-infra-aws).

## Architecture

```
GitHub (Push to main)
        │
        ▼
GitHub Actions (Terraform CI/CD)
        │
        ▼
Terraform Helm Provider
        │
        ▼
EKS Cluster (monitoring namespace)
├── Prometheus        — scrapes and stores metrics
├── Grafana           — dashboards and visualisation
│   ├── Kubernetes Cluster Overview dashboard
│   ├── Node Exporter Full dashboard
│   └── SLO dashboard
├── Alertmanager      — alert routing and grouping
├── Node Exporter     — EC2 node metrics
└── kube-state-metrics — Kubernetes object metrics
```

## Key Design Decisions

**Terraform Helm Provider** — The monitoring stack is deployed via Terraform rather than raw kubectl or Helm CLI. This means the stack is tracked in Terraform state, enabling clean upgrades, rollbacks, and destruction through the same GitOps pipeline as the infrastructure.

**kube-prometheus-stack** — Uses the official `prometheus-community/kube-prometheus-stack` Helm chart, the industry standard for Kubernetes observability. This bundles Prometheus, Grafana, and Alertmanager with pre-configured Kubernetes monitoring rules out of the box.

**Dedicated Namespace** — The monitoring stack runs in its own `monitoring` namespace, isolating it from application workloads and enabling independent access control.

**Dashboards as Code** — Grafana dashboards are provisioned automatically via the Helm values file — no manual dashboard creation required.

**Separate State** — Terraform state is stored under a separate key (`monitoring/terraform.tfstate`) in the shared S3 bucket, keeping monitoring state isolated from infrastructure state.

## Repository Structure

```
sre-monitoring-stack/
├── .github/
│   └── workflows/
│       ├── deploy.yaml      # Plan on PR, Apply on merge to main
│       └── destroy.yaml     # Manual destroy via workflow_dispatch
├── modules/
│   └── monitoring/
│       ├── main.tf          # kubernetes_namespace and helm_release
│       ├── variables.tf
│       ├── outputs.tf
│       └── values.yaml      # kube-prometheus-stack Helm values
├── main.tf
├── variables.tf
├── outputs.tf
├── providers.tf             # AWS, Helm, and Kubernetes providers
└── backend.tf               # S3 remote state configuration
```

## CI/CD Pipeline

| Trigger | Action |
|---|---|
| Pull Request to `main` | `terraform plan` — shows what will change |
| Push to `main` | `terraform apply` — deploys the stack |
| Manual (`workflow_dispatch`) | `terraform destroy` — removes the stack |

## Prerequisites

- EKS cluster provisioned by [sre-infra-aws](https://github.com/dtyakubu-beep/sre-infra-aws)
- GitHub repository secrets:
  - `AWS_ROLE_ARN` — IAM role ARN
  - `GRAFANA_ADMIN_PASSWORD` — Grafana admin password

## Accessing Grafana

```bash
# Update kubeconfig
aws eks update-kubeconfig --region eu-west-2 --name sre-portfolio-cluster

# Port forward to Grafana
kubectl port-forward svc/kube-prometheus-stack-grafana 3000:80 -n monitoring
```

Then open `http://localhost:3000` — login with username `admin`.

## Accessing Prometheus

```bash
kubectl port-forward svc/kube-prometheus-stack-prometheus 9090:9090 -n monitoring
```

Then open `http://localhost:9090`.

## Example PromQL Queries

```promql
# Request rate for sample app
rate(app_request_count_total[5m])

# Error rate
rate(app_error_count_total[5m])

# 95th percentile latency
histogram_quantile(0.95, rate(app_request_latency_seconds_bucket[5m]))

# SLO — percentage of successful requests
sum(rate(app_request_count_total{status="200"}[5m])) /
sum(rate(app_request_count_total[5m]))
```

## Technologies

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code |
| Helm | Kubernetes package management |
| Prometheus | Metrics collection and storage |
| Grafana | Dashboards and visualisation |
| Alertmanager | Alert routing and grouping |
| Node Exporter | Host-level metrics |
| kube-state-metrics | Kubernetes object metrics |
| GitHub Actions | CI/CD pipeline |

## Related Repositories

| Repo | Description |
|---|---|
| [sre-infra-aws](https://github.com/dtyakubu-beep/sre-infra-aws) | EKS cluster this stack deploys into |
| [sre-sample-app](https://github.com/dtyakubu-beep/sre-sample-app) | Application whose metrics are monitored |
| [sre-gitops-config](https://github.com/dtyakubu-beep/sre-gitops-config) | ArgoCD GitOps configuration |