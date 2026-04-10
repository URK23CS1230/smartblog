# SmartBlog — Automated CI/CD Deployment using DevOps Tools

**Subject:** 24CS2018 – DevOps | **Faculty:** Dr. E. Bijolin Edwin | **Semester:** VII CSE (2025–2026 Odd)

---

## Project Overview

SmartBlog is a Python Flask blogging web application deployed end-to-end using a full DevOps pipeline on Azure cloud. Every phase of the DevOps lifecycle is covered: version control, containerization, infrastructure provisioning, configuration management, CI/CD automation, and cloud deployment.

---

## Tools and Technologies

| Tool | Purpose |
|---|---|
| Git / GitHub | Version control and collaboration |
| GitHub Actions | CI/CD pipeline automation |
| Docker | Application containerization |
| Azure Container Registry (ACR) | Docker image storage |
| Kubernetes / AKS | Container orchestration on Azure |
| Terraform | Infrastructure as Code |
| Ansible | Configuration management and deployment |
| Python / Flask | Web application framework |

---

## Project Structure

```
smartblog/
├── app/
│   ├── app.py              # Flask application
│   ├── requirements.txt    # Python dependencies
│   ├── test_app.py         # Automated tests (pytest)
│   └── templates/          # HTML templates
│       ├── base.html
│       ├── index.html
│       ├── post.html
│       └── new_post.html
├── .github/
│   └── workflows/
│       └── ci-cd.yml       # GitHub Actions pipeline
├── k8s/
│   ├── deployment.yaml     # Kubernetes Deployment (2 replicas)
│   └── service.yaml        # Kubernetes LoadBalancer Service
├── terraform/
│   └── main.tf             # Azure infra: RG + ACR + AKS
├── ansible/
│   ├── deploy.yml          # Deploy K8s manifests via Ansible
│   └── destroy.yml         # Cleanup playbook
├── Dockerfile              # Multi-stage Docker build
├── .gitignore
└── README.md
```

---

## Phase 1: Source Code and Version Control

```bash
# Clone / initialize repository
git init
git remote add origin https://github.com/<your-username>/smartblog.git

# Create feature branch for development
git checkout -b feature/flask-app

# After adding files:
git add .
git commit -m "feat: initial Flask SmartBlog app with templates and tests"
git push origin feature/flask-app

# Open a Pull Request on GitHub, review, then merge to main
```

**Key branching strategy:**
- `main` — production-ready code (protected branch)
- `feature/*` — new features developed here, merged via Pull Request

---

## Phase 2: Containerization

```bash
# Build Docker image locally
docker build -t smartblog:local .

# Run locally and test
docker run -p 5000:5000 smartblog:local
# Visit http://localhost:5000

# (After Terraform provisions ACR — see Phase 3)
# Tag and push to ACR
docker tag smartblog:local <acr-login-server>/smartblog:v1.0
docker push <acr-login-server>/smartblog:v1.0
```

---

## Phase 3: Infrastructure Provisioning (Terraform)

```bash
cd terraform/

# Initialize Terraform providers
terraform init

# Preview the resources to be created
terraform plan

# Create Azure resources (Resource Group + ACR + AKS)
terraform apply

# Save the outputs — copy ACR_LOGIN_SERVER to GitHub Secrets
terraform output acr_login_server
terraform output -raw acr_admin_username
terraform output -raw acr_admin_password
```

**Resources created:**
- `smartblog-rg` — Azure Resource Group
- `smartblogacr` — Azure Container Registry
- `smartblog-aks` — Azure Kubernetes Service (1 node, Standard_B2s)
- IAM role assignment (AKS pulls images from ACR automatically)

---

## Phase 4: Configuration Management (Ansible)

```bash
# Configure kubectl to connect to AKS (Ansible does this automatically, or run manually)
az aks get-credentials --resource-group smartblog-rg --name smartblog-aks

# Run Ansible playbook to deploy to Kubernetes
ansible-playbook ansible/deploy.yml

# The playbook will output the public IP when done:
# "SmartBlog is live at: http://<EXTERNAL-IP>"
```

---

## Phase 5: CI/CD Pipeline (GitHub Actions)

The pipeline triggers automatically on every push to `main`.

**Pipeline stages:**
1. **Test** — Install dependencies, run pytest (4 automated tests)
2. **Build & Push** — Build Docker image, push to ACR (only on `main`)
3. **Deploy** — Configure kubectl, apply K8s manifests, verify rollout

**GitHub Secrets required** (Settings → Secrets → Actions):

| Secret Name | Description |
|---|---|
| `ACR_LOGIN_SERVER` | e.g. `smartblogacr.azurecr.io` |
| `ACR_USERNAME` | From `terraform output acr_admin_username` |
| `ACR_PASSWORD` | From `terraform output acr_admin_password` |
| `AZURE_CREDENTIALS` | JSON from `az ad sp create-for-rbac` |

**Create Azure credentials secret:**
```bash
az ad sp create-for-rbac \
  --name "smartblog-github-actions" \
  --role contributor \
  --scopes /subscriptions/<SUBSCRIPTION_ID>/resourceGroups/smartblog-rg \
  --sdk-auth
```
Copy the JSON output as the `AZURE_CREDENTIALS` secret.

---

## Phase 6: Deployment and Validation

```bash
# Verify pods are running
kubectl get pods -l app=smartblog

# Expected output:
# NAME                                    READY   STATUS    RESTARTS   AGE
# smartblog-deployment-xxxxxxxxx-xxxxx    1/1     Running   0          2m
# smartblog-deployment-xxxxxxxxx-xxxxx    1/1     Running   0          2m

# Get the public IP of the LoadBalancer
kubectl get svc smartblog-service

# Expected output shows EXTERNAL-IP once provisioned (~2 min)
# NAME                TYPE           CLUSTER-IP    EXTERNAL-IP      PORT(S)
# smartblog-service   LoadBalancer   10.0.x.x      <EXTERNAL-IP>    80:xxxxx/TCP

# Access the application
curl http://<EXTERNAL-IP>/health
# Returns: {"app": "SmartBlog", "status": "ok"}
```

---

## Phase 7: Documentation and Cleanup

After evaluation, destroy all Azure resources to avoid charges:

```bash
# Remove Kubernetes resources
ansible-playbook ansible/destroy.yml

# Destroy Azure infrastructure
cd terraform/
terraform destroy
```

---

## Running Tests Locally

```bash
cd app/
pip install -r requirements.txt
pytest test_app.py -v
```

---

## Evaluation Summary

| Metric | Marks | Approach |
|---|---|---|
| Version Control & Collaboration | 8 | Branching, PRs, meaningful commits |
| CI/CD Pipeline | 7 | Full GitHub Actions: test → build → deploy |
| Containerization & Deployment | 8 | Docker multi-stage + Kubernetes 2-replica |
| Infrastructure as Code | 7 | Terraform: RG + ACR + AKS automated |
| Documentation & Demo | 10 | This README + live demo walkthrough |
| **Total** | **40** | |

---

*SmartBlog — Built for 24CS2018 DevOps | Semester VII CSE 2025–2026*
