#!/bin/bash

# access-app.sh - Access the deployed Todo Chatbot application
# Usage: ./skills/access-app.sh
# Description: Sets up port forwarding to access the application locally

set -e  # Exit on any error

echo "🔗 Setting up access to Todo Chatbot application..."

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install it first."
    echo "Installation guide: https://kubernetes.io/docs/tasks/tools/"
    exit 1
fi

# Check if the service exists
if ! kubectl get service todo-app-backend &> /dev/null; then
    echo "❌ Todo Chatbot backend service not found."
    echo "Please make sure the application is deployed first."
    echo "Run: ./skills/deploy-k8s.sh"
    exit 1
fi

echo "📡 Found Todo Chatbot backend service"

# Check if port 7860 is available
if lsof -Pi :7860 -sTCP:LISTEN -t >/dev/null 2>&1; then
    echo "⚠️  Port 7860 is already in use. Trying alternative port..."
    PORT=8080
else
    PORT=7860
fi

echo "🌐 Setting up port forwarding to localhost:$PORT"
echo "💡 Press Ctrl+C to stop port forwarding"

# Start port forwarding
kubectl port-forward service/todo-app-backend $PORT:7860

echo ""
echo "🎯 Application is accessible at: http://localhost:$PORT"
echo ""
echo "📋 Available endpoints:"
echo "   Health check: http://localhost:$PORT/health"
echo "   Main API: http://localhost:$PORT/"
echo ""
echo "💬 The Todo Chatbot is ready for AI-powered todo commands!"
echo "   Send natural language requests to manage your tasks."