# PowerShell deployment script for Todo App on Minikube

Write-Host "🚀 Starting Todo App deployment to Minikube..." -ForegroundColor Green

# Function to check if a command exists
function Test-CommandExists {
    param($command)
    try {
        Get-Command $command -ErrorAction Stop | Out-Null
        return $true
    } catch {
        return $false
    }
}

# Check prerequisites
Write-Host "🔍 Checking prerequisites..." -ForegroundColor Yellow

if (-not (Test-CommandExists "minikube")) {
    Write-Host "❌ minikube is not installed. Please install it first." -ForegroundColor Red
    Write-Host "Installation guide: https://minikube.sigs.k8s.io/docs/start/" -ForegroundColor Red
    exit 1
}

if (-not (Test-CommandExists "helm")) {
    Write-Host "❌ helm is not installed. Please install it first." -ForegroundColor Red
    Write-Host "Installation guide: https://helm.sh/docs/intro/install/" -ForegroundColor Red
    exit 1
}

if (-not (Test-CommandExists "docker")) {
    Write-Host "❌ docker is not installed. Please install it first." -ForegroundColor Red
    exit 1
}

# Start Minikube if not already running
Write-Host "☸️ Starting Minikube..." -ForegroundColor Yellow
$isRunning = minikube status --format "{{.Host}}" 2>$null
if ($isRunning -ne "Running") {
    minikube start --memory=4096mb --cpus=2
} else {
    Write-Host "✅ Minikube is already running" -ForegroundColor Green
}

# Enable ingress addon
Write-Host "🔌 Enabling ingress addon..." -ForegroundColor Yellow
minikube addons enable ingress

# Set Docker environment to use Minikube's Docker daemon
Write-Host "🐳 Setting Docker environment to Minikube..." -ForegroundColor Yellow
minikube docker-env | Invoke-Expression

# Build Docker images
Write-Host "🔨 Building Docker images..." -ForegroundColor Yellow

Write-Host "Building frontend image..." -ForegroundColor Cyan
docker build -f Dockerfile.frontend -t todo-frontend:latest .

Write-Host "Building backend image..." -ForegroundColor Cyan
docker build -f Dockerfile.backend -t todo-backend:latest .

# Verify images were built
$imageCheckFrontend = docker images | Select-String "todo-frontend"
if (-not $imageCheckFrontend) {
    Write-Host "❌ Frontend image was not built successfully" -ForegroundColor Red
    exit 1
}

$imageCheckBackend = docker images | Select-String "todo-backend"
if (-not $imageCheckBackend) {
    Write-Host "❌ Backend image was not built successfully" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Docker images built successfully" -ForegroundColor Green

# Add the Bitnami PostgreSQL Helm repository
Write-Host "📚 Adding PostgreSQL Helm repository..." -ForegroundColor Yellow
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update

# Install PostgreSQL using Helm
Write-Host "🐘 Installing PostgreSQL..." -ForegroundColor Yellow
helm upgrade --install postgresql bitnami/postgresql `
    --set auth.username=todo_user `
    --set auth.password=todo_password `
    --set auth.database=todo_db `
    --set primary.persistence.enabled=$true `
    --set primary.persistence.size=1Gi

# Wait for PostgreSQL to be ready
Write-Host "⏳ Waiting for PostgreSQL to be ready..." -ForegroundColor Yellow
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=postgresql --timeout=300s

# Deploy the Todo application using Helm
Write-Host "📦 Deploying Todo application..." -ForegroundColor Yellow
helm upgrade --install todo-app ./helm/todo-app `
    --set frontend.image.tag=latest `
    --set backend.image.tag=latest

# Wait for deployments to be ready
Write-Host "⏳ Waiting for deployments to be ready..." -ForegroundColor Yellow
kubectl wait --for=condition=ready pod -l app=frontend --timeout=300s
kubectl wait --for=condition=ready pod -l app=backend --timeout=300s

# Display deployment status
Write-Host "📊 Deployment status:" -ForegroundColor Yellow
kubectl get pods,svc,ingress

# Show the application URL
Write-Host "🌐 Application is accessible at:" -ForegroundColor Green
minikube service todo-app-frontend --url

Write-Host "🎉 Deployment completed successfully!" -ForegroundColor Green
Write-Host ""
Write-Host "🔧 To access the application:" -ForegroundColor Cyan
Write-Host "   Frontend: $(minikube service todo-app-frontend --url 2>$null)" -ForegroundColor White
Write-Host "   Backend: $(minikube service todo-app-backend --url 2>$null)" -ForegroundColor White
Write-Host ""
Write-Host "📝 To view logs:" -ForegroundColor Cyan
Write-Host "   Frontend: kubectl logs -l app=frontend" -ForegroundColor White
Write-Host "   Backend: kubectl logs -l app=backend" -ForegroundColor White
Write-Host ""
Write-Host "🧹 To cleanup later:" -ForegroundColor Cyan
Write-Host "   helm uninstall todo-app" -ForegroundColor White
Write-Host "   helm uninstall postgresql" -ForegroundColor White
Write-Host "   minikube stop" -ForegroundColor White