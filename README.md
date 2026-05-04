# 🌱 Smart Agriculture Platform — Infrastructure (C4)
 
> Terraform-managed AWS infrastructure and Kubernetes cluster for the Smart Agriculture Platform (Group C, Sub-group C4 — Platform, Security & Integration)
 
---
 
## 📋 Overview
 
This repository contains the **Infrastructure as Code (IaC)** for the Smart Agriculture Platform. It provisions the entire AWS cloud infrastructure using Terraform and sets up a production-grade Kubernetes (K3s) cluster for deploying all platform services.
 
This infrastructure serves as the backbone for all four sub-groups:
 
| Sub-group | What They Deploy Here |
|---|---|
| C1 — Device & Edge | MQTT broker, Node-RED flows |
| C2 — Data & Intelligence | FastAPI ML services, Kafka, PostgreSQL |
| C3 — System Eng & Interaction | Next.js backend, Flutter API |
| C4 — Platform, Security & Integration | Kong, Keycloak, Prometheus, Grafana, Argo CD |
 
---
 
## 🏗️ Architecture
 
```
Internet
    │
    ▼
┌─────────────────── AWS (us-east-1) ────────────────────────┐
│                                                             │
│  ┌──────────── VPC: 10.0.0.0/16 ───────────────────────┐  │
│  │                                                       │  │
│  │  Public Subnet (10.0.1.0/24 & 10.0.3.0/24)          │  │
│  │  ┌─────────────┐    ┌──────────────────────────┐     │  │
│  │  │   Bastion   │    │      Load Balancer        │     │  │
│  │  │100.55.82.199│    │  (smart-agriculture-lb)  │     │  │
│  │  │  (t3.micro) │    │   Ports: 80, 443          │     │  │
│  │  └──────┬──────┘    └────────────┬─────────────┘     │  │
│  │         │ SSH                    │ Traffic            │  │
│  │  ┌──────▼──── Private Subnet (10.0.2.0/24) ───────┐  │  │
│  │  │                                                  │  │  │
│  │  │  ┌─────────────────┐  ┌──────────┐ ┌─────────┐ │  │  │
│  │  │  │  Control Plane  │  │ Worker 1 │ │Worker 2 │ │  │  │
│  │  │  │  10.0.2.47      │  │10.0.2.52 │ │10.0.2.66│ │  │  │
│  │  │  │ c7i-flex.large  │  │c7i-flex  │ │c7i-flex │ │  │  │
│  │  │  │  K3s Master     │  │K3s Agent │ │K3s Agent│ │  │  │
│  │  │  └─────────────────┘  └──────────┘ └─────────┘ │  │  │
│  │  └──────────────────────────────────────────────────┘  │  │
│  │                                                         │  │
│  │  NAT Gateway (outbound internet for private subnet)     │  │
│  └─────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
```
 
---
 
## 📦 What Terraform Provisions
 
| Resource | Details |
|---|---|
| VPC | `10.0.0.0/16` with DNS hostnames enabled |
| Public Subnet 1 | `10.0.1.0/24` — us-east-1a |
| Public Subnet 2 | `10.0.3.0/24` — us-east-1b (required for Load Balancer) |
| Private Subnet | `10.0.2.0/24` — us-east-1a |
| Internet Gateway | Public internet access |
| NAT Gateway | Outbound internet for private subnet |
| Route Tables | Public and private routing rules |
| Security Group — Bastion | SSH from authorized IP only |
| Security Group — K8s | Internal VPC traffic + Kubernetes API port 6443 |
| Security Group — LB | HTTP (80) and HTTPS (443) from internet |
| EC2 — Bastion | t3.micro (1GB RAM), public subnet |
| EC2 — Control Plane | c7i-flex.large (4GB RAM), private subnet |
| EC2 — Worker 1 | c7i-flex.large (4GB RAM), private subnet |
| EC2 — Worker 2 | c7i-flex.large (4GB RAM), private subnet |
| Application Load Balancer | Spans both public subnets |
 
**Total: 18 AWS resources**
 
---
 
## 🖥️ Instance Specifications
 
| Node | Instance Type | vCPUs | RAM | Role |
|---|---|---|---|---|
| Bastion | t3.micro | 2 | 1GB | SSH jump host |
| Control Plane | c7i-flex.large | 2 | 4GB | K3s master |
| Worker 1 | c7i-flex.large | 2 | 4GB | K3s agent — Kong, Keycloak, Vault |
| Worker 2 | c7i-flex.large | 2 | 4GB | K3s agent — Prometheus, Grafana, ELK |
 
> c7i-flex.large was chosen for 4GB RAM to support Kafka and other memory-intensive services while staying within the 8 vCPU account limit.
 
---
 
## 🔧 Prerequisites
 
Before you begin, make sure you have:
 
- An AWS account with IAM user access keys
- macOS / Linux terminal
- The following tools installed:
```bash
# Install Homebrew (macOS)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
 
# Install Terraform
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
 
# Install AWS CLI
brew install awscli
```
 
---
 
## ⚙️ Setup & Configuration
 
### 1. Clone the Repository
 
```bash
git clone https://github.com/AgriSenseNet/C4-terraform-deployment.git
cd C4-terraform-deployment
```
 
### 2. Configure AWS Credentials
 
```bash
aws configure
# Enter your Access Key ID, Secret Access Key, region (us-east-1), output (json)
```
 
Verify connection:
 
```bash
aws sts get-caller-identity
```
 
### 3. Add Your EC2 Key Pair
 
Make sure your `C4-KeyPair.pem` is in `~/.ssh/` and has correct permissions:
 
```bash
chmod 400 ~/.ssh/C4-KeyPair.pem
```
 
### 4. Configure Variables
 
Edit `terraform.tfvars` with your values:
 
```hcl
aws_region    = "us-east-1"
key_pair_name = "C4-KeyPair"
your_ip       = "YOUR.PUBLIC.IP.HERE/32"  # Find at https://whatismyip.com
```
 
> ⚠️ Never commit `terraform.tfvars` to GitHub — it contains your IP address.
 
---
 
## 🚀 Deploying the Infrastructure
 
```bash
# Step 1 — Initialise Terraform (download AWS provider)
terraform init
 
# Step 2 — Preview what will be created
terraform plan
 
# Step 3 — Build everything on AWS
terraform apply
```
 
Type `yes` when prompted. Deployment takes approximately **3–5 minutes**.
 
After completion you will see:
 
```
Outputs:
bastion_public_ip        = "100.55.82.199"
control_plane_private_ip = "10.0.2.47"
worker_1_private_ip      = "10.0.2.52"
worker_2_private_ip      = "10.0.2.66"
load_balancer_dns        = "smart-agriculture-lb-xxxx.us-east-1.elb.amazonaws.com"
```
 
---
 
## ☸️ Kubernetes Cluster Setup
 
After Terraform completes, set up the K3s Kubernetes cluster manually.
 
### 1. SSH into Bastion
 
```bash
ssh -i ~/.ssh/C4-KeyPair.pem ec2-user@100.55.82.199
```
 
### 2. SSH into Control Plane from Bastion
 
```bash
ssh -i ~/.ssh/C4-KeyPair.pem ec2-user@10.0.2.47
```
 
### 3. Install K3s on Control Plane
 
```bash
curl -sfL https://get.k3s.io | \
  INSTALL_K3S_SKIP_SELINUX_RPM=true \
  INSTALL_K3S_VERSION="v1.28.8+k3s1" \
  INSTALL_K3S_EXEC="server --disable traefik --disable metrics-server" \
  sh -
```
 
### 4. Verify K3s is Running
 
```bash
sudo systemctl status k3s
```
 
You should see `Active: active (running)`.
 
### 5. Get the Node Token
 
```bash
sudo cat /var/lib/rancher/k3s/server/node-token
```
 
### 6. Join Worker Nodes
 
SSH into each worker node from the Bastion and run:
 
```bash
curl -sfL https://get.k3s.io | \
  INSTALL_K3S_SKIP_SELINUX_RPM=true \
  INSTALL_K3S_VERSION="v1.28.8+k3s1" \
  K3S_URL="https://10.0.2.47:6443" \
  K3S_TOKEN="<node_token_from_step_5>" \
  sh -
```
 
Repeat for both `10.0.2.52` (Worker 1) and `10.0.2.66` (Worker 2).
 
### 7. Verify Cluster
 
Back on the Control Plane:
 
```bash
sudo /usr/local/bin/k3s kubectl get nodes
```
 
Expected output:
 
```
NAME                        STATUS   ROLES                  AGE     VERSION
ip-10-0-2-47.ec2.internal   Ready    control-plane,master   5m26s   v1.28.8+k3s1
ip-10-0-2-52.ec2.internal   Ready    <none>                 2m7s    v1.28.8+k3s1
ip-10-0-2-66.ec2.internal   Ready    <none>                 72s     v1.28.8+k3s1
```
 
---
 
## 📁 Repository Structure
 
```
C4-terraform-deployment/
│
├── main.tf            # All AWS resources (VPC, subnets, EC2, LB, security groups)
├── variables.tf       # Variable declarations
├── outputs.tf         # Output values after deployment
├── terraform.tfvars   # Your variable values (DO NOT commit this)
├── .gitignore         # Excludes sensitive files
└── README.md          # This file
```
 
---
 
## 🔒 Security Notes
 
- The Bastion host is the **only** entry point from the internet via SSH
- Kubernetes nodes are in a **private subnet** — not directly accessible from internet
- SSH access to Bastion is restricted to **your IP address only**
- All inter-service traffic stays within the VPC private network
- NAT Gateway allows **outbound-only** internet access for private subnet
---
 
## 💰 Cost Warning
 
These resources incur AWS charges while running:
 
| Resource | Approx Cost |
|---|---|
| 1x t3.micro (Bastion) | ~$0.0104/hr |
| 3x c7i-flex.large (K8s nodes) | ~$0.0848/hr each |
| NAT Gateway | ~$0.045/hr + data |
| Application Load Balancer | ~$0.008/hr |
 
**Destroy when not in use to avoid charges:**
 
```bash
terraform destroy
```
 
---
 
## 🧹 Teardown
 
To delete all AWS resources created by Terraform:
 
```bash
terraform destroy
```
 
Type `yes` when prompted. All 18 resources will be deleted cleanly.
 
---
 
