# Feature: Shipping Options Calculation

**Date:** 2025-10-07

## 1. User Story
*As a shopper reviewing my cart during checkout, I want to see shipping options and costs tailored to my address and payment method so that I can pick the best courier before placing an order.*

---

## 2. Acceptance Criteria
*All criteria assume checkout screen context with items loaded.*

- [ ] **GIVEN** I have selected a shipping address and **WHEN** I tap a supported payment option (Razorpay or Cash on Delivery) **THEN** the app calls `POST /api/orders/shiping-options` with the required payload.
- [ ] **GIVEN** the API responds successfully **WHEN** the bottom sheet is shown **THEN** I see a list of courier options each displaying courier name, rate (₹, 2 decimals), and estimated delivery date.
- [ ] **GIVEN** courier options are visible **WHEN** I select one **THEN** the selection highlights and persists until I close the sheet or change selection.
- [ ] **GIVEN** a courier option is selected **WHEN** I confirm/close the sheet **THEN** the selected shipping option is reflected in checkout state for later order placement.
- [ ] **GIVEN** the API is loading **WHEN** the bottom sheet opens **THEN** a loading indicator is displayed until data arrives or fails.
- [ ] **GIVEN** the API fails (network/4xx/5xx) **WHEN** the bottom sheet is open **THEN** an inline error with retry action appears (no crash, sheet remains open).
- [ ] **GIVEN** no address postcode or pickup postcode is available **WHEN** payment method is selected **THEN** the user sees a toast/snackbar explaining missing data and API is not called.
- [ ] **GIVEN** the user has selected a courier **WHEN** they tap "Place Order" **THEN** the existing order API payload includes the selected courier data (implementation planned separately; tracking to avoid regression in this task).

---

## 3. UI/UX & Design
- **Referenced Screen(s):** `CheckoutScreen` bottom sheet (`AddressBottomSheet` / new `ShippingOptionsBottomSheet`).
- **Layout:** Bottom sheet with a header, optional description, `ListView` of radio-style tiles (`ListTile` or custom) showing courier name, rate, ETA, and optional badge for COD availability. Primary confirm button pinned at bottom.
- **Colors/Styling:** Use existing `AppColors` and `AppTextStyles`. Maintain consistent spacing (`SizeConfig`) with other checkout sheets.
- **Assets:** None new. Use existing icons (e.g., `Icons.local_shipping`, `Icons.timer`).

---

## 4. Technical Details

### Affected Files & Features
- **Feature Directory:** `lib/features/checkout/`
- **Screen(s):** `presentation/checkout_screen.dart`, `presentation/widgets/address_bottom_sheet.dart`, `presentation/widgets/payment_bottom_sheet.dart` (trigger), new `presentation/widgets/shipping_options_bottom_sheet.dart`
- **Controller/State:** `controller/checkout_controller.dart`, `controller/checkout_state.dart`
- **Data/Service:** `data/service/shipping_service.dart` (new), `data/model/shipping_option.dart` (new)
- **Shared Services:** `lib/shared/services/api_service.dart` (reuse request helper)

### State Management (Riverpod)
- **Provider Type:** `StateNotifierProvider<CheckoutController, CheckoutState>` (extend existing) and new `FutureProvider`/`StateNotifier` to fetch shipping options.
- **State Model:** Extend `CheckoutState` with fields `selectedCourierOption`, `isFetchingShippingOptions`, `shippingOptions`, `shippingError`. Alternatively maintain separate shipping-specific state provider consumed by sheet.
- **Location:** Provider definitions remain in `checkout_controller.dart` or a dedicated `shipping_options_controller.dart` inside checkout feature.

### API Endpoints & Data Models
- **Endpoint:** `POST http://127.0.0.1:8000/api/orders/shiping-options`
- **Request Body (JSON):**
  ```json
  {
    "pickup_postcode": "400001",
    "delivery_postcode": "411001",
    "weight": 2.0,
    "cod": 1,
    "declared_value": 999
  }
  ```
  - `pickup_postcode`: Retrieve from first cart item's product payload (fallback strategy if multiple products).
  - `delivery_postcode`: From selected address record (`AddressBottomSheet`).
  - `weight`: Aggregate cart weight (temporary constant until backend weight provided).
  - `cod`: `1` for COD payment method, `0` for Razorpay/online.
  - `declared_value`: Subtotal or product value (confirm with business rules; default to subtotal).
- **Success Response (JSON):**
  ```json
  {
    "options": [
      {
        "courier_name": "Ekart Surface 2kg",
        "rate": 147.34,
        "etd": "Oct 09, 2025",
        "courier_company_id": 170
      }
    ]
  }
  ```
- **Error Response(s) (JSON):**
  ```json
  {
    "error": "Invalid postal code"
  }
  ```
  Additional validation errors may return 400 with details.

### Error Handling
- **Network Error:** Show inline message "Unable to fetch shipping options. Check your connection." with retry button.
- **API Error (4xx):** Display message from API (fallback to generic) and allow retry.
- **API Error (5xx):** Display "Courier service unavailable. Please try again later." and allow retry.
- **Empty Options:** Show no-results state with option to retry/close; disable confirm button.

---

## 5. Out of Scope
- Integrating selected shipping option into final order submission payload (tracked separately).
- Persisting courier choice across sessions or caching shipping options.
- Supporting multiple pickup postcodes for mixed-product carts.
- UI polish beyond existing theme (animations, custom graphics).
