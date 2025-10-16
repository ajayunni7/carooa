# Feature: Vendor Review Reply Fetch

**Date:** 2025-10-16

## 1. User Story
*As a product shopper, I want to view vendor replies to individual reviews so that I can understand how the seller addresses customer feedback.*

---

## 2. Acceptance Criteria
*A checklist of specific, testable requirements that must be met for the feature to be considered complete.*

- [ ] **GIVEN** I am on the `ProductDetailsScreen`
- [ ] **WHEN** I scroll to the `Reviews` section and a review has an associated vendor reply
- [ ] **THEN** I see the reply displayed directly beneath the review content with vendor attribution.
- [ ] The reply block must include the replier identifier (e.g., email or display name) and the reply message. Timestamp is optional and should follow existing style tokens if used.
- [ ] When a review has no reply, no placeholder space should be rendered.
- [ ] When the reply data is loading, the UI should show a lightweight loading state (e.g., shimmer or inline progress indicator) without blocking the entire review list.
- [ ] When the reply fetch fails, the error should be logged and a non-blocking inline message (or silent fail) should default to hiding the reply section for that review.
- [ ] When a reply is successfully fetched, it should be cached in state so that subsequent rebuilds do not re-trigger the request unnecessarily.

---

## 3. UI/UX & Design
*Provide any details about the visual design, user flow, or specific widgets to be used. You can include links to mockups, descriptions, or reference existing screens.*

- **Referenced Screen(s):** Extend the existing `ProductDetailsScreen` review tile presentation.
- **Layout:** Place the reply inside the existing review `Column`, indented using `Padding` or `SizedBox(width)` to differentiate from the reviewer comment. Use a `Row` containing an icon/avatar + reply metadata if available, followed by the reply message in a `Expanded` `Column`.
- **Colors/Styling:** Reuse `AppTextStyles` (e.g., `greybody` or a slightly lighter style) and `AppColors` for subtle background/left border (e.g., `AppColors.primary` with low opacity) to distinguish replies.
- **Assets:** No new assets required; reuse existing profile icon if an avatar is shown for the vendor.

---

## 4. Technical Details
*Provide technical specifications needed for implementation. This is crucial for accuracy.*

### Affected Files & Features
*List the primary files, folders, or features that will likely be modified or created.*
- **Feature Directory:** `lib/features/products/`
- **Model(s):** `data/models/review_model.dart` (extend model or create nested reply model)
- **Service(s):** `data/service/review_service.dart` (add GET for replies)
- **Controller/State:** `controller/review_controllder.dart` (or create dedicated provider for replies)
- **Presentation:** `presentation/screens/product_details_screen.dart` (render reply block)

### State Management (Riverpod)
*Describe the state that needs to be managed.*
- **Provider Type:** Consider `FutureProvider.family` or extend existing `ReviewController` to include reply data per review.
- **State Model:** Each reply should contain `id`, `reviewId`, `replier`, `message`, and timestamps. State should expose loading/error/data per review to avoid blocking all reviews.
- **Location:** Define provider(s) in `controller/review_controllder.dart` or create a new controller dedicated to replies if separation is clearer.

### API Endpoints & Data Models
*Provide details for any network requests. This is critical.*
- **Endpoint:** `GET /products/reviews/{reviewId}/reply/`
- **Path Params:** `reviewId` (int) — ID of the review whose reply we need.
- **Success Response (JSON):**
  ```json
  {
    "id": 4,
    "review": 12,
    "replier": "jishnu@gmail.com",
    "message": "It might be damaged product. Consider replacing",
    "created_at": "2025-10-16T05:24:16.270102Z",
    "updated_at": "2025-10-16T05:24:16.270102Z"
  }
  ```
- **Error Response(s) (JSON):**
  ```json
  {
    "detail": "Not found."
  }
  ```
  Or standard API error envelope used by the backend.

### Error Handling
*Describe how different error scenarios should be handled.*
- **Network Error:** Show a silent fallback (no reply UI) and optionally expose a `SnackBar` when debugging; prompt retry via pull-to-refresh.
- **API Error (4xx):** Treat as “no reply available”; log the message for diagnostics.
- **API Error (5xx):** Show a subtle inline error text (e.g., `AppTextStyles.greybody`) indicating the reply could not be loaded.

---

## 5. Out of Scope
*List anything that should NOT be part of this task to avoid scope creep.*

- Posting or editing vendor replies.
- Persisting replies offline or caching them beyond in-memory state.
- Modifying review submission flow or rating aggregation.
