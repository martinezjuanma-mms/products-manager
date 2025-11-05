# Products Manager - Technical Evaluation Project

## Project Summary

**Products Manager** is a comprehensive product management application specifically designed to evaluate fullstack candidates with React and NestJS experience. The project includes:

- 🎯 **Functional Application**: REST API with NestJS + React Frontend
- ☁️ **Cloud Infrastructure**: Terraform for Google Cloud Platform
- 🚀 **Orchestration**: Kubernetes with complete manifests
- 🐛 **Intentional Bugs**: Some strategically placed bugs

---

## 🏗️ System Architecture

### Technology Stack

**Backend (NestJS)**
- Framework: NestJS with TypeScript
- Database: PostgreSQL with TypeORM
- Cache: Redis for sessions
- Authentication: JWT
- Documentation: Swagger/OpenAPI

**Frontend (React)**
- Framework: React 18 + TypeScript
- Build: Vite
- UI: TailwindCSS
- State: Zustand
- HTTP: Axios + React Query
- Validation: React Hook Form + Zod

**Infrastructure**
- **GCP**: VPC, Cloud SQL, Memorystore, GKE, Load Balancer
- **IaC**: Terraform for Google Cloud Platform
- **Orchestration**: Kubernetes
- **Containers**: Docker + Docker Compose

---

## 📁 Project Structure

## 📁 Estructura del Proyecto
```
ProductsManager/
├── backend/                 # NestJS API
│   ├── src/
│   │   ├── auth/           # Authentication module
│   │   ├── products/       # Products management
│   │   ├── categories/     # Categories management
│   │   └── common/         # Shared utilities
│   ├── Dockerfile
│   └── package.json
│
├── frontend/               # React App
│   ├── src/
│   │   ├── components/     # Reusable components
│   │   ├── pages/          # Main pages
│   │   ├── services/       # HTTP services
│   │   ├── store/          # Global state
│   │   └── types/          # TypeScript types
│   ├── Dockerfile
│   └── package.json
│
├── infrastructure/         # Terraform GCP Configuration
│   ├── main.tf
│   ├── network.tf
│   ├── database.tf
│   ├── gke.tf
│   ├── compute.tf
│   └── outputs.tf
├── k8s/                   # Kubernetes Manifests
│   ├── namespace.yaml
│   ├── configmaps.yaml
│   ├── secrets.yaml
│   └── deployments/
├── docs/                  # Technical Documentation
│   ├── architecture.md    # Architecture documentation
│   └── bugs-intentional.md # Error list (EVALUATORS ONLY)
├── evaluation/            # Evaluation Guide (EVALUATORS ONLY)
└── docker-compose.yml     # Local development configuration
```

## 🚀 Installation and Execution

### Prerequisites
- Node.js 18+
- Docker and Docker Compose
- (Optional) kubectl and Terraform

### Option 1: Docker Compose (Recommended)
```bash
# Clone the repository
git clone <repository-url>
cd ProductsManager

# Run with Docker Compose
docker-compose up -d

# The application will be available at:
# Frontend: http://localhost:5173
# Backend: http://localhost:3000
# Swagger API: http://localhost:3000/api/docs
```

### Option 2: Local Development
```bash
# Backend
cd backend
npm install
cp .env.example .env
# Edit .env with necessary configurations
npm run start:dev

# Frontend (in another terminal)
cd frontend
npm install
npm run dev
```

### Test Credentials
```
Email: admin@example.com
Password: admin123
```

## 🔍 What You Should Analyze

### 1. General Architecture
- Implemented design patterns
- Folder structure and organization
- Separation of responsibilities
- Service communication

### 2. Backend Code (NestJS)
- Module structure
- Authentication/authorization implementation
- Validations and error handling
- Database queries
- Security configuration

### 3. Frontend Code (React)
- Component structure
- State management
- API communication
- User experience
- Error handling

### 4. Infrastructure
- Terraform configuration
- Kubernetes manifests
- Infrastructure security
- Scalability and availability

### 5. DevOps and Deployment
- Docker configuration
- Deployment strategies
- Service configuration
- Monitoring and observability

## 📝 Expected Results

### 1. Analysis Report
- **Executive Summary**: Overview of your findings
- **Architecture Analysis**: Identified strengths and weaknesses
- **Bugs and Issues**: Detailed list with severity and impact
- **Improvement Proposals**: Prioritized by impact and effort
- **Implementation Plan**: Suggested roadmap

### 2. Bug List
For each identified bug include:
- **Description**: What's wrong
- **Location**: Specific file and line
- **Severity**: Critical/High/Medium/Low
- **Impact**: Problem consequences
- **Proposed Solution**: How to fix it

### 3. Improvement Proposals
Categorize your proposals into:
- **Security**: Vulnerabilities and security improvements
- **Performance**: Performance optimizations
- **Maintainability**: Refactoring and code improvements
- **Scalability**: Preparation for growth
- **Testing**: Missing testing strategies

### 4. (Optional) Implementation
If you have time, you can create a fork of the repository and implement some of the most critical fixes.


## ⚠️ Intentional Errors

**Warning!** This project contains intentionally introduced errors to evaluate your debugging capabilities. Some may be obvious, others more subtle. Your goal is to find as many as possible.

Errors may be related to:
- Security
- Performance
- Functionality
- Best practices
- Infrastructure configuration

## 📚 Useful Resources

- [NestJS Documentation](https://docs.nestjs.com/)
- [React Documentation](https://react.dev/)
- [TypeScript Handbook](https://www.typescriptlang.org/docs/)
- [Terraform GCP Provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [Kubernetes Documentation](https://kubernetes.io/docs/)

---

**Good luck!** 🚀

We're excited to see your analysis and proposals. Remember that we're looking not just to find errors, but to understand your thought process and ability to improve existing systems.