# Quick Start Guide

Follow these steps to get your Todo application running on Kubernetes locally:

## Step 1: Install Prerequisites

### On Windows:

1. **Install Chocolatey** (Windows Package Manager)
   Open PowerShell as Administrator and run:
   ```powershell
   Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
   ```

2. **Install Docker Desktop**
   Download from: https://www.docker.com/products/docker-desktop
   Make sure Docker Desktop is running after installation.

3. **Install Minikube, kubectl, and Helm**
   ```powershell
   choco install minikube kubernetes-cli kubernetes-helm
   ```

4. **Verify installations**
   ```powershell
   docker --version
   minikube version
   kubectl version --client
   helm version
   ```

## Step 2: Start Minikube

```powershell
minikube start --driver=docker --memory=4096mb --cpus=2
minikube addons enable ingress
```

## Step 3: Set Docker Environment

```powershell
minikube docker-env | Invoke-Expression
```

## Step 4: Run the Deployment Script

```powershell
.\deploy.ps1
```

## Step 5: Access Your Application

Once deployment is complete:
```powershell
minikube service todo-app-frontend --url
```

## Alternative: Manual Deployment

If you prefer to deploy manually:

1. Build Docker images:
   ```powershell
   docker build -f Dockerfile.frontend -t todo-frontend:latest .
   docker build -f Dockerfile.backend -t todo-backend:latest .
   ```

2. Install PostgreSQL:
   ```powershell
   helm repo add bitnami https://charts.bitnami.com/bitnami
   helm repo update
   helm upgrade --install postgresql bitnami/postgresql `
       --set auth.username=todo_user `
       --set auth.password=todo_password `
       --set auth.database=todo_db `
       --set primary.persistence.enabled=true `
       --set primary.persistence.size=1Gi
   ```

3. Deploy the application:
   ```powershell
   helm upgrade --install todo-app ./helm/todo-app `
       --set frontend.image.tag=latest `
       --set backend.image.tag=latest
   ```

## Troubleshooting

If you encounter issues:
- Make sure Docker Desktop is running
- Verify Minikube is started: `minikube status`
- Check that all tools are in your PATH
- Review the [SETUP_PREREQUISITES.md](SETUP_PREREQUISITES.md) guide for detailed installation steps

For more information about AI-assisted tools, see [AI_TOOLS_GUIDE.md](AI_TOOLS_GUIDE.md).