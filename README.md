# Zero-Trust Multi-Tenant Cloud Architecture: Student Training & WhatsApp Notification Portal

A cloud-native, security-first microservice architecture designed to simulate a student course-enrollment portal with automated WhatsApp webhook notifications. Built with **Infrastructure-as-Code (Terraform)**, **hardened Docker containers**, **Kubernetes NetworkPolicies**, and an automated **DevSecOps CI/CD pipeline**.

---

## 🎯 Project Motivation & Domain Context
Modern EdTech and SaaS platforms-such as college training portals and automated WhatsApp Business notification hubs-handle sensitive student Personally Identifiable Information (PII) alongside external third-party API webhooks. 

This project demonstrates how to engineer such a platform using **Zero-Trust network principles**, ensuring that even if an external-facing API container is compromised, lateral movement to internal databases or unauthorized egress traffic is strictly blocked at both the cloud infrastructure (VPC) and container orchestration (Kubernetes) layers.

---

## 🏗️ System Architecture

```text
[ Public Internet ]
        │
        ▼ (HTTPS / TLS 1.3 + Rate Limiting)
┌───────────────────────────────────────────────────────────┐
│ AWS / GCP Virtual Private Cloud (VPC)                     │
│                                                           │
│  ┌─────────────────────────────────────────────────────┐  │
│  │ Public Subnet                                       │  │
│  │  └─► API Gateway / Ingress Load Balancer            │  │
│  └──────────────────────────┬──────────────────────────┘  │
│                             │ (Port 8080 Only)            │
│  ┌──────────────────────────▼──────────────────────────┐  │
│  │ Private Subnet (Kubernetes Cluster)                 │  │
│  │                                                     │  │
│  │  ┌───────────────────────┐   ┌───────────────────┐  │  │
│  │  │ Enrollment API Pod    │──►│ WhatsApp Webhook  │  │  │
│  │  │ (Non-Root FastAPI)    │   │ Worker Pod        │  │  │
│  │  └───────────┬───────────┘   └─────────┬─────────┘  │  │
│  │              │ (Port 5432 Only)        │ (Egress)   │  │
│  └──────────────┼─────────────────────────┼────────────┘  │
│                 │                         ▼               │
│  ┌──────────────▼──────────────┐   [ Meta Cloud API ]     │
│  │ Isolated Data Subnet        │                          │
│  │  └─► PostgreSQL Database    │                          │
│  └─────────────────────────────┘                          │
└───────────────────────────────────────────────────────────┘
Core Security & Networking Controls
Network Segmentation: Multi-tier VPC design separating public ingress, private compute workloads, and an isolated database subnet with zero direct internet access.

Micro-Segmentation (Zero-Trust): Kubernetes NetworkPolicy manifests enforcing default-deny ingress/egress rules, permitting traffic strictly between explicitly labeled pods.

Container Hardening: Multi-stage Dockerfile running on a minimal distroless/slim base image as a non-root user (UID 1001) with a read-only root filesystem.

DevSecOps Automation: GitHub Actions CI pipeline integrated with Trivy (CVE vulnerability scanning) and Gitleaks (hardcoded secret detection) blocking insecure builds.

API & Webhook Security: HMAC-SHA256 payload signature verification for simulated WhatsApp webhook events and JWT-based authentication for student enrollment endpoints.

🛠️ Tech Stack
Backend Microservice: Python (FastAPI) / Node.js

Database: PostgreSQL

Infrastructure-as-Code: Terraform (AWS VPC / GCP VPC)

Containerization & Orchestration: Docker, Kubernetes (Minikube / kind / EKS)

DevSecOps & CI/CD: GitHub Actions, Trivy, Gitleaks

Observability: Prometheus & Grafana (or CloudWatch/Cloud Logging)

📂 Repository Structure

zero-trust-student-portal/
├── .github/
│   └── workflows/
│       └── devsecops-pipeline.yml   # Automated secret scanning, CVE checks, and build tests
├── app/
│   ├── src/
│   │   ├── main.py                  # FastAPI student enrollment & webhook endpoints
│   │   ├── security.py              # JWT verification & HMAC webhook signature validation
│   │   └── models.py                # Database schemas
│   ├── Dockerfile                   # Hardened multi-stage, non-root container build
│   └── requirements.txt
├── k8s/
│   ├── namespace.yaml               # Isolated Kubernetes namespace
│   ├── api-deployment.yaml          # Deployment with securityContext (non-root, drop capabilities)
│   ├── db-statefulset.yaml          # PostgreSQL deployment
│   └── network-policies.yaml        # Zero-Trust default-deny & explicit allow rules
├── terraform/
│   ├── main.tf                      # VPC, public/private/isolated subnets, NAT Gateway
│   ├── security_groups.tf           # Stateful firewall rules restricting port access
│   └── variables.tf                 # Configurable CIDR blocks and environment variables
└── README.md

🚀 Getting Started
Prerequisites
Docker & kubectl

Local Kubernetes cluster (Minikube or kind) with a CNI plugin supporting NetworkPolicies (e.g., Calico)

Terraform CLI (v1.5+)

1. Validate Infrastructure-as-Code (Terraform)
Bash
cd terraform
terraform init
terraform fmt -check
terraform validate
terraform plan
2. Build & Scan the Hardened Container
Bash
cd ../app
docker build -t student-portal-api:v1 .

# Run local vulnerability scan using Trivy
trivy image --severity HIGH,CRITICAL student-portal-api:v1
3. Deploy to Kubernetes with Zero-Trust NetworkPolicies
Bash
# Start local cluster with Calico CNI for NetworkPolicy enforcement
minikube start --cni=calico

# Apply namespace, workloads, and zero-trust network rules
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/db-statefulset.yaml
kubectl apply -f k8s/api-deployment.yaml
kubectl apply -f k8s/network-policies.yaml

# Verify pods and network policies
kubectl get pods -n student-portal
kubectl get networkpolicies -n student-portal
🧪 Security Verification & Testing
Test Default-Deny Pod Isolation:
Spin up a temporary unauthorized pod inside the cluster and verify it cannot reach the PostgreSQL database on port 5432:

Bash
kubectl run unauthorized-pod --rm -it --image=alpine -n student-portal -- nc -zv postgres-service 5432
# Expected Result: Connection timed out (Blocked by NetworkPolicy)
Test Non-Root Container Execution:

Bash
kubectl exec -it deploy/student-portal-api -n student-portal -- whoami
# Expected Result: appuser (non-root)
Test Webhook Signature Validation:
Send a POST request to /api/v1/webhooks/whatsapp with an invalid X-Hub-Signature-256 header and verify the API rejects it with 401 Unauthorized.

📈 Future Enhancements
Implement mutual TLS (mTLS) between microservices using a service mesh (Istio or Linkerd).

Integrate HashiCorp Vault or AWS Secrets Manager for dynamic database credential rotation.

Add automated Intrusion Detection (Falco) to alert on unexpected container runtime syscalls.


*Verification:* Make sure the filename in VS Code is spelled **`README.md`** (not `read.me`) and press **`Ctrl + S`** so the white dot on the tab disappears.

Reply **"done"** once it is saved, and I will give you Step 3 (the 4 files for your `app` folder).
