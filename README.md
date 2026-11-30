LINK : https://zero-trust-student-portal.onrender.com/docs


-> https://dashboard.render.com/[ Render Dashboard ]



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


## client Notes ##
1. Zero-Trust Student Training & WhatsApp Notification Portal is a high-security online enrollment system designed to register students for courses and automatically send them WhatsApp updates, while keeping their personal data completely safe from hackers.

Think of it like a high-security bank vault built for a college or training institute:

Locked Rooms Inside the Building (Zero-Trust Security): Normally, if a thief breaks through the front door of a building, they can walk into every office. In this project, every part of the system (the public registration page, the message sender, and the student database) is locked in its own separate room. Even if a hacker breaks into the front registration page, they are blocked from reaching the room where student phone numbers and records are stored.

Strict ID Checks for Every Message: Whenever the system receives a student registration or a WhatsApp update, it checks a digital ID badge and a tamper-proof seal. Fake or unauthorized messages are automatically rejected at the door.

Automatic 24/7 Security Guard: Every time an update is made to the project, an automated security scanner inspects the entire system for accidental password leaks or weak locks before allowing the update to go live.

In short, it shows how to build a real-world student portal and WhatsApp notification service that protects sensitive personal information at every single step, rather than trusting anything by default.


2. A client—such as a college, coaching institute, EdTech company, or training academy—can use this system as a ready-made, high-security backbone for registering students and sending automated WhatsApp updates.

Here is how a client uses it in practice:

Plug It Into Their Existing Website or App: Instead of building a student registration backend from scratch, the client connects their existing sign-up form or mobile app directly to your system's registration doorway (/api/v1/enroll).

Automate Student Onboarding on WhatsApp: The moment a student submits their details and course choice, the system securely saves the record and queues an instant WhatsApp confirmation, fee receipt, or class schedule link—eliminating manual follow-ups by administrative staff.

Host Safely on Their Own Cloud Account: Because the infrastructure is already written as reusable blueprints (Terraform and Kubernetes), the client's IT team can launch the entire private network and database on their own AWS or Google Cloud account in minutes rather than weeks.

Meet Strict Data Privacy & Compliance Standards: Organizations handling student phone numbers and personal records can deploy this architecture to prove to auditors or regulators that student data is isolated in a locked database and protected against unauthorized access.

In short, a client adopts this project as a secure, plug-and-play student enrollment and WhatsApp notification engine that saves months of engineering work while protecting their students' personal data from day one.

