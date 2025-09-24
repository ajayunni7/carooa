# Feature: Auto-Fetch Primary Address in Checkout

**Date:** 2025-09-23

## 1. User Story
*As a user on the checkout page, I want the app to automatically fetch and select my primary address so that I can complete my purchase faster without having to manually select it every time.*

---

## 2. Acceptance Criteria
- [ ] **GIVEN** I navigate to the `Checkout Screen`.
- [ ] **WHEN** the address selection UI is displayed.
- [ ] **THEN** the app must automatically trigger a fetch for all my saved addresses.
- [ ] **AND** a loading indicator should be shown while the addresses are being fetched.
- [ ] **IF** I have a primary address set, **THEN** it must be pre-selected by default.
- [ ] **IF** I do not have a primary address, **THEN** the first address in the list should be pre-selected by default.
- [ ] **IF** I have no saved addresses, **THEN** a message like "No addresses found. Please add one." should be displayed, with a button to navigate to the `Add Address Screen`.
- [ ] **THEN** I must still be able to tap on the address section to change the selected address from a list of all my addresses.
- [ ] **IF** fetching addresses fails, **THEN** an appropriate error message should be displayed.

---

## 3. UI/UX & Design
- **Referenced Screen(s):** `lib/features/checkout/presentation/screens/checkout_screen.dart`.
- **Layout:** The existing address section in the checkout screen will be enhanced. It will display the selected (primary or first) address by default. Tapping it will likely open a modal or navigate to a screen to show the full list of addresses for selection.
- **Styling:** The design should remain consistent with the existing checkout screen theme.

---

## 4. Technical Details

### Affected Files & Features
- **`lib/features/checkout/presentation/screens/checkout_screen.dart`**: This screen will be modified to call the address provider, manage the UI state (loading, data, error), and display the selected address.
- **`lib/features/profile/application/address_provider.dart`**: This file (or a similar one) should contain the `FutureProvider` or `StateNotifierProvider` responsible for fetching the addresses from the API. If it doesn't exist, it will be created.
- **`lib/features/profile/data/repositories/address_repository.dart`**: The repository responsible for making the API call to fetch addresses.
- **`lib/features/checkout/presentation/controllers/checkout_controller.dart`**: The controller will need to be updated to receive and store the selected address ID, which is required for placing the order.

### State Management (Riverpod)
- **Provider Type:** A `FutureProvider` named `addressesProvider` will be created in `lib/features/profile/application/address_provider.dart`. It will fetch the list of addresses.
- **State Model:** The provider will manage the `AsyncValue` of `List<Address>`.
- **Usage:** The `checkout_screen.dart` will `watch` this provider to react to its state (loading, data, error).
- A `StateProvider` named `selectedAddressProvider` will be used in the checkout screen to hold the currently selected `Address` object.

### API Endpoints & Data Models
- **Endpoint:** `GET /api/addresses/` (This is an assumption based on REST conventions. The actual endpoint will be confirmed by checking the address repository or related files).
- **Success Response (JSON):**
  ```json
  [
    {
      "id": "string",
      "street": "string",
      "city": "string",
      "state": "string",
      "zip_code": "string",
      "country": "string",
      "is_primary": "boolean"
    }
  ]
  ```

### Error Handling
- **Network/API Error:** If the `addressesProvider` returns an error, the checkout screen will display a user-friendly error message like "Could not load addresses. Please try again."
- **No Addresses:** If the provider returns an empty list, the UI will guide the user to add a new address.

---

## 5. Out of Scope
- This task does not include the UI for adding or editing an address. It only fetches and displays them.
- This task does not change the backend API. It only consumes the existing endpoint.
- This task will not change the overall layout of the checkout screen, only the address selection part.
