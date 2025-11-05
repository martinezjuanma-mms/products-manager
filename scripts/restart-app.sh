#!/bin/bash

echo "🔄 Restarting Products Manager Application..."

# Function to restart in Docker Compose
restart_docker() {
    echo "🐳 Restarting Docker Compose services..."
    docker-compose restart
    echo "✅ Docker services restarted"
}

# Function to restart in Kubernetes
restart_k8s() {
    echo "☸️  Restarting Kubernetes deployments..."
    kubectl rollout restart deployment/products-manager-backend
    kubectl rollout restart deployment/products-manager-frontend
    
    echo "⏳ Waiting for rollout to complete..."
    kubectl rollout status deployment/products-manager-backend
    kubectl rollout status deployment/products-manager-frontend
    
    echo "✅ Kubernetes deployments restarted"
}

# Detect environment and restart appropriately
if kubectl get pods &> /dev/null; then
    restart_k8s
elif docker-compose ps &> /dev/null; then
    restart_docker
else
    echo "❌ No Docker Compose or Kubernetes environment detected"
    exit 1
fi

echo "🎉 Application restart complete!"