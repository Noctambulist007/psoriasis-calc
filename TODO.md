# Fix Plan — Implementation Complete ✅

## Issue 1: PDF Missing Detailed Scoring Data

**Root Cause:** `GuestService.calculate()` passes minimal data to PDF generator (missing pasiDetails, napsiFingerDetails, comorbiditiesInput, comorbiditiesRisks, patientName, patientGender)

## Issue 2: Guest Calculations Not Visible in Admin

**Root Cause:** Guest calculations via `/calculate` never create Patient/Assessment/Report DB records — only increments `GuestSession.assessmentsMade` counter.

## Implementation Steps:

### ✅ Step 1: Update `CalculateGuestDto` — Add fields for patient info and DB persistence

- Added `patientName?: string`
- Added `patientGender?: string` (Male/Female)
- Added `saveToDb?: boolean`

### ✅ Step 2: Update `GuestService.calculate()` — Pass full data to PDF

- Extracts pasiDetails from DTO pasi input (erythema, induration, desquamation, areaScore per region)
- Extracts napsiFingerDetails from DTO napsi nails input (formatted as left/right hand pairs with quadrant letters)
- Maps comorbiditiesInput from DTO to PDF-compatible format
- Passes patientName and patientGender from DTO

### ✅ Step 3: Update `GuestService.calculate()` — Save to DB when requested

- When `saveToDb` is true:
  - Finds first ADMIN user (or first user) as owner
  - Creates Patient record with name, gender, notes
  - Creates Assessment record with full BSA/PASI/NAPSI/comorbidity data
  - If generatePdf, creates Report record linked to assessment
  - Returns assessmentId, patientId, reportId in response
  - Non-fatal on DB errors — scores still returned

### ✅ Step 4: Update Frontend Calculator — Send patientName & saveToDb

- In `calculator/page.tsx` payload, added `patientName`, `patientGender`, `saveToDb: true`
