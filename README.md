# Todo App - Kubernetes Deployment Setup

This repository contains a complete, production-ready local deployment setup for the Todo Chatbot application using Minikube, Docker, Helm Charts, and AI-assisted tools.

## 🏗️ Architecture Overview

The application consists of:
- **Frontend**: Next.js 16 application with TypeScript and Tailwind CSS
- **Backend**: Node.js WebSocket server with Python CLI components
- **Database**: PostgreSQL with Prisma ORM
- **Authentication**: User-based authentication with password hashing
- **AI Integration**: Natural language processing using OpenAI/OpenRouter

## 📋 Prerequisites

Before starting the deployment, ensure you have the following tools installed:

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (with Kubernetes disabled)
- [Minikube](https://minikube.sigs.k8s.io/docs/start/)
- [Helm](https://helm.sh/docs/intro/install/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- [Node.js](https://nodejs.org/) (for local development)

For detailed installation instructions on Windows, see [SETUP_PREREQUISITES.md](SETUP_PREREQUISITES.md).

Optional AI-assisted tools:
- Gordon (Docker AI Agent)
- kubectl-ai
- Kagent

## 🚀 Quick Start

### Method 1: Automated Deployment (Recommended)

#### On Linux/macOS:
```bash
chmod +x deploy.sh
./deploy.sh
```

#### On Windows:
```powershell
.\deploy.ps1
```

### Method 2: Manual Deployment

1. **Start Minikube:**
```bash
minikube start --memory=4096mb --cpus=2
minikube addons enable ingress
```

2. **Set Docker environment to Minikube:**
```bash
eval $(minikube docker-env)  # Linux/macOS
# or
minikube docker-env | Invoke-Expression  # Windows PowerShell
```

3. **Build Docker images:**
```bash
docker build -f Dockerfile.frontend -t todo-frontend:latest .
docker build -f Dockerfile.backend -t todo-backend:latest .
```

4. **Install PostgreSQL:**
```bash
helm repo add bitnami https://charts.bitnami.com/bitnami
helm upgrade --install postgresql bitnami/postgresql \
    --set auth.username=todo_user \
    --set auth.password=todo_password \
    --set auth.database=todo_db \
    --set primary.persistence.enabled=true \
    --set primary.persistence.size=1Gi
```

5. **Deploy the application:**
```bash
helm upgrade --install todo-app ./helm/todo-app \
    --set frontend.image.tag=latest \
    --set backend.image.tag=latest
```

6. **Access the application:**
```bash
minikube service todo-app-frontend --url
```

## ⚙️ Helm Chart Configuration

The Helm chart is configured in `helm/todo-app/values.yaml` and includes:

### Frontend Configuration
- Replica count: 2 (default)
- Resource limits: 500m CPU, 512Mi memory
- Health checks with liveness and readiness probes
- Auto-scaling (disabled by default)

### Backend Configuration
- Replica count: 1 (default)
- Service port: 7860 (for WebSocket and HTTP)
- Environment variables for database connection and API keys
- Resource limits: 500m CPU, 512Mi memory

### Database Configuration
- PostgreSQL deployment with persistent storage
- Default credentials and database name
- 1Gi persistent volume for data storage

## 🔧 AI-Assisted Operations

This deployment supports AI-assisted operations using the following tools:

### Gordon (Docker AI Agent)
```bash
# Build optimized images
gordon build --tag todo-frontend:latest --file Dockerfile.frontend .

# Get optimization suggestions
gordon ai "How can I optimize the backend Dockerfile?"
```

### kubectl-ai
```bash
# Scale deployments with AI
kubectl-ai "scale backend to 3 replicas if CPU usage exceeds 70%"

# Troubleshoot issues
kubectl-ai "check for any issues with the todo-app deployments"

# Monitor resources
kubectl-ai "show me resource usage for all todo-app pods"
```

### Kagent
```bash
# Analyze cluster health
kagent "analyze the todo-app deployment and suggest improvements"

# Optimize resources
kagent "optimize resource allocation for better performance"
```

For detailed usage examples, see [AI_TOOLS_GUIDE.md](AI_TOOLS_GUIDE.md).

## 🌐 Accessing the Application

Once deployed, access the application using:

```bash
# Get frontend URL
minikube service todo-app-frontend --url

# Get backend URL
minikube service todo-app-backend --url
```

Or use the ingress if enabled:
```bash
minikube tunnel  # In a separate terminal
# Then access via the ingress hostname
```

## 🛠️ Customization

### Changing Image Tags
```bash
helm upgrade --install todo-app ./helm/todo-app \
    --set frontend.image.tag=v1.0.0 \
    --set backend.image.tag=v1.0.0
```

### Adjusting Resources
```bash
helm upgrade --install todo-app ./helm/todo-app \
    --set frontend.resources.requests.cpu=200m \
    --set frontend.resources.requests.memory=256Mi \
    --set backend.resources.requests.cpu=200m \
    --set backend.resources.requests.memory=256Mi
```

### Scaling Applications
```bash
helm upgrade --install todo-app ./helm/todo-app \
    --set frontend.replicaCount=3 \
    --set backend.replicaCount=2
```

## 🔍 Monitoring and Logging

### View Pod Status
```bash
kubectl get pods -l app in todo-app
```

### View Logs
```bash
# Frontend logs
kubectl logs -l app=frontend -f

# Backend logs
kubectl logs -l app=backend -f
```

### Describe Resources
```bash
kubectl describe deployment todo-app-frontend
kubectl describe deployment todo-app-backend
kubectl describe service todo-app-frontend
kubectl describe service todo-app-backend
```

## 🧹 Cleanup

To remove the deployment:
```bash
# Uninstall Helm releases
helm uninstall todo-app
helm uninstall postgresql

# Stop Minikube
minikube stop

# Optionally delete Minikube VM
minikube delete
```

## 🚨 Troubleshooting

### Common Issues

1. **Image Pull Errors**: Ensure you've set the Docker environment to Minikube:
   ```bash
   eval $(minikube docker-env)  # Linux/macOS
   minikube docker-env | Invoke-Expression  # Windows
   ```

2. **Resource Limits**: Increase Minikube resources if pods are being evicted:
   ```bash
   minikube delete
   minikube start --memory=8192mb --cpus=4
   ```

3. **Database Connection**: Verify that PostgreSQL is running and accessible:
   ```bash
   kubectl get pods -l app.kubernetes.io/name=postgresql
   kubectl logs -l app.kubernetes.io/name=postgresql
   ```

### Using AI for Troubleshooting
```bash
# With kubectl-ai
kubectl-ai "analyze why todo-app backend pods are failing"

# With Kagent
kagent "troubleshoot connectivity issues between frontend and backend"
```

## 📚 Additional Resources

- [AI Tools Guide](AI_TOOLS_GUIDE.md) - Detailed usage of AI-assisted tools
- [Helm Chart Documentation](helm/todo-app/) - Complete chart configuration
- [Original Application Repository](.) - Source code and original documentation

## 🤖 Production Considerations

For production deployments, consider:

1. **Secrets Management**: Use a secrets manager (HashiCorp Vault, AWS Secrets Manager) instead of Helm values
2. **Persistent Storage**: Use cloud storage solutions (AWS EBS, GCP Persistent Disk)
3. **Load Balancing**: Configure external load balancers instead of NodePort
4. **Monitoring**: Set up Prometheus and Grafana for metrics
5. **Logging**: Implement centralized logging with ELK stack
6. **Security**: Implement network policies, RBAC, and security scanning