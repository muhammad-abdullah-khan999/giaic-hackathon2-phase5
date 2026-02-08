#!/bin/bash

# deploy-k8s.sh - Deploy the Todo Chatbot application to Kubernetes
# Usage: ./skills/deploy-k8s.sh
# Description: Sets up the entire Kubernetes infrastructure with Helm charts

set -e  # Exit on any error

echo "🚀 Starting Kubernetes deployment for Todo Chatbot..."

# Function to check if a command exists
command_exists() {
    command -v "$@" > /dev/null 2>&1
}

# Check prerequisites
echo "🔍 Checking prerequisites..."
if ! command_exists minikube; then
    echo "❌ minikube is not installed. Please install it first."
    echo "Installation guide: https://minikube.sigs.k8s.io/docs/start/"
    exit 1
fi

if ! command_exists helm; then
    echo "❌ helm is not installed. Please install it first."
    echo "Installation guide: https://helm.sh/docs/intro/install/"
    exit 1
fi

if ! command_exists docker; then
    echo "❌ docker is not installed. Please install it first."
    exit 1
fi

# Start Minikube if not already running
echo "☸️ Starting Minikube..."
if ! minikube status | grep -q "Running"; then
    minikube start --memory=4096mb --cpus=2
else
    echo "✅ Minikube is already running"
fi

# Enable ingress addon
echo "🔌 Enabling ingress addon..."
minikube addons enable ingress

# Set Docker environment to use Minikube's Docker daemon
echo "🐳 Setting Docker environment to Minikube..."
eval $(minikube docker-env)

# Build Docker images
echo "🔨 Building Docker images..."
echo "Building backend image..."
docker build -f Dockerfile.backend -t todo-backend:latest .

# Verify images were built
if ! docker images | grep -q "todo-backend"; then
    echo "❌ Backend image was not built successfully"
    exit 1
fi

echo "✅ Docker images built successfully"

# Add the Bitnami PostgreSQL Helm repository
echo "📚 Adding PostgreSQL Helm repository..."
helm repo add bitnami https://charts.bitnami.com/bitni
helm repo update

# Install PostgreSQL using Helm
echo "🐘 Installing PostgreSQL..."
helm upgrade --install postgresql bitnami/postgresql \
    --set auth.username=todo_user \
    --set auth.password=todo_password \
    --set auth.database=todo_db \
    --set primary.persistence.enabled=true \
    --set primary.persistence.size=1Gi

# Wait for PostgreSQL to be ready
echo "⏳ Waiting for PostgreSQL to be ready..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=postgresql --timeout=300s

# Deploy the Todo application using Helm
echo "📦 Deploying Todo application..."
helm upgrade --install todo-app ./helm/todo-app \
    --set backend.image.tag=latest

# Wait for deployments to be ready
echo "⏳ Waiting for deployments to be ready..."
kubectl wait --for=condition=ready pod -l app=backend --timeout=300s

# Display deployment status
echo "📊 Deployment status:"
kubectl get pods,svc

echo "🌐 Application is accessible at:"
minikube service todo-app-backend --url

echo "🎉 Kubernetes deployment completed successfully!"

echo ""
echo "🔧 To access the application:"
echo "   Backend: $(minikube service todo-app-backend --url 2>/dev/null)"
echo ""
echo "📝 To view logs:"
echo "   Backend: kubectl logs -l app=backend"
echo ""
echo "🧹 To cleanup later:"
echo "   helm uninstall todo-app"
echo "   helm uninstall postgresql"
echo "   minikube stop"