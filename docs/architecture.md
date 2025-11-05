# Architecture Documentation

## Overview
Products Manager es una aplicación fullstack para la gestión de productos y categorías, diseñada para evaluar habilidades de desarrollo y análisis de código.

## System Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Frontend      │    │   Load Balancer │    │   Backend API   │
│   (React/TS)    │◄──►│  (LB/Ingress)   │◄──►│   (NestJS)      │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                                       │
                              ┌─────────────────┐     │
                              │   Cache Layer   │◄────┤
                              │   (Redis)       │     │
                              └─────────────────┘     │
                                                      │
                              ┌─────────────────┐     │
                              │   Database      │◄────┘
                              │   (PostgreSQL)  │
                              └─────────────────┘
```

## Technology Stack

### Frontend
- **Framework**: React 18 + TypeScript
- **Build Tool**: Vite
- **Styling**: TailwindCSS
- **State Management**: Zustand
- **HTTP Client**: Axios + React Query
- **Forms**: React Hook Form + Zod
- **Routing**: React Router v6

### Backend
- **Framework**: NestJS + TypeScript
- **Database ORM**: TypeORM
- **Authentication**: JWT + Passport
- **Validation**: class-validator + class-transformer
- **Documentation**: Swagger/OpenAPI
- **Cache**: Redis

### Database
- **Primary**: PostgreSQL 15
- **Cache**: Redis 7

### Infrastructure
- **Cloud Provider**: Google Cloud Platform
- **IaC**: Terraform
- **Orchestration**: Kubernetes
- **Load Balancer**: HTTP(S) Load Balancer
- **Networking**: VPC with public/private subnets

## API Design

### Base URL
```
Production: https://api.products-manager.example.com/api/v1
Development: http://localhost:3000/api/v1
```

### Authentication
- JWT tokens with 7-day expiration
- Bearer token authentication
- Role-based access control

### Endpoints

#### Authentication
```
POST /auth/login     - User login
POST /auth/register  - User registration
```

#### Products
```
GET    /products              - List products (with pagination, search, filters)
GET    /products/:id          - Get product by ID
POST   /products              - Create new product
PATCH  /products/:id          - Update product
DELETE /products/:id          - Delete product
PATCH  /products/:id/stock    - Update product stock
```

#### Categories
```
GET    /categories         - List all categories
GET    /categories/active  - List active categories
GET    /categories/:id     - Get category by ID
POST   /categories         - Create new category
PATCH  /categories/:id     - Update category
DELETE /categories/:id     - Delete category
```

## Database Schema

### Users Table
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) DEFAULT 'user',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
```

### Categories Table
```sql
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) UNIQUE NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
```

### Products Table
```sql
CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    stock INTEGER DEFAULT 0,
    sku VARCHAR(100),
    image_url VARCHAR(500),
    is_active BOOLEAN DEFAULT true,
    category_id UUID REFERENCES categories(id),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);
```

## Security Considerations

### Backend Security
- Password hashing with bcrypt
- JWT token validation
- Input validation and sanitization
- CORS configuration
- Rate limiting
- SQL injection prevention (ORM)

### Infrastructure Security
- VPC isolation
- Firewall rules with minimal access
- Database in private subnets
- Secrets management with Secret Manager
- HTTPS/TLS encryption
- Container security best practices

### Known Security Issues (Intentional)
See `docs/bugs-intentional.md` for complete list.

## Performance Features

### Caching Strategy
- Redis for session storage
- API response caching
- Database query optimization
- Static asset caching

### Scalability
- Horizontal Pod Autoscaling (HPA)
- Load balancing
- Database connection pooling
- Stateless application design

## Monitoring & Observability

### Metrics
- Application performance metrics
- Database performance
- Infrastructure metrics
- Custom business metrics

### Health Checks
- Application health endpoints
- Database connectivity checks
- Redis connectivity checks
- Liveness and readiness probes

## Deployment Strategy

### Environments
- **Development**: Local Docker Compose
- **Staging**: Kubernetes cluster
- **Production**: GKE with Terraform

### CI/CD Pipeline
```
Code → Build → Test → Security Scan → Deploy → Monitor
```

### Database Migrations
- TypeORM migrations
- Automated migration execution
- Rollback procedures

## Development Workflow

### Local Development
```bash
# Backend
cd backend
npm install
npm run start:dev

# Frontend  
cd frontend
npm install
npm run dev

# Database
docker-compose up postgres redis
```

### Testing Strategy
- Unit tests (Jest)
- Integration tests
- E2E tests
- Security testing
- Performance testing

## Best Practices Implemented

### Code Quality
- TypeScript strict mode
- ESLint + Prettier
- Husky pre-commit hooks
- Code review process

### API Design
- RESTful conventions
- OpenAPI documentation
- Versioning strategy
- Error handling standards

### Security
- Input validation
- Authentication/Authorization
- Secrets management
- Security headers

## Areas for Improvement

These are intentionally left for candidate evaluation:

1. **Testing Coverage**: Missing comprehensive test suite
2. **Error Handling**: Inconsistent error responses
3. **Logging**: Basic logging implementation
4. **Documentation**: API documentation could be more detailed
5. **Performance**: Database queries could be optimized
6. **Security**: Several vulnerabilities to identify and fix