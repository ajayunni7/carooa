# Feature: Add "Buy Now" Button to Product Details Screen

**Date:** 2025-09-20

## 1. User Story
*As a user, I want a "Buy Now" button on the product details page so that I can quickly purchase a single item without going through the full "Add to Bag" and then navigating to the cart manually.*

---

## 2. Acceptance Criteria
- [ ] **GIVEN** I am on the `Product Details Screen`.
- [ ] **THEN** the bottom navigation area displays two buttons side-by-side.
- [ ] **THEN** the left button is labeled "Buy at [Product Price]" (e.g., "Buy at ₹15999").
- [ ] **THEN** the right button is the existing "Add to Bag" / "View in Cart" button.
- [ ] **WHEN** I tap the "Add to Bag" button.
- [ ] **THEN** the existing logic for adding the product to the cart is executed.
- [ ] **WHEN** I tap the "Buy at [Product Price]" button.
- [ ] **AND** the product is not already in the cart.
- [ ] **THEN** the product is added to the cart using the selected size, width, and quantity.
- [ ] **AND** I am immediately navigated to the `/checkout` screen.
- [ ] **WHEN** I tap the "Buy at [Product Price]" button.
- [ ] **AND** the product is already in the cart.
- [ ] **THEN** I am immediately navigated to the `/checkout` screen without modifying the cart.
- [ ] **IF** size or width are not selected when "Buy Now" is tapped, **THEN** a toast message "Please select size and width" is displayed.

---

## 3. UI/UX & Design
- **Referenced Screen(s):** `lib/features/products/presentation/screens/product_details_screen.dart`.
- **Layout:** The `Positioned` widget at the bottom of the screen will contain a `Row` with two `Expanded` `ElevatedButton` widgets.
- **Styling:**
    - The "Buy Now" button will have a distinct style, possibly using `ElevatedButton.styleFrom` with a different background color if needed, but for now, we can keep it consistent with the primary theme.
    - The "Add to Bag" button will retain its current styling.
- **Assets:** No new assets are required.

---

## 4. Technical Details

### Affected Files & Features
- **Primary File:** `lib/features/products/presentation/screens/product_details_screen.dart`.

### State Management (Riverpod)
- No new providers are needed.
- The implementation will use the existing `cartControllerProvider` to add the product to the cart.
- The existing `productDetailsProvider` will be used to get the selected size, width, and quantity.

### Routing
- The "Buy Now" button's `onPressed` handler will call `context.go('/checkout')` after ensuring the item is in the cart.

### Logic Flow for "Buy Now"
1.  Check if size and width are selected. If not, show a toast message "Please select size and width" and stop.
2.  Check if the product is already in the cart using `cartController.isInCart(product)`.
3.  If it is **not** in the cart:
    - Call `ref.read(cartControllerProvider.notifier).addProductToCart(...)`.
    - `await` the result.
    - On success, call `context.go('/checkout')`.
4.  If it is **already** in the cart:
    - Call `context.go('/checkout')` directly.

---

## 5. Out of Scope
- This task does not involve any changes to the backend API.
- This task does not alter the checkout flow on the `/checkout` screen itself.
- This does not change the "You might also like" or "Reviews" sections.
