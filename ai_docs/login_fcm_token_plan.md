# Feature: Send FCM Token During Login

**Date:** 2025-09-30

## 1. User Story
*As a returning user, I want the app to share my device's FCM token whenever I log in so that the backend can send personalized push notifications to my device.*

---

## 2. Acceptance Criteria
- [ ] **GIVEN** I am on the `Login Screen`.
- [ ] **WHEN** I submit valid credentials via the existing login flow.
- [ ] **THEN** the app retrieves the latest FCM device token using `FirebaseMessaging`.
- [ ] **AND** the app includes the token in the `POST /api/auth/user/login/` payload as `"fcm_token"`.
- [ ] **AND** the backend response containing `access` and `refresh` tokens continues to authenticate the user successfully.
- [ ] **AND** if the device token cannot be retrieved, the login still succeeds without it while logging the failure for debugging.
- [ ] **AND** API failures return the current error feedback (toast/snackbar or dialog) with the backend message.
- [ ] **AND** a successful login persists the current user/session exactly as today (no regressions to navigation or state).

---

## 3. UI/UX & Design
- **Referenced Screen(s):** `Login Screen` (no visual changes expected).
- **Layout:** Reuse the existing login form UI; all changes remain in the authentication logic layer.
- **Colors/Styling:** Continue using `Theme.of(context)` in existing widgets; no new UI elements.
- **Assets:** No new assets required.

---

## 4. Technical Details

### Affected Files & Features
- `lib/features/auth/presentation/providers/auth_provider.dart`: Fetch the FCM token before performing the login call and pass it to the API layer; add graceful fallback handling.
- `lib/shared/services/api_service.dart`: Update `login()` to accept an optional `fcmToken` argument and append it to the `POST /api/auth/user/login/` request body when present.
- `lib/shared/services/storage_service.dart`: (Optional) Add helpers to cache the most recent FCM token for diagnostic purposes if needed.

### State Management (Riverpod)
- **Provider Type:** `StateNotifierProvider<AuthNotifier, AuthState>` (existing).
- **State Model:** Continue using `isLoading`, `error`, `token`, and `user`; no new persistent fields anticipated, but temporary local variables will manage the FCM token before login.
- **Location:** Keep all state updates inside `AuthNotifier.login()`.

### API Endpoints & Data Models
- **Endpoint:** `POST /api/auth/user/login/`
- **Request Body (JSON):**
  ```json
  {
    "email_or_username": "string",
    "password": "string",
    "fcm_token": "string"
  }
  ```
- **Success Response (JSON):**
  ```json
  {
    "access": "string",
    "refresh": "string",
    "user": { /* existing user payload */ }
  }
  ```
- **Error Response(s) (JSON):**
  ```json
  {
    "detail": "Invalid credentials"
  }
  ```

### Error Handling
- **FCM Token Failure:** Log a warning (e.g., using `debugPrint`) and proceed with login without `fcm_token`.
- **Network Error:** Show the existing "Please check your connection" messaging.
- **API Error (4xx):** Display the response message surfaced from the backend.
- **API Error (5xx):** Use the standard "Something went wrong" message.

---

## 5. Out of Scope
- Sending or updating device tokens during registration, logout, or other flows (already implemented or separate features).
- Refactoring the broader authentication flow or introducing new UI elements.
- Implementing background token refresh or FCM topic subscriptions.
