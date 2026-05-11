<div align="center">

# ☸️ Enterprise EKS Platform

### Production-Grade Kubernetes Platform on AWS

[![Terraform](https://img.shields.io/badge/Terraform-1.6%2B-7B42BC?logo=terraform)](https://www.terraform.io/)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-1.29-326CE5?logo=kubernetes)](https://kubernetes.io/)
[![AWS EKS](https://img.shields.io/badge/AWS-EKS-FF9900?logo=amazonaws)](https://aws.amazon.com/eks/)
[![Helm](https://img.shields.io/badge/Helm-3.x-0F1689?logo=helm)](https://helm.sh/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![CI/CD](https://img.shields.io/badge/CI%2FCD-GitLab-FC6D26?logo=gitlab)](https://gitlab.com)
[![Security](https://img.shields.io/badge/Security-Trivy%20%7C%20Checkov-green)](docs/security.md)

---

*Enterprise Kubernetes platform built with Terraform, Helm, and GitOps — following AWS EKS best practices, CNCF standards, and production-grade DevSecOps patterns*

</div>

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Architecture](#-architecture)
- [Platform Stack](#-platform-stack)
- [Repository Structure](#-repository-structure)
- [Prerequisites](#-prerequisites)
- [Quick Start](#-quick-start)
- [Terraform Modules](#-terraform-modules)
- [Kubernetes Structure](#-kubernetes-structure)
- [Helm Charts](#-helm-charts)
- [CI/CD Pipeline](#-cicd-pipeline)
- [Security Controls](#-security-controls)
- [Observability](#-observability)
- [Contributing](#-contributing)

---

## 🌐 Overview

This repository contains the complete Infrastructure as Code and Kubernetes configuration for a **production-grade EKS Platform** supporting multiple environments, microservices workloads, and enterprise security requirements.

### Key Capabilities

| Capability | Implementation |
|---|---|
| **Container Orchestration** | Amazon EKS 1.29 (Managed Node Groups) |
| **Infrastructure as Code** | Terraform modules (modular, reusable) |
| **App Deployment** | Helm 3 + GitOps workflow |
| **Auto-scaling** | Cluster Autoscaler + HPA + VPA |
| **Ingress** | AWS Load Balancer Controller (ALB) |
| **Service Mesh** | AWS App Mesh / Istio ready |
| **Secrets** | AWS Secrets Manager + External Secrets Operator |
| **Observability** | Prometheus + Grafana + CloudWatch |
| **Security** | OPA Gatekeeper + Trivy + Falco |
| **IRSA** | IAM Roles for Service Accounts |
| **GitOps** | ArgoCD ready |

---

## 🏛️ Architecture

```
┌───────────────────────────────────────────────────────────────────────┐
│                           AWS REGION (eu-west-1)                      │
│                                                                        │
│  ┌────────────────────────────────────────────────────────────────┐   │
│  │                    VPC: 10.0.0.0/16                            │   │
│  │                                                                │   │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │   │
│  │  │ Public AZ-1a │  │ Public AZ-1b │  │ Public AZ-1c │         │   │
│  │  │  10.0.0.0/24 │  │  10.0.1.0/24 │  │  10.0.2.0/24 │         │   │
│  │  │  ALB / NatGW │  │  ALB / NatGW │  │  ALB / NatGW │         │   │
│  │  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘         │   │
│  │         │                 │                  │                  │   │
│  │  ┌──────▼───────┐  ┌──────▼───────┐  ┌──────▼───────┐         │   │
│  │  │Private AZ-1a │  │Private AZ-1b │  │Private AZ-1c │         │   │
│  │  │ 10.0.10.0/24 │  │ 10.0.11.0/24 │  │ 10.0.12.0/24 │         │   │
│  │  │  EKS Nodes   │  │  EKS Nodes   │  │  EKS Nodes   │         │   │
│  │  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘         │   │
│  │         │                 │                  │                  │   │
│  │  ┌──────▼───────┐  ┌──────▼───────┐  ┌──────▼───────┐         │   │
│  │  │  Data AZ-1a  │  │  Data AZ-1b  │  │  Data AZ-1c  │         │   │
│  │  │ 10.0.20.0/24 │  │ 10.0.21.0/24 │  │ 10.0.22.0/24 │         │   │
│  │  │  RDS/Cache   │  │  RDS/Cache   │  │  RDS/Cache   │         │   │
│  │  └──────────────┘  └──────────────┘  └──────────────┘         │   │
│  └────────────────────────────────────────────────────────────────┘   │
│                                                                        │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────────┐   │
│  │   EKS Control   │  │  AWS Services   │  │    Observability     │   │
│  │      Plane      │  │                 │  │                      │   │
│  │  (AWS Managed)  │  │ • ECR           │  │ • CloudWatch Logs    │   │
│  │                 │  │ • Secrets Mgr   │  │ • Prometheus         │   │
│  │ API Server      │  │ • ACM (TLS)     │  │ • Grafana            │   │
│  │ etcd (encrypted)│  │ • Route53       │  │ • AlertManager       │   │
│  │ Scheduler       │  │ • IAM (IRSA)    │  │ • Container Insights │   │
│  └─────────────────┘  └─────────────────┘  └─────────────────────┘   │
└───────────────────────────────────────────────────────────────────────┘
```

### EKS Cluster Architecture

```
EKS CLUSTER
│
├── System Node Group (dedicated)
│   ├── AWS Load Balancer Controller
│   ├── Cluster Autoscaler
│   ├── External Secrets Operator
│   ├── Prometheus + Grafana
│   ├── Karpenter
│   └── CoreDNS, kube-proxy, CNI
│
├── Application Node Group - On-Demand
│   ├── m6i.large → m6i.2xlarge (auto-scale)
│   └── Critical workloads, stateful services
│
└── Application Node Group - Spot
    ├── m6i.large, m6i.xlarge, m5.large
    └── Stateless workloads, batch processing
```

---

## 🛠️ Platform Stack

| Component | Technology | Version |
|---|---|---|
| Container Orchestration | Amazon EKS | 1.29 |
| Infrastructure as Code | Terraform | 1.6+ |
| Package Manager | Helm | 3.13+ |
| Ingress Controller | AWS Load Balancer Controller | 2.6+ |
| Auto-scaler | Cluster Autoscaler + Karpenter | Latest |
| Service Mesh | AWS App Mesh (optional) | - |
| Secrets | External Secrets Operator | 0.9+ |
| Monitoring | kube-prometheus-stack | 55+ |
| Logging | Fluent Bit → CloudWatch | Latest |
| Policy Engine | OPA Gatekeeper | 3.x |
| Security Scanning | Trivy + Falco | Latest |
| GitOps | ArgoCD | 2.9+ |
| Registry | Amazon ECR | - |
| DNS | ExternalDNS → Route53 | Latest |
| TLS | cert-manager + ACM | Latest |

---

## 📁 Repository Structure

```
enterprise-eks-platform/
│
├── 📁 modules/                          # Reusable Terraform Modules
│   ├── vpc/                             # EKS-optimized VPC
│   ├── eks/                             # EKS cluster + node groups
│   ├── iam/                             # IRSA roles + policies
│   ├── alb-controller/                  # AWS LBC Helm + IAM
│   ├── cluster-autoscaler/              # CA Helm + IAM
│   ├── monitoring/                      # Prometheus + Grafana
│   ├── external-secrets/                # ESO Helm + IAM
│   ├── karpenter/                       # Karpenter provisioner
│   └── s3-backend/                      # Remote state backend
│
├── 📁 environments/                     # Per-environment configs
│   ├── dev/                             # Development EKS cluster
│   └── production/                      # Production EKS cluster
│
├── 📁 k8s/                              # Raw Kubernetes manifests
│   ├── namespaces/                      # Namespace definitions
│   ├── rbac/                            # ClusterRoles, RoleBindings
│   ├── network-policies/                # Network segmentation
│   ├── monitoring/                      # ServiceMonitors, PrometheusRules
│   └── storage-classes/                 # EBS, EFS storage classes
│
├── 📁 helm/                             # Helm Charts
│   ├── apps/
│   │   └── sample-app/                 # Example microservice chart
│   └── addons/                         # Cluster addon values
│
├── 📁 docs/                             # Documentation
│   ├── architecture.md
│   ├── security.md
│   ├── deployment.md
│   ├── observability.md
│   └── runbook.md
│
├── 📁 scripts/                          # Helper scripts
│   ├── bootstrap.sh                     # Bootstrap state backend
│   └── kubeconfig.sh                    # Get EKS kubeconfig
│
├── .gitlab-ci.yml                       # CI/CD Pipeline
├── .pre-commit-config.yaml              # Pre-commit hooks
├── Makefile                             # Developer convenience
├── .gitignore
├── README.md
├── SECURITY.md
└── CONTRIBUTING.md
```

---

## ⚙️ Prerequisites

| Tool | Version | Purpose |
|---|---|---|
| [Terraform](https://www.terraform.io) | `>= 1.6.0` | IaC engine |
| [kubectl](https://kubernetes.io/docs/tasks/tools/) | `>= 1.29` | Kubernetes CLI |
| [Helm](https://helm.sh/docs/intro/install/) | `>= 3.13.0` | Package manager |
| [AWS CLI](https://aws.amazon.com/cli/) | `>= 2.x` | AWS access |
| [eksctl](https://eksctl.io/) | Latest | EKS utility |
| [k9s](https://k9scli.io/) | Latest | Cluster TUI |
| [pre-commit](https://pre-commit.com/) | Latest | Git hooks |
| [Trivy](https://aquasecurity.github.io/trivy/) | Latest | Image scanning |

### Install (macOS)

```bash
brew install terraform kubectl helm awscli eksctl k9s pre-commit trivy
```

---

## 🚀 Quick Start

### 1. Clone & Setup

```bash
git clone https://github.com/Cloud-Techno/enterprise-eks-platform.git
cd enterprise-eks-platform

pre-commit install
make check-tools
```

### 2. Bootstrap Backend

```bash
export AWS_PROFILE=dev-admin
./scripts/bootstrap.sh
```

### 3. Deploy Dev Cluster

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edit with your account IDs and settings

terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

### 4. Configure kubectl

```bash
./scripts/kubeconfig.sh dev eu-west-1
kubectl get nodes
kubectl get pods -A
```

### 5. Deploy Platform Add-ons

```bash
make deploy-addons ENV=dev
```

### 6. Deploy Sample App

```bash
helm upgrade --install sample-app helm/apps/sample-app \
  --namespace apps \
  --values helm/apps/sample-app/values-dev.yaml
```

---

## 📦 Terraform Modules

### `modules/vpc`
EKS-optimized VPC with proper subnet tagging for ALB and internal LB discovery.

```hcl
module "vpc" {
  source = "../../modules/vpc"

  cluster_name       = local.cluster_name
  vpc_cidr           = "10.0.0.0/16"
  availability_zones = ["eu-west-1a", "eu-west-1b", "eu-west-1c"]

  public_subnet_cidrs  = ["10.0.0.0/24", "10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24"]
  data_subnet_cidrs    = ["10.0.20.0/24", "10.0.21.0/24", "10.0.22.0/24"]

  tags = local.common_tags
}
```

### `modules/eks`
Full EKS cluster with managed node groups, IRSA, secrets encryption, and logging.

### `modules/iam`
IRSA-compatible IAM roles for ALB controller, Cluster Autoscaler, External DNS, and ESO.

### `modules/alb-controller`
AWS Load Balancer Controller via Helm with IRSA wiring.

### `modules/monitoring`
kube-prometheus-stack with pre-configured dashboards and alerting rules.

---

## ☸️ Kubernetes Structure

### Namespace Strategy

| Namespace | Purpose |
|---|---|
| `kube-system` | Core Kubernetes components |
| `monitoring` | Prometheus, Grafana, AlertManager |
| `logging` | Fluent Bit, log aggregation |
| `ingress-system` | ALB controller, cert-manager |
| `security` | Falco, OPA Gatekeeper |
| `apps` | Production application workloads |
| `apps-dev` | Development workloads |
| `argocd` | GitOps controller |

### RBAC Model

```
ClusterRoles:
├── platform-admin      → Full cluster access (platform team)
├── developer          → Read + deploy in apps/apps-dev
├── readonly           → Read-only across cluster
└── monitoring         → Prometheus scraping permissions

Bindings scoped to teams via Group membership (SSO integration)
```

---

## 🔄 CI/CD Pipeline

```
┌────────────┐  ┌────────────┐  ┌────────────┐  ┌────────────┐  ┌───────────┐
│  VALIDATE  │→ │  SECURITY  │→ │    PLAN    │→ │   BUILD    │→ │  DEPLOY   │
│            │  │            │  │            │  │            │  │           │
│ tf fmt     │  │ Checkov    │  │ tf plan    │  │ Docker     │  │ Auto: dev │
│ tf validate│  │ Trivy scan │  │ (all envs) │  │ Build+Push │  │ Man: prod │
│ k8s lint   │  │ tflint     │  │ Cost est.  │  │ Helm lint  │  │ Helm diff │
└────────────┘  └────────────┘  └────────────┘  └────────────┘  └───────────┘
```

---

## 🔒 Security Controls

| Control | Implementation |
|---|---|
| Secrets Encryption | AWS KMS envelope encryption for etcd |
| IRSA | Pod-level IAM using OIDC (no node IAM keys) |
| Network Policies | Calico/VPC CNI network policies per namespace |
| Image Scanning | Trivy in CI/CD + ECR scan on push |
| RBAC | Least-privilege per team/namespace |
| OPA Gatekeeper | Policy enforcement (no root, resource limits required) |
| Falco | Runtime threat detection |
| Audit Logs | EKS control plane → CloudWatch |
| Node Hardening | Bottlerocket OS option, IMDSv2 |

---

## 📊 Observability

| Layer | Tool | Data |
|---|---|---|
| Metrics | Prometheus + kube-prometheus-stack | All cluster + app metrics |
| Dashboards | Grafana | Pre-built + custom dashboards |
| Alerts | AlertManager → PagerDuty/Slack | SLO-based alerting |
| Logs | Fluent Bit → CloudWatch Logs | All container logs |
| Traces | AWS X-Ray (optional) | Distributed tracing |
| Uptime | Blackbox Exporter | Endpoint health checks |

---

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development workflow, branch naming, and PR checklist.

---

<div align="center">

**Built with ❤️ for enterprise Kubernetes platform engineering**

*Star ⭐ this repository if it helped your portfolio or interview prep*

</div>
