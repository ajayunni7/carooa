# Feature: Fix Payment Verification Bug

**Date:** 2025-09-12

## 1. User Story
*As a user, I want to successfully verify my payment after a transaction, so that my order is confirmed.*

---

## 2. Acceptance Criteria
- [ ] **GIVEN** a user has completed a payment and is redirected back to the app.
- [ ] **WHEN** the app receives the payment response.
- [ ] **THEN** the app sends the payment details to the backend for verification at `POST /api/checkout/verify-payment/`.
- [ ] **THEN** upon successful verification, the user is navigated to the `Order Confirmation Screen`.
- [ ] **IF** the payment verification fails, an appropriate error message is displayed to the user.

---

## 3. UI/UX & Design
- No UI changes are required for this task. The fix is in the payment verification logic.

---

## 4. Technical Details

### Affected Files & Features
- **`lib/features/checkout/presentation/controllers/checkout_controller.dart`**: This file will be modified to correctly handle the payment verification.
- **`lib/shared/services/api_service.dart`**: The Dio instance in this service will be used to make the API call to the backend.

### State Management (Riverpod)
- The existing `checkoutControllerProvider` will be used to manage the checkout state.

### API Endpoints & Data Models
- **Endpoint:** `POST /api/checkout/verify-payment/`
- **Request Body (JSON):**
  ```json
  {
    "razorpay_payment_id": "string",
    "razorpay_order_id": "string",
    "razorpay_signature": "string"
  }
  ```
- **Success Response (JSON):**
  ```json
  {
    "status": "success"
  }
  ```
- **Error Response(s) (JSON):**
  ```json
  {
    "error": "Invalid signature"
  }
  ```

### Error Handling
- **API Error (400):** Display a toast/snackbar with a user-friendly message like "Payment verification failed. Please contact support."
- **Other API Errors (4xx/5xx):** Display a generic error message.

---

## 5. Out of Scope
- This task does not include changes to the payment gateway integration itself.
- This task does not include changes to the order creation process before payment.
