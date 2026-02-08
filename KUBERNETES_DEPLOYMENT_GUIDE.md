# Todo Chatbot - Local Kubernetes Deployment Guide

This guide provides instructions for deploying the Todo Chatbot application on a local Kubernetes cluster using Minikube, Helm Charts, and AI-assisted tools.

## Prerequisites

### Required Tools
- Docker Desktop (with Docker AI Agent - Gordon)
- Minikube
- Helm
- kubectl
- kubectl-ai (optional - for AI-assisted Kubernetes operations)
- Kagent (optional - for advanced AI-assisted Kubernetes operations)

### Installation Commands
```bash
# Install kubectl (if not already installed)
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/windows/amd64/kubectl.exe"

# Install Helm (if not already installed)
choco install kubernetes-helm

# Install kubectl-ai plugin (optional)
kubectl krew install ai

# Install Kagent (optional)
# Follow installation instructions from the Kagent project
```

## Step 1: Enable Docker AI Agent (Gordon)

Docker AI Agent (Gordon) provides AI-assisted Docker operations. To enable and use Gordon:

```bash
# Check Gordon's capabilities
docker ai "What can you do?"

# Example of AI-assisted Docker operations
docker ai "Create a multi-stage Dockerfile for a Next.js application"
docker ai "Optimize this Dockerfile for smaller image size"
```

## Step 2: Configure Minikube Environment

### Start Minikube with Docker Driver
```bash
# Ensure Docker Desktop is running first
minikube start --driver=docker --memory=4096mb --cpus=2
minikube addons enable ingress
```

### Set Docker Environment to Use Minikube's Daemon
```bash
# Configure Docker to use Minikube's Docker daemon
@FOR /f "tokens=*" %i IN ('minikube docker-env') DO @%i
```

## Step 3: AI-Assisted Docker Operations with Gordon

Build Docker images using AI assistance:

```bash
# Use Gordon to help optimize Docker builds
docker ai "Build the frontend image from Dockerfile.frontend with tag todo-frontend:latest"
docker build -f Dockerfile.frontend -t todo-frontend:latest .

docker ai "Build the backend image from Dockerfile.backend with tag todo-backend:latest"
docker build -f Dockerfile.backend -t todo-backend:latest .
```

## Step 4: AI-Assisted Kubernetes Operations

### Using kubectl-ai (if installed)
```bash
# Get AI-assisted help with kubectl commands
kubectl ai "Show me all pods in the default namespace"
kubectl ai "Create a deployment for my todo-frontend image"
kubectl ai "Scale the frontend deployment to 3 replicas"
```

### Using Kagent (if installed)
```bash
# Advanced AI-assisted Kubernetes operations
kagent "Analyze the current cluster state and suggest optimizations"
kagent "Generate a security policy for the todo application"
```

## Step 5: Deploy Using Enhanced Helm Charts

### Add PostgreSQL Repository
```bash
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update
```

### Install PostgreSQL
```bash
helm upgrade --install postgresql bitnami/postgresql \
  --set auth.username=todo_user \
  --set auth.password=todo_password \
  --set auth.database=todo_db \
  --set primary.persistence.enabled=true \
  --set primary.persistence.size=1Gi
```

### Deploy Todo Application
```bash
helm upgrade --install todo-app ./helm/todo-app \
  --set frontend.image.tag=latest \
  --set backend.image.tag=latest
```

## Step 6: Verify Deployment

```bash
# Wait for all pods to be ready
kubectl wait --for=condition=ready pod -l app=frontend --timeout=300s
kubectl wait --for=condition=ready pod -l app=backend --timeout=300s
kubectl wait --for=condition=ready pod -l app=postgres --timeout=300s

# Check deployment status
kubectl get pods,svc,ingress

# Access the application
minikube service todo-app-frontend --url
```

## Alternative: Automated Deployment Script

The project includes automated deployment scripts that can be enhanced with AI tools:

### Linux/macOS
```bash
./deploy.sh
```

### Windows
```powershell
.\deploy.ps1
```

## AI-Enhanced Monitoring and Troubleshooting

### Using kubectl-ai for diagnostics
```bash
kubectl ai "Why is my pod not starting?"
kubectl ai "Show me logs from the backend pod"
kubectl ai "What resources is the frontend consuming?"
```

### Using Gordon for container troubleshooting
```bash
docker ai "Analyze the logs from todo-backend container"
docker ai "Suggest improvements to container resource usage"
```

## Cleanup

To remove the deployment:
```bash
helm uninstall todo-app
helm uninstall postgresql
minikube stop
```

## Best Practices for AI-Assisted Development

1. **Always verify AI-generated commands** before executing them in production
2. **Use AI tools for optimization suggestions** but validate the results
3. **Combine AI assistance with traditional tools** for comprehensive coverage
4. **Document AI-generated configurations** for reproducibility
5. **Monitor AI-recommended changes** for security and performance implications

## Troubleshooting

### If Docker AI Agent (Gordon) is Unavailable
- Use standard Docker CLI commands instead
- Generate docker run commands manually
- Refer to the Docker documentation for best practices

### If kubectl-ai or Kagent are Unavailable
- Use standard kubectl commands instead
- Leverage kubectl explain and kubectl get for information
- Use Helm documentation for chart customization

### Common Issues
- Ensure Docker Desktop is running before starting Minikube
- Verify sufficient system resources (at least 4GB RAM)
- Check network connectivity for pulling images
- Validate configuration values in values.yaml