# Feature: User Signup and Email Verification

**Date:** 2025-09-17

## 1. User Story
*As a new user, I want to create an account with my email and password and verify my email address so that I can securely log in to the application.*

---

## 2. Acceptance Criteria
- [ ] **GIVEN** I am on the `Signup Screen`.
- [ ] **WHEN** I fill in my name, email, and password and tap the `Signup` button.
- [ ] **THEN** the app calls the user registration API endpoint.
- [ ] A loading indicator is displayed while the registration is in progress.
- [ ] **UPON SUCCESS** I am navigated to the new `Email Verification Screen`.
- [ ] The `Email Verification Screen` must contain a text field for the OTP, a `Verify` button, and informational text.
- [ ] **WHEN** I enter the OTP received in my email and tap the `Verify` button.
- [ ] **THEN** the app should call the `POST /api/auth/user/Verify/` endpoint.
- [ ] A loading indicator is displayed while the verification is in progress.
- [ ] Upon success, a toast/snackbar with the message `"Email verified successfully. Please log in."` is shown.
- [ ] **THEN** I am automatically navigated to the `Login Screen`.
- [ ] Upon failure (e.g., invalid OTP), an error message from the API is displayed.

---

## 3. UI/UX & Design
- **Referenced Screen(s):** The new screen should be visually consistent with the existing `Login Screen` and `Signup Screen`.
- **Layout:** The `Email Verification Screen` will be a `Scaffold` containing a `Column` with:
    - An informational `Text` widget (e.g., "An OTP has been sent to your email.").
    - A `TextFormField` for the OTP.
    - An `ElevatedButton` with the text "Verify".
- **Colors/Styling:** Use `Theme.of(context)` for all colors and text styles. No hardcoded values.
- **Assets:** No new assets are required.

---

## 4. Technical Details

### Affected Files & Features
- **Feature Directory:** `lib/features/auth/`
- **Screen(s):**
    - `lib/features/auth/presentation/screens/signup_screen.dart` (will be modified to navigate to verification).
    - `lib/features/auth/presentation/screens/email_verification_screen.dart` (new file).
- **Controller/State:** `lib/features/auth/application/auth_controller.dart` (will be updated with verification logic).
- **Service/Repository:** The existing service/repository handling authentication will be updated to include the verify method.
- **Routing:** A new route will be added to `lib/routing/app_router.dart`:
    - `GoRoute(name: 'email-verification', path: '/email-verification', ...)`

### State Management (Riverpod)
- **Provider Type:** The existing `StateNotifierProvider` for authentication (`authProvider`) will be used.
- **State Model:** The `AuthState` model will be updated to handle the verification flow, potentially managing an `isVerifying` loading state and any verification-specific errors.
- **Location:** The logic will be implemented within the `AuthController` notifier.

### API Endpoints & Data Models
- **Endpoint (Registration):** `POST /api/auth/user/register/` (Based on standard practice, to be confirmed from code).
- **Endpoint (Verification):** `POST http://127.0.0.1:8000/api/auth/user/Verify/`
- **Request Body (JSON) for Verification:**
  ```json
  {
    "email": "string",
    "otp": "string"
  }
  ```
- **Success Response (JSON) for Verification:**
  ```json
  {
    "status": "success",
    "message": "User verified successfully"
  }
  ```
- **Error Response(s) (JSON) for Verification:**
  ```json
  {
    "error": "Invalid OTP"
  }
  ```

### Error Handling
- **Network Error:** Show a generic "Please check your connection" dialog.
- **API Error (4xx):** Display the specific error message from the API response body (e.g., "Invalid OTP").
- **API Error (5xx):** Show a generic "Something went wrong on our end" message.

---

## 5. Out of Scope
- "Resend verification email" functionality.
- Handling deep linking from an email to automatically verify the user.
- "Forgot Password" functionality.
