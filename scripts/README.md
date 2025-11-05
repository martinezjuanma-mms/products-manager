# Utility Scripts - Products Manager

## health-check.sh
```bash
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
```

## restart-app.sh
```bash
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
```

## backup-db.sh
```bash
#!/bin/bash

BACKUP_DIR="./backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

echo "💾 Starting database backup..."

# Crear directorio de backups si no existe
mkdir -p $BACKUP_DIR

# Función para backup local (Docker)
backup_local() {
    echo "🐳 Backing up local PostgreSQL database..."
    docker-compose exec -T db pg_dump -U postgres products_manager > \
        "$BACKUP_DIR/local_backup_$TIMESTAMP.sql"
    
    if [ $? -eq 0 ]; then
        echo "✅ Local backup completed: $BACKUP_DIR/local_backup_$TIMESTAMP.sql"
    else
        echo "❌ Local backup failed"
        exit 1
    fi
}

# Función para backup GCP Cloud SQL
backup_gcp() {
    echo "☁️  Creating GCP Cloud SQL backup..."
    gcloud sql backups create \
        --instance=products-manager-db \
        --description="Manual backup $TIMESTAMP"
    
    if [ $? -eq 0 ]; then
        echo "✅ GCP Cloud SQL backup created"
    else
        echo "❌ GCP Cloud SQL backup failed"
        exit 1
    fi
}

# Detectar entorno y hacer backup apropiado
if kubectl get pods &> /dev/null; then
    # En Kubernetes, usar GCP
    if gcloud auth list --filter="status:ACTIVE" --format="value(account)" | head -1 &> /dev/null; then
        backup_gcp
    else
        echo "❌ No se pudo determinar el proveedor cloud"
        exit 1
    fi
elif docker-compose ps &> /dev/null; then
    backup_local
else
    echo "❌ No se detectó entorno válido"
    exit 1
fi

echo "🎉 Database backup complete!"
```

## setup-env.sh
```bash
#!/bin/bash

echo "🚀 Setting up Products Manager environment..."

# Función para setup local
setup_local() {
    echo "🏠 Setting up local environment..."
    
    # Crear archivo .env si no existe
    if [ ! -f .env ]; then
        echo "📝 Creating .env file..."
        cat > .env << EOF
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/products_manager
REDIS_URL=redis://localhost:6379
JWT_SECRET=$(openssl rand -base64 32)
NODE_ENV=development
API_PORT=3001
FRONTEND_PORT=3000
EOF
        echo "✅ .env file created"
    else
        echo "ℹ️  .env file already exists"
    fi
    
    # Instalar dependencias
    echo "📦 Installing dependencies..."
    cd backend && npm install && cd ..
    cd frontend && npm install && cd ..
    
    echo "🐳 Starting Docker services..."
    docker-compose up -d db redis
    
    echo "⏳ Waiting for database to be ready..."
    sleep 10
    
    echo "🗄️  Running database migrations..."
    cd backend && npm run migration:run && cd ..
    
    echo "✅ Local environment setup complete!"
    echo "💡 Run 'docker-compose up' to start the application"
}

# Función para setup GCP
setup_gcp() {
    echo "☁️  Setting up GCP environment..."
    
    # Verificar gcloud CLI
    if ! command -v gcloud &> /dev/null; then
        echo "❌ gcloud CLI not found. Please install it first."
        exit 1
    fi
    
    # Verificar Terraform
    if ! command -v terraform &> /dev/null; then
        echo "❌ Terraform not found. Please install it first."
        exit 1
    fi
    
    echo "🔧 Enabling required GCP APIs..."
    gcloud services enable compute.googleapis.com
    gcloud services enable container.googleapis.com
    gcloud services enable sqladmin.googleapis.com
    gcloud services enable redis.googleapis.com
    
    echo "🏗️  Initializing Terraform..."
    cd infrastructure
    terraform init
    
    echo "📋 Creating terraform.tfvars..."
    PROJECT_ID=$(gcloud config get-value project)
    cat > terraform.tfvars << EOF
project_id = "$PROJECT_ID"
region = "us-central1"
zone = "us-central1-a"
domain = "products-manager.example.com"
EOF
    
    echo "✅ GCP environment prepared!"
    echo "💡 Run 'terraform plan' and 'terraform apply' to deploy infrastructure"
    cd ..
}

# Menú de selección
echo "Please select your deployment target:"
echo "1) Local development"
echo "2) Google Cloud Platform"
read -p "Enter your choice (1-2): " choice

case $choice in
    1)
        setup_local
        ;;
    2)
        setup_gcp
        ;;
    *)
        echo "❌ Invalid choice. Please run the script again."
        exit 1
        ;;
esac

echo "🎉 Environment setup complete!"
```

## test-connection.sh
```bash
#!/bin/bash

echo "🔗 Testing all service connections..."

# Función para test local
test_local() {
    echo "🏠 Testing local connections..."
    
    # Test PostgreSQL
    if docker-compose exec -T db psql -U postgres -d products_manager -c "SELECT 1;" &> /dev/null; then
        echo "✅ PostgreSQL: Connected"
    else
        echo "❌ PostgreSQL: Connection failed"
    fi
    
    # Test Redis
    if docker-compose exec -T redis redis-cli ping | grep -q PONG; then
        echo "✅ Redis: Connected"
    else
        echo "❌ Redis: Connection failed"
    fi
    
    # Test Backend API
    if curl -s http://localhost:3001/health | grep -q "ok"; then
        echo "✅ Backend API: Healthy"
    else
        echo "❌ Backend API: Not responding"
    fi
    
    # Test Frontend
    if curl -s http://localhost:3000 &> /dev/null; then
        echo "✅ Frontend: Accessible"
    else
        echo "❌ Frontend: Not accessible"
    fi
}

# Función para test Kubernetes
test_kubernetes() {
    echo "☸️  Testing Kubernetes connections..."
    
    # Test pods
    if kubectl get pods | grep -q Running; then
        echo "✅ Kubernetes pods: Running"
    else
        echo "❌ Kubernetes pods: Not running properly"
    fi
    
    # Test services
    BACKEND_URL=$(kubectl get service products-manager-backend -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
    if [ ! -z "$BACKEND_URL" ]; then
        echo "✅ Backend service: External IP assigned ($BACKEND_URL)"
    else
        echo "⏳ Backend service: Waiting for external IP"
    fi
    
    # Test ingress
    INGRESS_IP=$(kubectl get ingress products-manager-ingress -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
    if [ ! -z "$INGRESS_IP" ]; then
        echo "✅ Ingress: External IP assigned ($INGRESS_IP)"
    else
        echo "⏳ Ingress: Waiting for external IP"
    fi
}

# Detectar entorno y ejecutar test apropiado
if kubectl get pods &> /dev/null; then
    test_kubernetes
elif docker-compose ps &> /dev/null; then
    test_local
else
    echo "❌ No environment detected"
    exit 1
fi

echo "🎉 Connection tests complete!"
```