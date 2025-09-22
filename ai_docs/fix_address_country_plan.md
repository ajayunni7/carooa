# Feature: Fix Hardcoded Country in New Address Form

**Date:** 2025-09-22

## 1. User Story
*As a user, when I add a new shipping address, I want the country to be correctly pre-filled as "India" instead of "US", so that I don't have to manually change it every time.*

---

## 2. Acceptance Criteria
- [ ] **GIVEN** I am on the `Add Address Screen`.
- [ ] **WHEN** the form loads.
- [ ] **THEN** the "Country" field must be hardcoded or defaulted to `"India"`.
- [ ] **WHEN** I fill out the rest of the address details and save the form.
- [ ] **THEN** the address is saved with the country as "India".

---

## 3. UI/UX & Design
- No visual UI changes are required. This is a data correction within the existing form.

---

## 4. Technical Details

### Affected Files & Features
- **Primary File:** `lib/features/profile/presentation/screens/add_adrress_screen.dart`

### State Management (Riverpod)
- No changes to state management are anticipated. The change is a simple string literal replacement.

### API Endpoints & Data Models
- The `Address` model and the `POST /api/addresses/` endpoint will be affected in the sense that they will now receive "India" as the country value instead of "US". No backend changes are needed.

### Implementation Detail
- The fix involves changing a hardcoded string literal in the `add_adrress_screen.dart` file.
- The line `country: 'US',` will be changed to `country: 'India',`.

---

## 5. Out of Scope
- This task does not include adding a dynamic country selector dropdown.
- This task does not involve changing how existing saved addresses are displayed.
- This task does not address any other typos in filenames (e.g., `add_adrress_screen.dart` vs `add_address_screen.dart`).
