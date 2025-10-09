# Feature: Reset Device FCM Token on Logout

**Date:** 2025-10-09

## 1. User Story
*As a returning customer who shares a device, I want the app to unregister the device FCM token when I log out so that another account can sign in without conflicts.*

---

## 2. Acceptance Criteria
- [ ] **GIVEN** I am authenticated and open the `Account` menu, **WHEN** I tap the `Logout` action, **THEN** the app obtains the latest device FCM token (from cache or `FirebaseMessaging`) before issuing the logout API call.
- [ ] **GIVEN** the logout request sends the token, **WHEN** the backend confirms success, **THEN** the app clears `StorageService` auth data and removes the cached FCM token from shared preferences.
- [ ] **GIVEN** the logout completes, **WHEN** another user launches the login flow, **THEN** the app fetches a fresh FCM token and completes authentication without a duplicate-token error.
- [ ] **GIVEN** the device token cannot be retrieved during logout, **WHEN** the logout request proceeds without it, **THEN** the UI still exits the session and logs the missing token for diagnostics.
- [ ] **GIVEN** the backend returns an error during logout, **WHEN** the request fails, **THEN** the session remains active and the user sees the decoded API error message.

---

## 3. UI/UX & Design
- **Referenced Screen(s):** `Account` → `Logout` (no visual or navigation changes).
- **Layout:** No UI adjustments; logic only.
- **Colors/Styling:** Continue using existing theming; no new widgets.
- **Assets:** No new assets required.

---

## 4. Technical Details

### Affected Files & Features
- **Service:** `lib/features/auth/presentation/providers/auth_provider.dart` — persist the most recent FCM token after login, update `logout()` to fetch/include the token, and ensure clean-up when logout succeeds.
- **Service:** `lib/shared/services/api_service.dart` — add or update a `logout()` method that posts `{ "fcm_token": "..." }` to the backend endpoint and handles error reporting.
- **Service:** `lib/shared/services/storage_service.dart` — add helpers to store/remove the cached FCM token for reuse during logout.
- **Utility (optional):** Introduce `lib/shared/services/messaging_service.dart` (or similar helper) if the Firebase token logic needs centralization.

### State Management (Riverpod)
- **Provider Type:** `StateNotifierProvider<AuthNotifier, AuthState>` (existing).
- **State Model:** May extend `AuthState` with a transient `lastFcmToken` if required; otherwise rely on storage-only persistence.
- **Location:** Keep token retrieval and logout orchestration inside `AuthNotifier` methods.

### API Endpoints & Data Models
- **Endpoint:** `POST /api/auth/user/logout/`
- **Request Body (JSON):**
  ```json
  {
    "fcm_token": "string"
  }
  ```
- **Success Response (JSON):**
  ```json
  {
    "status": "success",
    "message": "Logged out"
  }
  ```
- **Error Response(s) (JSON):**
  ```json
  {
    "detail": "Invalid token"
  }
  ```

### Error Handling
- **Missing FCM Token:** Log with `debugPrint` and continue logout; backend receives request without token.
- **Network Error:** Show the existing connection error dialog/toast and keep the session active.
- **API Error (4xx):** Surface the backend-provided message to the user and abort local clean-up so they can retry.
- **API Error (5xx):** Display the standard "Something went wrong" message and retain session data.

---

## 5. Out of Scope
- Changes to push-notification subscription logic outside logout/login flows.
- Refactoring other authentication endpoints or reducer logic unrelated to FCM token handling.
- Implementing token rotation or background refresh beyond the login/logout lifecycle.
