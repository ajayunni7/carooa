# Feature: Direct "Buy Now" Flow

**Date:** 2025-09-22

## 1. User Story
*As a user, I want to click a "Buy Now" button on the product details page and be taken directly to the checkout page for that single item, so I can purchase it quickly without modifying my existing cart.*

---

## 2. Acceptance Criteria
- [ ] **GIVEN** I am on the `Product Details Screen`.
- [ ] **THEN** the button previously labeled "Buy at [Price]" is now labeled "Buy Now".
- [ ] **WHEN** I select a quantity and tap the "Buy Now" button.
- [ ] **THEN** I am navigated to the `/checkout` screen.
- [ ] **AND** the item does **NOT** get added to the main shopping cart.
- [ ] **THEN** the checkout screen displays the single product from the product page with the selected quantity.
- [ ] **THEN** I can complete the order for that single item.
- [ ] **THEN** the existing flow of adding items to the cart and checking out from the cart remains unchanged and unaffected.
- [ ] **IF** required options (like size or color) are not selected when "Buy Now" is tapped, **THEN** a toast message "Please select all options" is displayed.

---

## 3. UI/UX & Design
- **Referenced Screen(s):** `lib/features/products/presentation/screens/product_details_screen.dart`, `lib/features/checkout/presentation/screens/checkout_screen.dart`.
- **Layout:**
    - In `product_details_screen.dart`, the `ElevatedButton` text will be changed from "Buy at..." to "Buy Now".
    - The `checkout_screen.dart` will be adapted to conditionally display order details from either the main cart or from data passed directly via navigation for the "Buy Now" flow.
- **Styling:** No major styling changes. The "Buy Now" button will adopt the existing theme.
- **Assets:** No new assets are required.

---

## 4. Technical Details

### Affected Files & Features
- **`lib/features/products/presentation/screens/product_details_screen.dart`**: Modify the "Buy Now" button logic to navigate with product data.
- **`lib/features/checkout/presentation/screens/checkout_screen.dart`**: Modify the screen to handle two sources of data: the cart (default) and a single product passed via `GoRouter`'s `extra` parameter.
- **`lib/features/checkout/presentation/controllers/checkout_controller.dart`**: The controller will need a new method to handle placing an order for a single item that is not in the cart.
- **`lib/routing/app_router.dart`**: The `/checkout` route definition itself doesn't need to change, as the data will be passed via the `extra` parameter, not the URL path.

### State Management (Riverpod)
- The `checkout_screen.dart` will be refactored to be "mode-aware".
- It will determine its mode (either "cart checkout" or "buy now checkout") by inspecting `GoRouterState.of(context).extra`.
- If `extra` contains a `product` and `quantity`, it will operate in "buy now" mode.
- If `extra` is null, it will operate in "cart checkout" mode, pulling data from the `cartControllerProvider` as it does currently.
- A new method in `checkout_controller.dart`, like `placeSingleProductOrder`, will be created to handle the API call for the "Buy Now" flow.

### Logic Flow for "Buy Now" Button
1.  In `product_details_screen.dart`, inside the `onPressed` handler for the "Buy Now" button:
2.  Validate that all necessary product options (e.g., size, color) and quantity are selected. If not, show a toast and stop.
3.  Get the `Product` object and the selected `quantity`.
4.  Navigate using `go_router`: `context.go('/checkout', extra: {'product': product, 'quantity': quantity});`

### Logic Flow for Checkout Screen
1.  In `checkout_screen.dart`, within the `build` method, check for the data source:
    ```dart
    final extra = GoRouterState.of(context).extra as Map<String, dynamic>?;
    final isBuyNow = extra != null && extra.containsKey('product');

    if (isBuyNow) {
      // Use the product and quantity from 'extra' to build the UI.
      final product = extra['product'] as Product;
      final quantity = extra['quantity'] as int;
      // ...
    } else {
      // Use the cart data from the cartProvider to build the UI.
      // ...
    }
    ```
2.  The "Place Order" button's `onPressed` handler will also be conditional:
    - If `isBuyNow`, it will call the new `placeSingleProductOrder` method in the `checkout_controller`.
    - If not, it will call the existing `placeOrder` method that works with the cart.

---

## 5. Out of Scope
- This task does not involve any changes to the backend API. The existing checkout endpoint will be used, but the request will be constructed manually for the single item.
- This task does not alter the UI or logic of the shopping cart screen (`/cart`).
- The "Add to Bag" functionality remains completely unchanged.
