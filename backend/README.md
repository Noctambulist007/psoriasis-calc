# Psoriasis Calc Backend

Production-grade NestJS REST API for the cloud-enhanced **Psoriasis Calc** application. Supports user accounts (doctors & admins), patient records management, server-side medical calculation engines (BSA, PASI, NAPSI, Comorbidities decision tree), PDF clinical report generation, guest tracking/calculations, and admin analytics dashboard.

---

## Tech Stack

- **NestJS v10** (TypeScript strict mode)
- **TypeORM** (mysql2 driver) with **MySQL 8 / MariaDB**
- **JWT Authentication** + Refresh Token renewal & RBAC
- **pdf-lib** for server-side PDF clinical report generation
- **Swagger / Open API** UI at `/api/docs`

---

## Getting Started

### 1. Installation

```bash
cd backend
npm install
```

### 2. Environment Configuration

Copy `.env.example` to `.env` and configure your database connection string and secrets:

```env
PORT=3000
DATABASE_URL="mysql://root:password@localhost:3306/psoriasis_calc"
JWT_SECRET="super-secret-jwt-key"
JWT_EXPIRES_IN="7d"
REFRESH_TOKEN_SECRET="super-secret-refresh-key"
REFRESH_TOKEN_EXPIRES_IN="30d"
```

### 3. Database Migrations & Seed

Migrations live in `src/database/migrations` and run automatically on boot
(`DB_MIGRATIONS_RUN=true`, the default). They are idempotent and safe on the existing
Prisma-era database: they only add DB defaults and indexes, never drop data.

```bash
npm run build
npm run db:migrate                                # optional: apply migrations without starting the server
SEED_ADMIN_PASSWORD='<strong password>' npm run db:seed
# SEED_WIPE=true additionally deletes ALL patients/assessments/reports/doctors — never use on production
```

Other runtime env vars: `DB_POOL_SIZE` (default 5), `PDF_CONCURRENCY` (default 2),
`ENABLE_SWAGGER` (Swagger is off when `NODE_ENV=production` unless `true`), `CORS_ALLOW_ALL`.
`JWT_SECRET` and `REFRESH_TOKEN_SECRET` are required in production.

### 4. Running the Server

```bash
# Development mode
npm run start:dev

# Production build & run
npm run build
npm run start:prod
```

Swagger API documentation (non-production, or `ENABLE_SWAGGER=true`): **`http://localhost:3000/api/docs`**

---

## Core Features & Medical Calculations

### BSA (Body Surface Area)
- Evaluates 4 body regions (Head, Trunk, Arms, Legs) using the 1 palm = 1% BSA rule.
- BSA > 10% flags severe psoriasis.

### PASI (Psoriasis Area and Severity Index)
- 4 body region weights: Head (10%), Arms (20%), Trunk (30%), Legs (40%).
- Evaluates Erythema, Desquamation, and Infiltration/Thickness (0-4) and Area Score (0-6).
- Maximum score: 72.0.
- Automatic evaluation of PASI 50, PASI 75, and PASI 90 targets and Rebound warning (≥125% of baseline).

### NAPSI (Nail Psoriasis Severity Index)
- Evaluates 10 nails x 4 quadrants for Matrix signs (pitting, leukonychia, crumbling, red spots) and Bed signs (onycholysis, salmon patch, subungual hyperkeratosis, splinter hemorrhages).
- Maximum score: 80.

### Comorbidities Decision Engine
- Implements official decision tree criteria from the **Spanish Group for the Study of Psoriasis (AEDV)**.
- Evaluates Psoriatic Arthritis, Obesity & BMI, Hypertension, Dyslipidemia, Glycemia/Diabetes, Metabolic Syndrome, Alcohol (CAGE questionnaire), Tobacco, Mood (HADS scale), Neoplasia, NAFLD, and IBD.

---

## API Summary

- **Auth**: `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `POST /api/v1/auth/refresh`, `GET /api/v1/auth/me`
- **Guest / Anonymous**: `POST /api/v1/guest/start`, `POST /api/v1/calculate`
- **Patients**: `POST /api/v1/patients`, `GET /api/v1/patients`, `GET /api/v1/patients/:id`, `PATCH /api/v1/patients/:id`, `DELETE /api/v1/patients/:id`, `GET /api/v1/patients/:id/assessments`
- **Assessments**: `POST /api/v1/assessments`, `GET /api/v1/assessments`, `GET /api/v1/assessments/:id`, `DELETE /api/v1/assessments/:id`
- **Reports**: `POST /api/v1/reports/generate`, `GET /api/v1/reports/:id/download`
- **Admin**: `GET /api/v1/admin/dashboard` (Requires `ADMIN` role)

---

## Testing

```bash
# Run unit tests for medical calculation engines
npm run test
```
