# 🚀 DevOps Lab (Hybrid Docker + Kubernetes)

Modular DevOps / MLOps lab environment.

Each tool runs independently.
You can deploy single or multiple tools as needed.

Structure:
```
devops-lab/
├── cli.sh
├── kind-config.yaml
├── README.md
├── jenkins/
├── gitlab/
├── sonarqube/
├── mlflow/
├── airflow/
├── grafana-prometheus/
├── minio/
├── mysql/
├── redis/
├── trivy/
├── bamboo/
├── argocd/
├── tekton/
├── kubeflow/
└── awx/
```
---

# 📦 Prerequisites

## Required (All Systems)

- Docker (latest)
- Docker Compose (v2)
- kubectl
- kind
- Bash shell (Linux/macOS/WSL on Windows)

Verify installation:

docker --version  
docker compose version  
kubectl version --client  
kind version  

---

# 💻 Recommended System Specs

Mac Mini (16GB RAM) → Recommended for Kubernetes tools  
Windows (8GB RAM) → Recommended for lightweight Docker tools only  

Minimum RAM:
- Basic Docker tool: 2GB free
- GitLab: 4GB
- SonarQube: 3GB
- Kubeflow: 8GB+ recommended
- AWX: 4GB+

---

# ⚙️ CLI Usage

All tools are managed using:

./cli.sh

---

## 🐳 Docker-Based Tools

Start:

./cli.sh up jenkins  
./cli.sh up gitlab  
./cli.sh up sonarqube  
./cli.sh up mlflow  
./cli.sh up airflow  
./cli.sh up grafana-prometheus  
./cli.sh up minio  
./cli.sh up mysql  
./cli.sh up redis  
./cli.sh up trivy  
./cli.sh up bamboo  

Stop:

./cli.sh down jenkins  

---

## ☸️ Kubernetes-Based Tools

When running a K8s tool:
- If kind cluster does not exist → it will be auto-created
- Uses kind-config.yaml

Start:

./cli.sh up argocd  
./cli.sh up tekton  
./cli.sh up kubeflow  
./cli.sh up awx  

Stop:

./cli.sh down argocd  

Delete cluster:

./cli.sh kind-delete  

---

# 🌐 Default URLs & Credentials

## 🐳 Docker Tools

| Tool | URL | Username | Password | Notes |
|------|------|----------|----------|-------|
| Jenkins | http://localhost:8080 | admin | Check container logs | Initial password in logs |
| GitLab | http://localhost:8081 | root | Set on first login | Heavy RAM usage |
| SonarQube | http://localhost:9000 | admin | admin | Change after login |
| MLflow | http://localhost:5001 | - | - | No auth by default |
| Airflow | http://localhost:8082 | admin | admin | Basic auth enabled |
| Grafana | http://localhost:3000 | admin | admin | Add Prometheus datasource |
| Prometheus | http://localhost:9090 | - | - | Metrics only |
| MinIO | http://localhost:9001 | admin | admin123 | S3 compatible |
| MySQL | localhost:3306 | root | root | Local DB |
| Redis | localhost:6379 | - | - | No password default |
| Trivy | CLI Tool | - | - | Use docker exec |
| Bamboo | http://localhost:8085 | - | License Required | Needs key |

---

## ☸️ Kubernetes Tools

| Tool | URL | Username | Password | Notes |
|------|------|----------|----------|-------|
| ArgoCD | http://localhost:8083 | admin | Get via kubectl | Port-forward required |
| Tekton Dashboard | http://localhost:9097 | - | - | Port-forward required |
| AWX | http://localhost:8052 | admin | Set during install | Operator-based |
| Kubeflow | http://localhost:8084 | user@example.com | 12341234 | Default Dex login (lab) |

### 📋 Commands to Access

#### ArgoCD
```bash
kubectl port-forward svc/argocd-server -n argocd 8083:80
```

#### Get ArgoCD password
```bash
kubectl -n argocd get secret argocd-initial-admin-secret \
-o jsonpath="{.data.password}" | base64 -d
```

#### Tekton
```bash
kubectl port-forward svc/tekton-dashboard -n tekton-pipelines 9097:9097
```

#### AWX
```bash
kubectl port-forward svc/awx-service -n awx 8052:80
```

#### Kubeflow
```bash
kubectl port-forward svc/istio-ingressgateway -n istio-system 8084:80
```
---

# 🗂 Data Persistence

Each tool has its own:

tool-name/volumes/

Data survives:
- container restart
- docker compose down/up

Delete volumes manually if clean reset required.

---

# 🔐 Security Note

This lab uses default credentials.
DO NOT expose to public network.

For secure setup:
- Use .env files
- Add reverse proxy
- Enable authentication
- Configure TLS

---

# 🧹 Full Cleanup

Stop Docker tool
```bash
./cli.sh down toolname  
```
Delete kind cluster
```bash
./cli.sh kind-delete  
```
Remove volumes manually if required.

---

# 📌 Important Notes

- Bamboo requires license key.
- Kubeflow requires significant RAM.
- AWX requires operator-based deployment.
- Tekton dashboard must be installed separately if not included in manifest.

---

# 🎯 Purpose

This lab is ideal for:

- DevOps practice
- MLOps experiments
- CI/CD testing
- GitOps learning
- Kubernetes operator testing
- Interview preparation
- Demo environment creation

---

Happy Building 🚀