#!/bin/bash

echo "=== Health Check - Products Manager ==="
echo

# Check Docker containers (if running locally)
if command -v docker-compose &> /dev/null; then
    echo "📦 Docker Containers Status:"
    docker-compose ps
    echo
fi

# Check Kubernetes (if available)
if command -v kubectl &> /dev/null; then
    echo "☸️  Kubernetes Pods Status:"
    kubectl get pods
    echo
    
    echo "🌐 Services Status:"
    kubectl get services
    echo
    
    echo "🔗 Ingress Status:"
    kubectl get ingress
    echo
fi

# API connectivity tests
echo "🔍 API Health Checks:"

# Backend API
if curl -s http://localhost:3001/health > /dev/null; then
    echo "✅ Backend API: OK"
else
    echo "❌ Backend API: FAIL"
fi

# Frontend
if curl -s http://localhost:3000 > /dev/null; then
    echo "✅ Frontend: OK"
else
    echo "❌ Frontend: FAIL"
fi

echo
echo "=== Health Check Complete ==="