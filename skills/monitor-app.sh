#!/bin/bash

# monitor-app.sh - Monitor the Todo Chatbot application in real-time
# Usage: ./skills/monitor-app.sh
# Description: Provides real-time monitoring of the application health and metrics

set -e  # Exit on any error

echo "👁️ Starting Todo Chatbot application monitoring..."

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install it first."
    echo "Installation guide: https://kubernetes.io/docs/tasks/tools/"
    exit 1
fi

# Function to display current status
show_status() {
    clear
    echo "==========================================================="
    echo "           TODO CHATBOT APPLICATION MONITOR"
    echo "==========================================================="
    echo "Time: $(date)"
    echo ""

    echo "📦 POD STATUS:"
    kubectl get pods -o wide 2>/dev/null || echo "❌ Unable to retrieve pod status"
    echo ""

    echo "🌐 SERVICE STATUS:"
    kubectl get services 2>/dev/null || echo "❌ Unable to retrieve service status"
    echo ""

    echo "🏗️ DEPLOYMENT STATUS:"
    kubectl get deployments 2>/dev/null || echo "❌ Unable to retrieve deployment status"
    echo ""

    if kubectl get pods -l app=backend &> /dev/null; then
        echo "📈 BACKEND RESOURCE USAGE:"
        kubectl top pods -l app=backend 2>/dev/null || echo "⚠️  Metrics not available"
        echo ""

        echo "📝 RECENT BACKEND LOGS:"
        kubectl logs -l app=backend --tail=10 2>/dev/null || echo "⚠️  No recent logs available"
        echo ""
    fi

    echo "💡 Press Ctrl+C to stop monitoring"
    echo "==========================================================="
}

# Function to test application health
test_health() {
    # Get service URL if possible
    if kubectl get service todo-app-backend &> /dev/null; then
        echo "🧪 HEALTH CHECK:"
        # Try to get the service URL and test it
        SERVICE_URL=$(minikube service todo-app-backend --url 2>/dev/null || echo "http://localhost:7860")
        if curl -s --max-time 5 "$SERVICE_URL/health" > /dev/null 2>&1; then
            HEALTH_RESPONSE=$(curl -s --max-time 5 "$SERVICE_URL/health")
            echo "   ✅ Application is responding to health check"
            echo "   📄 Health response: $HEALTH_RESPONSE"
        else
            echo "   ❌ Application health check failed"
        fi
        echo ""
    fi
}

# Main monitoring loop
echo "Starting monitoring... Press Ctrl+C to stop."
echo ""

while true; do
    show_status
    test_health
    echo "Refreshing in 10 seconds..."
    sleep 10
done