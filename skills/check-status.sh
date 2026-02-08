#!/bin/bash

# check-status.sh - Check the status of the Todo Chatbot Kubernetes deployment
# Usage: ./skills/check-status.sh
# Description: Displays the current status of all deployed components

set -e  # Exit on any error

echo "📊 Checking Todo Chatbot application status..."

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install it first."
    echo "Installation guide: https://kubernetes.io/docs/tasks/tools/"
    exit 1
fi

# Check if minikube is running
echo "☸️ Checking Minikube status..."
if minikube status &> /dev/null; then
    echo "✅ Minikube is running"
    MINIKUBE_STATUS=$(minikube status --format='{{.Host}}')
    echo "   Host: $MINIKUBE_STATUS"
else
    echo "⚠️  Minikube is not running"
    echo "   To start: minikube start"
fi

echo ""

# Check pods status
echo "📦 Checking Pods..."
if kubectl get pods &> /dev/null; then
    kubectl get pods -o wide
else
    echo "❌ Unable to retrieve pod information"
fi

echo ""

# Check services status
echo "🌐 Checking Services..."
if kubectl get services &> /dev/null; then
    kubectl get services
else
    echo "❌ Unable to retrieve service information"
fi

echo ""

# Check deployments status
echo "🏗️ Checking Deployments..."
if kubectl get deployments &> /dev/null; then
    kubectl get deployments
else
    echo "❌ Unable to retrieve deployment information"
fi

echo ""

# Check application health
echo "🏥 Checking Application Health..."
if kubectl get pods &> /dev/null; then
    echo "Backend pods ready count:"
    kubectl get pods -l app=backend -o jsonpath='{.items[*].status.containerStatuses[0].ready}' | tr ' ' '\n' | grep -c true

    echo ""
    echo "Database pods ready count:"
    kubectl get pods -l app=postgresql -o jsonpath='{.items[*].status.containerStatuses[0].ready}' | tr ' ' '\n' | grep -c true
fi

echo ""

# Check resource usage
echo "📈 Resource Usage:"
if kubectl top nodes &> /dev/null; then
    kubectl top nodes
else
    echo "⚠️  Metrics server not available (install with: minikube addons enable metrics-server)"
fi

echo ""

# Check recent logs for backend
echo "📝 Recent Backend Logs:"
if kubectl logs -l app=backend --tail=5 &> /dev/null; then
    kubectl logs -l app=backend --tail=5
else
    echo "⚠️  No recent backend logs available"
fi

echo ""
echo "🎯 Status check completed!"
echo ""
echo "💡 Tips:"
echo "   - To see all resources: kubectl get all"
echo "   - To see detailed pod status: kubectl describe pod <pod-name>"
echo "   - To see full logs: kubectl logs -l app=backend"