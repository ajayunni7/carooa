# Feature: Robust Access Token-Refresh Token Flow

**Date:** 2025-09-09

## 1. User Story
*As a logged-in user, I want the application to seamlessly and automatically manage my session using a short-lived access token and a long-lived refresh token, so that I remain logged in for an extended period (10 days) without compromising security.*

---

## 2. Acceptance Criteria
- [ ] **GIVEN** a user has successfully logged in.
- [ ] **THEN** both an `access token` and a `refresh token` are securely saved in the application's local storage.
- [ ] **GIVEN** the user is using the app and their `access token` expires.
- [ ] **WHEN** the app makes any API call.
- [ ] **THEN** the app must detect the `401 Unauthorized` error.
- [ ] **AND** automatically make a `POST` request to the `/api/token/refresh/` endpoint with the stored `refresh token`.
- [ ] **IF** the refresh is successful, the new `access token` is saved, and the original failed API call is automatically retried, succeeding without the user noticing.
- [ ] **IF** the refresh fails (because the `refresh token` has also expired after 10 days), the user is logged out completely, all tokens are cleared, and they are navigated to the login screen.

---

## 3. UI/UX & Design
- This is a background process. There are **no UI/UX changes**. The entire flow should be invisible to the user.

---

## 4. Technical Details

### Implementation Strategy
This entire flow will be managed by a `QueuedInterceptorsWrapper` within the main `Dio` instance in `api_service.dart`. This is the single source of truth for authentication logic.

### Affected Files & Features
- **`lib/shared/services/api_service.dart`**: This file will contain the complete interceptor logic to handle the entire refresh flow.
- **`lib/features/auth/presentation/providers/auth_provider.dart`**: This provider will be responsible for the `login` and `logout` actions. The interceptor will call its `logout` method upon final failure.
- **All other services (`CartService`, `WishlistService`, etc.)**: These will be consumers of the main `Dio` instance and will have all manual auth logic removed.

### API Endpoints & Data Models
- **Endpoint:** `POST /api/token/refresh/`
- **Request Body (JSON):**
  ```json
  {
    "refresh": "your_refresh_token_here"
  }
  ```
- **Success Response (JSON):**
  ```json
  {
    "access": "new_access_token_here"
  }
  ```
- **Error Response (401 Unauthorized):**
  ```json
  {
    "detail": "Token is invalid or expired",
    "code": "token_not_valid"
  }
  ```

### Error Handling
- **Access Token Expiration:** Handled silently and automatically by the interceptor.
- **Refresh Token Expiration:** Results in a clean logout, clearing all session data and redirecting to the login screen.

---

## 5. Out of Scope
- This task does not involve the initial login UI or Google Sign-In flows, only the session management *after* login.