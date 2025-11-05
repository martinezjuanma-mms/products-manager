# Deployment Guide - Products Manager

This guide explains how to deploy the Products Manager application in different environments.

## Prerequisites

- Node.js 18+
- Docker and Docker Compose
- Terraform 1.5+
- kubectl
- Google Cloud Platform account with administrative permissions

## Option 1: Local Deployment with Docker Compose

### 1. Environment Setup

```bash
# Clone the repository
git clone <repository-url>
cd ProductsManager

# Create environment variables file
cp .env.example .env
```

### 2. Configure Environment Variables

```bash
# .env
DATABASE_URL=postgresql://postgres:postgres@db:5432/products_manager
REDIS_URL=redis://redis:6379
JWT_SECRET=your-super-secret-jwt-key-here
NODE_ENV=development
```

### 3. Run with Docker Compose

```bash
# Build and run all services
docker-compose up -d

# Verify all containers are running
docker-compose ps

# View logs
docker-compose logs -f
```

### 4. Access the Application

- Frontend: http://localhost:3000
- Backend API: http://localhost:3001
- Swagger Documentation: http://localhost:3001/api/docs

---

## Opción 2: Despliegue en Google Cloud Platform

### 1. Configuración de gcloud CLI

```bash
# Instalar gcloud CLI
curl https://sdk.cloud.google.com | bash
exec -l $SHELL

# Autenticarse
gcloud auth login

# Configurar proyecto
gcloud config set project YOUR-PROJECT-ID
```

### 2. Habilitar APIs Necesarias

```bash
gcloud services enable compute.googleapis.com
gcloud services enable container.googleapis.com
gcloud services enable sqladmin.googleapis.com
gcloud services enable redis.googleapis.com
gcloud services enable servicenetworking.googleapis.com
```

### 3. Desplegar Infraestructura con Terraform

```bash
cd infrastructure

# Crear archivo terraform.tfvars
cat > terraform.tfvars << EOF
project_id = "your-project-id"
region     = "us-central1"
zone       = "us-central1-a"
domain     = "products-manager.example.com"
EOF

# Inicializar Terraform
terraform init

# Verificar el plan
terraform plan

# Aplicar cambios
terraform apply

# Obtener outputs importantes
terraform output
```

### 4. Configurar kubectl para GKE

```bash
# Obtener credenciales del cluster
gcloud container clusters get-credentials products-manager-cluster \
    --region us-central1 \
    --project YOUR-PROJECT-ID

# Verificar conexión
kubectl get nodes
```

### 5. Desplegar Aplicación en Kubernetes

```bash
# Actualizar secretos con valores de GCP
kubectl create secret generic app-secrets \
    --from-literal=database-url="$(terraform output -raw database_url)" \
    --from-literal=redis-url="$(terraform output -raw redis_url)" \
    --from-literal=jwt-secret="your-jwt-secret"

# Aplicar manifiestos
kubectl apply -f k8s/

# Verificar despliegue
kubectl get pods
kubectl get services
kubectl get ingress
```

---

## Monitoreo y Troubleshooting

### Ver Logs de la Aplicación

```bash
# Logs del backend
kubectl logs -l app=products-manager-backend

# Logs del frontend
kubectl logs -l app=products-manager-frontend

# Logs en tiempo real
kubectl logs -f deployment/products-manager-backend
```

### Verificar Estado de la Base de Datos

```bash
# GCP Cloud SQL
gcloud sql instances describe products-manager-db
```

### Verificar Redis

```bash
# GCP Memorystore
gcloud redis instances describe products-manager-redis --region=us-central1
```

### Acceso de Debug

```bash
# Conectar a un pod para debug
kubectl exec -it deployment/products-manager-backend -- /bin/bash

# Port forward para acceso local
kubectl port-forward service/products-manager-backend 3001:3001
```

---

## Limpieza de Recursos

### GCP

```bash
cd infrastructure

# Eliminar aplicación de Kubernetes
kubectl delete -f k8s/

# Destruir infraestructura
terraform destroy
```

### Local

```bash
# Parar y eliminar contenedores
docker-compose down -v

# Eliminar imágenes (opcional)
docker rmi $(docker images -q)
```

---

## Notas de Seguridad

⚠️ **IMPORTANTE**: Esta aplicación contiene errores de seguridad intencionados para propósitos de evaluación. NO usar en producción sin revisar y corregir:

1. Configuraciones de firewall demasiado permisivas
2. Bases de datos con acceso público
3. Secretos hardcodeados
4. Configuraciones de SSL/TLS inseguras
5. Permisos de contenedores elevados

---

## Soporte

Para problemas técnicos durante la evaluación:

1. Verificar logs de aplicación
2. Revisar estado de recursos cloud
3. Validar conectividad de red
4. Consultar documentación de errores comunes

## Scripts Útiles

```bash
# Verificar estado completo del sistema
./scripts/health-check.sh

# Reiniciar aplicación
./scripts/restart-app.sh

# Backup de base de datos
./scripts/backup-db.sh
```