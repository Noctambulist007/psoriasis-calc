# Psoriasis Calc Backend - Exact Clone Specification (Based on Reference App)

**Reference App**: https://play.google.com/store/apps/details?id=org.dipler.psoriasiscalc.android

**Goal**: Build a **production-grade NestJS backend** that fully supports a cloud-enhanced clone of the original Psoriasis Calc Android app (BSA, PASI, NAPSI, Comorbidities, PDF Reports).

The original app is mostly offline. Our backend will add user accounts, patient history, sync, multi-device support, and admin analytics while keeping calculations fast and local-friendly.

---

## 1. Tech Stack (Optimized for Speed & Reliability)

- **NestJS** (v10+)
- **TypeScript** (strict)
- **Prisma + MySQL 8**
- **Swagger** for API docs
- **JWT Auth** + Refresh Tokens
- **pdf-lib** for server-side PDF generation

---

## 2. Prisma Schema (Complete)

```prisma
model User {
  id            String   @id @default(uuid())
  email         String   @unique
  password      String
  name          String
  role          Role     @default(DOCTOR)
  isActive      Boolean  @default(true)
  createdAt     DateTime @default(now())
  updatedAt     DateTime @updatedAt

  patients      Patient[]
  assessments   Assessment[]
  reports       Report[]
}

model Patient {
  id            String   @id @default(uuid())
  userId        String
  name          String
  dateOfBirth   DateTime?
  gender        Gender?
  photoUrl      String?
  notes         String?
  createdAt     DateTime @default(now())
  updatedAt     DateTime @updatedAt

  user          User       @relation(fields: [userId], references: [id])
  assessments   Assessment[]
  reports       Report[]
}

model Assessment {
  id                String         @id @default(uuid())
  patientId         String
  userId            String

  // BSA
  bsaHead           Float          @default(0)
  bsaTrunk          Float          @default(0)
  bsaArms           Float          @default(0)
  bsaLegs           Float          @default(0)
  bsaTotal          Float          @default(0)

  // PASI
  pasiData          Json           // Full matrix data
  pasiScore         Float          @default(0)
  pasi50            Boolean        @default(false)
  pasi75            Boolean        @default(false)
  pasi90            Boolean        @default(false)

  // NAPSI
  napsiTotal        Int            @default(0)
  napsiDetails      Json?          // Per nail data

  // Comorbidities (rich input + computed)
  comorbiditiesInput Json?
  comorbiditiesRisks Json?         // Computed risks

  notes             String?
  createdAt         DateTime       @default(now())
  updatedAt         DateTime       @updatedAt

  patient           Patient        @relation(fields: [patientId], references: [id])
  user              User           @relation(fields: [userId], references: [id])
  report            Report?
}

model Report {
  id            String   @id @default(uuid())
  assessmentId  String   @unique
  patientId     String
  userId        String
  pdfUrl        String?   // Cloud storage URL
  createdAt     DateTime  @default(now())

  assessment    Assessment @relation(fields: [assessmentId], references: [id])
  patient       Patient    @relation(fields: [patientId], references: [id])
  user          User       @relation(fields: [userId], references: [id])
}

model GuestSession {
  id              String   @id @default(uuid())
  ipAddress       String
  userAgent       String
  deviceInfo      Json
  geoLocation     Json?
  assessmentsMade Int      @default(0)
  createdAt       DateTime @default(now())
  lastActive      DateTime @updatedAt
}

enum Role { DOCTOR ADMIN }
enum Gender { MALE FEMALE OTHER }
3. Core Calculation Logic (Must Match Reference App Exactly)
BSA:

4 body regions with palm rule (1 palm = 1%)
Large circular total display logic

PASI:

4 regions × (Erythema, Induration, Desquamation, Area)
Correct weights: Head 10%, Arms 20%, Trunk 30%, Legs 40%
Auto calculate PASI 50/75/90

NAPSI:

10 nails × 4 quadrants
Matrix & Bed signs (pitting, onycholysis, etc.)
Total 0-80

Comorbidities:
Implement exact decision tree from Spanish Group for the Study of Psoriasis (as described in app: Arthritis, Obesity, HTA, Dyslipidemia, Diabetes, etc.).
Use a dedicated ComorbidityEngineService that returns flagged risks.

4. Key API Endpoints
Guest / Public

POST /guest/start → hidden tracking (IP, device, location)
POST /calculate → anonymous calculation (returns all scores + PDF base64)

Auth

Standard login/register + refresh

Main Features

POST /patients
GET /patients/:id/assessments
POST /assessments → full assessment (BSA + PASI + NAPSI + Comorbidities)
POST /reports/generate → Create PDF (match original app layout)
GET /reports/:id/download

Admin

/admin/dashboard → usage stats, average PASI, most common comorbidities, guest activity


5. Additional Requirements (To Match Original App Feel)

Support image attachment to assessments (lesion photos)
PDF reports must include:
Patient info
BSA table
PASI matrix + scores
NAPSI breakdown
Comorbidity summary
Date & doctor signature space

Offline-first friendly API design (frontend can cache)
Multilingual support ready (English only)


6. Final Deliverables
Create a complete NestJS project with:

Full Prisma setup + migrations
All modules (auth, patients, assessments, reports, guest, admin)
Sophisticated services for all calculations
Clean, well-documented code with Swagger
.env.example and proper config
Comprehensive README

Focus Areas:

Calculation accuracy (must match medical standards used in reference app)
Fast performance
Security & privacy (especially for guest tracking and medical data)
Easy integration with Flutter frontend