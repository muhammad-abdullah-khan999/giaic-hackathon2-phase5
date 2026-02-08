# Prerequisites Installation Guide

This guide will help you install the required tools for deploying the Todo application to Kubernetes.

## 1. Install Chocolatey (Windows Package Manager)

Open PowerShell as Administrator and run:

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

## 2. Install Docker Desktop

Download and install Docker Desktop from: https://www.docker.com/products/docker-desktop

After installation, make sure Docker Desktop is running.

## 3. Install Minikube

Using Chocolatey (recommended):
```powershell
choco install minikube
```

Or download directly from: https://minikube.sigs.k8s.io/docs/start/

## 4. Install kubectl

Using Chocolatey:
```powershell
choco install kubernetes-cli
```

Or download directly from: https://kubernetes.io/docs/tasks/tools/

## 5. Install Helm

Using Chocolatey:
```powershell
choco install kubernetes-helm
```

Or download directly from: https://helm.sh/docs/intro/install/

## 6. Verify Installation

After installing all tools, verify they are working:

```powershell
# Check Docker
docker --version

# Check Minikube
minikube version

# Check kubectl
kubectl version --client

# Check Helm
helm version
```

## 7. Start Minikube

Once all tools are installed:

```powershell
minikube start --driver=docker
```

## 8. Enable Required Addons

```powershell
minikube addons enable ingress
minikube addons enable metrics-server
```

## 9. Verify Minikube Status

```powershell
minikube status
```

## 10. Set Docker Environment to Minikube

```powershell
minikube docker-env | Invoke-Expression
```

## Alternative: Using Winget (Windows 10/11)

If you prefer Winget instead of Chocolatey:

```powershell
# Install kubectl
winget install Kubernetes.kubectl

# Install Helm
winget install Helm.Helm

# For Minikube, you'll still need to download from the website or use Chocolatey
```

## Troubleshooting

### If Docker Desktop is not running:
- Make sure Docker Desktop application is started
- Check that you have WSL 2 installed if on Windows

### If Minikube fails to start:
- Ensure Virtualization is enabled in BIOS
- Try using the Docker driver: `minikube start --driver=docker`
- Check that Docker Desktop is running

### If kubectl commands fail:
- Make sure kubectl is in your PATH
- Verify kubeconfig is properly configured: `kubectl config current-context`

## Once Prerequisites Are Installed

After installing all prerequisites, you can run the deployment script:

```powershell
.\deploy.ps1
```

This will:
1. Build Docker images for frontend and backend
2. Deploy PostgreSQL database to Minikube
3. Deploy the Todo application with proper configurations
4. Make the application accessible via Minikube service URLs
