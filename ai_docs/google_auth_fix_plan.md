# Feature: Fix Google Authentication Bug

**Date:** 2025-09-12

## 1. User Story
*As a user, I want to sign in with Google successfully, so that I can access my account without creating a new password.*

---

## 2. Acceptance Criteria
- [ ] **GIVEN** I am on the `Login Screen`.
- [ ] **WHEN** I tap the `Google Sign-In Button`.
- [ ] **THEN** the Google Sign-In flow is initiated.
- [ ] **THEN** upon successful Google Sign-In, the app receives a `google access token`.
- [ ] **WHEN** the app has the `google access token`.
- [ ] **THEN** the app sends the `google access token` to the backend API at `POST /api/auth/google/`.
- [ ] **THEN** upon success, the backend returns `access` and `refresh` tokens.
- [ ] **AND** the app securely stores the tokens and navigates the user to the `Home Screen`.
- [ ] **IF** the Google Sign-In fails, an appropriate error message is displayed to the user.
- [ ] **IF** the backend API call fails, an appropriate error message is displayed to the user.

---

## 3. UI/UX & Design
- No UI changes are required for this task. The fix is purely in the authentication logic.

---

## 4. Technical Details

### Affected Files & Features
- **`lib/features/auth/presentation/providers/auth_provider.dart`**: This file will be modified to correctly handle the Google Sign-In flow and the subsequent API call.
- **`lib/shared/services/api_service.dart`**: The Dio instance in this service will be used to make the API call to the backend.

### State Management (Riverpod)
- The existing `authProvider` will be used to manage the authentication state (`isLoading`, `isAuthenticated`, `error`).

### API Endpoints & Data Models
- **Endpoint:** `POST /api/auth/google/`
- **Request Body (JSON):**
  ```json
  {
    "access_token": "your_google_access_token_here"
  }
  ```
- **Success Response (JSON):**
  ```json
  {
    "access": "string",
    "refresh": "string"
  }
  ```
- **Error Response(s) (JSON):**
  ```json
  {
    "error": "Invalid token"
  }
  ```

### Error Handling
- **Google Sign-In Error:** Display a toast/snackbar with a user-friendly message like "Google Sign-In failed. Please try again."
- **API Error (4xx/5xx):** Display a toast/snackbar with a user-friendly message like "Authentication failed. Please try again."

---

## 5. Out of Scope
- This task does not include changes to other sign-in methods (e.g., email/password, Apple Sign-In).
- This task does not include the implementation of the refresh token flow, which is a separate task.
