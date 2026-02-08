#!/bin/bash

# scale-app.sh - Scale the Todo Chatbot application components
# Usage: ./skills/scale-app.sh [backend|frontend|database] [replicas]
#        ./skills/scale-app.sh backend 3
#        ./skills/scale-app.sh database 2
# Description: Scales different components of the application

set -e  # Exit on any error

echo "⚖️  Scaling Todo Chatbot application components..."

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install it first."
    echo "Installation guide: https://kubernetes.io/docs/tasks/tools/"
    exit 1
fi

COMPONENT=${1:-"backend"}
REPLICAS=${2:-"2"}

# Validate component
case $COMPONENT in
    "backend"|"b")
        DEPLOYMENT="todo-app-backend"
        ;;
    "frontend"|"f")
        DEPLOYMENT="todo-app-frontend"
        ;;
    "database"|"db"|"postgresql")
        DEPLOYMENT="postgresql"
        ;;
    *)
        echo "❌ Invalid component: $COMPONENT"
        echo "Usage: $0 [backend|frontend|database] [replicas]"
        echo "Example: $0 backend 3"
        exit 1
        ;;
esac

# Check if the deployment exists
if ! kubectl get deployment $DEPLOYMENT &> /dev/null; then
    echo "❌ Deployment $DEPLOYMENT not found."
    echo "Available deployments:"
    kubectl get deployments
    exit 1
fi

echo "🔍 Scaling $COMPONENT ($DEPLOYMENT) to $REPLICAS replicas..."

# Scale the deployment
kubectl scale deployment $DEPLOYMENT --replicas=$REPLICAS

echo "⏳ Waiting for scaling to complete..."

# Wait for deployment to be ready
kubectl wait --for=condition=available deployment/$DEPLOYMENT --timeout=300s

echo "✅ Successfully scaled $COMPONENT to $REPLICAS replicas"

# Show current status
echo ""
echo "📊 Current status:"
kubectl get pods -l app=${COMPONENT} -o wide

echo ""
echo "📈 Resource usage after scaling:"
kubectl top pods -l app=${COMPONENT} 2>/dev/null || echo "⚠️  Metrics server not available"

echo ""
echo "🎯 Scaling completed successfully!"
echo ""
echo "💡 Tips:"
echo "   - To check current replica count: kubectl get deployment $DEPLOYMENT"
echo "   - To autoscale based on CPU: kubectl autoscale deployment $DEPLOYMENT --cpu-percent=50 --min=1 --max=10"