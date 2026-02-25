#!/usr/bin/env bash

set -euo pipefail

KIND_CLUSTER="devops-lab"

DOCKER_TOOLS=(
  jenkins gitlab sonarqube mlflow airflow
  grafana-prometheus minio mysql redis trivy bamboo
)

K8S_TOOLS=(
  argocd tekton kubeflow awx
)

############################################
# Helpers
############################################

log() { echo -e "\033[1;32m$1\033[0m"; }
warn() { echo -e "\033[1;33m$1\033[0m"; }
err() { echo -e "\033[1;31m$1\033[0m"; }

tool_exists() {
  command -v "$1" >/dev/null 2>&1
}

check_prereqs() {
  tool_exists docker || { err "Docker not installed"; exit 1; }
  tool_exists kubectl || warn "kubectl not found (K8s tools won't work)"
  tool_exists kind || warn "kind not found (K8s tools won't work)"
}

check_kind() {
  if ! tool_exists kind; then
    err "kind is not installed"
    exit 1
  fi

  if ! kind get clusters | grep -q "$KIND_CLUSTER"; then
    log "⚙️ Creating kind cluster: $KIND_CLUSTER"
    kind create cluster --config kind-config.yaml
  else
    log "✅ kind cluster exists"
  fi
}

is_docker_tool() {
  [[ " ${DOCKER_TOOLS[*]} " =~ " $1 " ]]
}

is_k8s_tool() {
  [[ " ${K8S_TOOLS[*]} " =~ " $1 " ]]
}

############################################
# Docker Actions
############################################

docker_up() {
  log "🚀 Starting Docker tool: $1"
  docker compose -f "$1/docker-compose.yml" up -d
}

docker_down() {
  log "🛑 Stopping Docker tool: $1"
  docker compose -f "$1/docker-compose.yml" down
}

docker_restart() {
  docker_down "$1"
  docker_up "$1"
}

docker_logs() {
  docker compose -f "$1/docker-compose.yml" logs -f
}

############################################
# Kubernetes Actions
############################################

k8s_up() {
  check_kind
  log "🚀 Deploying K8s tool: $1"
  kubectl apply -f "$1/install.yaml"
}

k8s_down() {
  log "🛑 Deleting K8s tool: $1"
  kubectl delete -f "$1/install.yaml" || true
}

############################################
# Port Forward Helpers
############################################

port_forward() {
  case $1 in
    argocd)
      kubectl port-forward svc/argocd-server -n argocd 8083:80
      ;;
    tekton)
      kubectl port-forward svc/tekton-dashboard -n tekton-pipelines 9097:9097
      ;;
    awx)
      kubectl port-forward svc/awx-service -n awx 8052:80
      ;;
    kubeflow)
      kubectl port-forward svc/istio-ingressgateway -n istio-system 8084:80
      ;;
    *)
      err "No port-forward rule for $1"
      ;;
  esac
}

############################################
# Status
############################################

status() {
  log "🐳 Docker Containers"
  docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

  if tool_exists kubectl; then
    log "☸️ Kubernetes Pods"
    kubectl get pods -A
  fi
}

############################################
# Bulk Operations
############################################

up_all_docker() {
  for t in "${DOCKER_TOOLS[@]}"; do
    docker_up "$t"
  done
}

down_all_docker() {
  for t in "${DOCKER_TOOLS[@]}"; do
    docker_down "$t"
  done
}

up_all_k8s() {
  check_kind
  for t in "${K8S_TOOLS[@]}"; do
    k8s_up "$t"
  done
}

down_all_k8s() {
  for t in "${K8S_TOOLS[@]}"; do
    k8s_down "$t"
  done
}

############################################
# ArgoCD Password Helper
############################################

argocd_password() {
  kubectl -n argocd get secret argocd-initial-admin-secret \
    -o jsonpath="{.data.password}" | base64 -d
  echo
}

############################################
# Kind Delete
############################################

kind_delete() {
  kind delete cluster --name "$KIND_CLUSTER"
}

############################################
# Main
############################################

check_prereqs

case "${1:-}" in

  up)
    is_docker_tool "$2" && docker_up "$2" && exit 0
    is_k8s_tool "$2" && k8s_up "$2" && exit 0
    err "Unknown tool: $2"
    ;;

  down)
    is_docker_tool "$2" && docker_down "$2" && exit 0
    is_k8s_tool "$2" && k8s_down "$2" && exit 0
    err "Unknown tool: $2"
    ;;

  restart)
    is_docker_tool "$2" && docker_restart "$2" && exit 0
    err "Restart supported only for Docker tools"
    ;;

  logs)
    is_docker_tool "$2" && docker_logs "$2" && exit 0
    err "Logs supported only for Docker tools"
    ;;

  port-forward)
    port_forward "$2"
    ;;

  up-all-docker)
    up_all_docker
    ;;

  down-all-docker)
    down_all_docker
    ;;

  up-all-k8s)
    up_all_k8s
    ;;

  down-all-k8s)
    down_all_k8s
    ;;

  status)
    status
    ;;

  argocd-pass)
    argocd_password
    ;;

  kind-delete)
    kind_delete
    ;;

  *)
    echo "📘 Usage:"
    echo "./cli.sh up jenkins"
    echo "./cli.sh down jenkins"
    echo "./cli.sh restart jenkins"
    echo "./cli.sh logs jenkins"
    echo "./cli.sh up argocd"
    echo "./cli.sh down argocd"
    echo "./cli.sh port-forward argocd"
    echo "./cli.sh argocd-pass"
    echo "./cli.sh status"
    echo "./cli.sh up-all-docker"
    echo "./cli.sh up-all-k8s"
    echo "./cli.sh kind-delete"
    ;;
esac