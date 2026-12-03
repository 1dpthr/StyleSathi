# Style Sathi — Software Architecture & Design

**Document version:** 1.0  
**Prepared:** 3 October 2026  
**System:** Unified role-aware Flutter commerce and virtual try-on application

## 1. Purpose

This document defines the current software architecture, important design
decisions, runtime behavior, extension boundaries, data model, security
considerations, and recommended target architecture for Style Sathi.

The present implementation is a tested local prototype with Firebase
Authentication. It is intentionally designed so persistent repositories and
external providers can replace local adapters without splitting the product
into separate customer, seller, and administrator applications.

## 2. Architectural goals

- One installable application with role-aware experiences
- Consistent customer, seller, and administrator design language
- Testable business behavior without network dependencies
- Clear boundaries for database, storage, payment, shipping, and AI providers
- Minimum coupling between screens and state
- Safe handling of personal photos in the local try-on workflow
- Incremental migration from local prototype to production services

## 3. System context

### 3.1 Current context

```text
User
  |
  v
Unified Flutter Application
  |-- Firebase Authentication
  |-- Firebase platform configuration
  |-- Device camera / photo gallery
  |-- Local product repository
  `-- In-memory application controllers
```

### 3.2 Target production context

```text
Customer / Seller / Administrator
                |
                v
       Unified Flutter Application
                |
        Authenticated API boundary
        /       |        |       \
 Identity   Commerce   Media   Try-On Orchestrator
    |          |         |          |
 Firebase   Database   Storage   Approved AI Provider
    |          |         |          |
    `------ Audit / Events / Monitoring --------'
                |
       Payment and Shipping Providers
```

## 4. Architecture style

The client uses a pragmatic layered, controller-driven architecture:

1. **Presentation layer** — screens, widgets, navigation, form validation, and
   user feedback.
2. **Application state layer** — `ChangeNotifier` controllers implement local
   use cases and state transitions.
3. **Scope layer** — typed `InheritedNotifier` scopes expose controllers to the
   widget tree without global service locators.
4. **Domain model layer** — products, cart items, orders, profiles, and try-on
   items.
5. **Data/integration layer** — local product repository, Firebase
   Authentication, Firebase configuration, Storage initialization, and device
   image picker.

This is not a full clean-architecture implementation. For the current project
size it avoids unnecessary abstraction while preserving clear replacement
points for production repositories and provider gateways.

## 5. Repository and module structure

```text
StyleSathi/
  apps/
    customer/
      lib/
        core/       Theme, colours, and formatting
        data/       Product repository and local catalogue
        models/     Domain entities and value objects
        screens/    Feature pages and flows
        shell/      Five-tab application shell
        state/      Controllers and inherited scopes
        widgets/    Reusable visual components
        main.dart   Firebase startup, scopes, auth boundary, app root
      test/         Unit and widget tests
      android/      Android runner and Firebase platform files
      ios/          iOS runner and Firebase platform files
      web/          Web runner
  docs/             Requirements, roadmap, status, and architecture
```

Although the directory remains named `customer`, it is the only application
and contains customer, seller, and administrator experiences.

## 6. Application composition and dependency flow

`main.dart` performs framework and Firebase initialization, reads the existing
Firebase user, constructs long-lived controllers, and builds the scope tree.

```text
CommunityScope
  `-- MarketplaceScope
       `-- OrderScope
            `-- CartScope
                 `-- AccountScope
                      `-- MaterialApp
                           |-- CustomerEntryFlow
                           `-- AppShell
```

Rules:

- UI reads reactive state with `Scope.of(context)`.
- Event handlers perform non-reactive actions with `Scope.read(context)`.
- Controllers own mutations and call `notifyListeners`.
- Screens do not directly mutate controller-owned collections.
- Exposed collections are unmodifiable views.
- The product repository is injected into the app for deterministic tests.

## 7. Navigation design

`AppShell` owns the five persistent destinations in an `IndexedStack`:

1. Home
2. Search
3. Camera / Virtual Try-On
4. Cart
5. Account

The `IndexedStack` preserves tab scroll and input state. Detail and workflow
pages use `Navigator.push`, including:

- Product details
- Checkout
- Orders and tracking
- Account details and preferences
- Wishlist and recently viewed
- Seller portal
- Administrator console
- Reviews, support, and invoices

Opening a product records the product ID in the community controller before
navigating to the product detail page.

## 8. Authentication and role design

### 8.1 Authentication

Firebase Authentication is initialized at startup. The app supports:

- Email/password account creation
- Email/password sign-in
- Existing-session restoration
- Sign-out
- Friendly mapping of common Firebase authentication failures

Automated tests can disable Firebase and use a local authentication callback.

### 8.2 Roles

All authenticated accounts begin as customers. Seller capability is an
additional state managed by `MarketplaceController`:

```text
notRegistered -> pending -> active
                    |          |
                    v          v
                 rejected   suspended
```

The administrator console is visible when the signed-in profile email matches
`STYLE_SATHI_ADMIN_EMAIL`. The default is the project-owner email supplied
during development.

### 8.3 Production role requirement

Email matching and local seller status are presentation-level controls only.
Production must use server-issued claims or server-side role records and
enforce authorization in every privileged database/API operation.

Recommended claims:

```text
role: customer | admin
sellerId: optional immutable seller identifier
sellerStatus: pending | active | suspended | rejected
```

## 9. Domain model

### 9.1 Product

Key fields:

- `id`, `name`, `category`, `description`
- `pricePkr`
- size options with stock
- colour options
- rating and review count
- placeholder colours and icon

### 9.2 Cart item

A cart line combines:

- Product
- Selected size
- Selected colour
- Quantity

Its identity is variant-aware so the same product in two sizes or colours
creates separate lines, while the same variant merges quantities.

### 9.3 Customer order

An order contains:

- Order ID and creation time
- Immutable line snapshots
- Shipping address
- Payment choice
- Shipping label and amount
- Subtotal and total
- Mutable order status

Supported local statuses:

```text
processing
packed
shipped
delivered
cancellationRequested
returnRequested
cancelled
refunded
```

### 9.4 Seller listing

Fields:

- Name, SKU, price, and stock
- Sizes and colours
- Discount percentage
- Active/inactive state
- Approved/pending moderation state

### 9.5 Review and support

Reviews include product ID, author, rating, comment, and approval state.
Support messages include text, sender type, and timestamp.

### 9.6 Try-on state

Try-on state contains:

- Optional selected person image bytes
- Demo-model state
- Selected item category/preset
- Offset, scale, rotation, opacity, colour, and visibility
- Before/after comparison state
- Session saved-look count

Transforms are clamped to bounded values to prevent unusable editor states.

## 10. Controller responsibilities

| Controller | Responsibility |
| --- | --- |
| `AccountController` | Profile, wishlist, address, payment preference, notifications, and virtual-body settings |
| `CartController` | Variant-aware lines, stock limits, quantity, removal, shipping, and totals |
| `OrderController` | Local order creation, cancellation/return requests, and administrator resolution |
| `ProductSearchController` | Search query, category filters, reset, and filter state |
| `TryOnController` | Person image, presets, overlay transforms, comparison, and saved looks |
| `MarketplaceController` | Seller application/status, listings, discounts, sales, moderation, and audit log |
| `CommunityController` | Reviews, moderation, support messages, and recently viewed IDs |

## 11. Key runtime flows

### 11.1 Sign-in

```text
Credentials submitted
  -> Firebase Authentication
  -> Error mapping or authenticated user
  -> Local profile update
  -> AppShell
```

### 11.2 Browse to order

```text
Home/Search
  -> Product Details
  -> Select size and colour
  -> Add to Cart
  -> Shipping Information
  -> Payment Choice
  -> Review Order
  -> Create local CustomerOrder
  -> Clear Cart
  -> Confirmation / Tracking / Invoice
```

### 11.3 Seller registration and listing

```text
Customer Account
  -> Become a Seller
  -> Submit store and business ID
  -> Pending
  -> Admin approves
  -> Seller Dashboard
  -> Submit listing
  -> Admin approves product
```

### 11.4 Review moderation

```text
Customer submits review
  -> Pending review entry
  -> Admin moderation
  -> Approved review becomes visible
     or rejected review is removed
```

### 11.5 Try-on

```text
Select product or Camera tab
  -> Consent
  -> Camera / Gallery / Demo Model
  -> Category preset
  -> Manual transform and styling
  -> Before/After
  -> Session save
```

## 12. Try-on design

The local editor is privacy-first:

- Consent is requested before personal photo access.
- Images are decoded and retained in memory for the active session.
- No automatic upload occurs.
- Picker errors are converted to recoverable UI messages.
- A demo model supports testing without device permissions.

The overlay model provides deterministic behavior without pretending to be an
AI fit model. A production AI integration should sit behind a
`TryOnGateway`-style boundary:

```text
createJob(personImage, garmentAsset, consentToken) -> jobId
getJob(jobId) -> queued | processing | completed | failed
deleteAssets(jobId) -> confirmation
```

The provider adapter must implement timeout, cancellation, retry,
idempotency, deletion, content safety, and audit events.

## 13. Data persistence target design

Recommended repository interfaces:

```text
ProductRepository
CartRepository
OrderRepository
ProfileRepository
SellerRepository
ReviewRepository
SupportRepository
AuditRepository
```

Recommended initial collections:

```text
users/{uid}
sellers/{sellerId}
products/{productId}
products/{productId}/variants/{variantId}
orders/{orderId}
reviews/{reviewId}
supportThreads/{threadId}/messages/{messageId}
auditEvents/{eventId}
```

Important rules:

- Prices, discounts, shipping, tax, and payable totals are calculated on a
  trusted backend.
- Orders contain immutable product and price snapshots.
- Inventory mutation uses transactions or reservation records.
- Payment and provider webhooks are idempotent.
- Audit entries are append-only and written by trusted services.
- Client queries are scoped to the authenticated user or seller.

## 14. External integration boundaries

### 14.1 Firebase

Currently used:

- Core initialization
- Authentication
- Storage service initialization
- Generated platform options

Production additions:

- Environment-specific projects
- Firestore or approved database
- Least-privilege Security Rules
- App Check
- Custom claims or server role service
- Storage upload validation and lifecycle rules

### 14.2 Payment gateway

The client should request a server-created payment intent/session. Sensitive
amount calculation and payment confirmation must not be trusted to the client.
Webhooks should drive authoritative payment and refund state.

### 14.3 Shipping gateway

The server should quote rates, create shipments, store provider identifiers,
and translate provider events into internal order states.

### 14.4 AI try-on gateway

The app should upload consented inputs through time-limited URLs, create a job,
poll or subscribe to status, display the result, and expose deletion. Original
and generated assets need documented retention.

## 15. Security architecture

### 15.1 Current protections

- Firebase handles password credentials.
- No credentials are stored in application source.
- Personal try-on images are not uploaded by the current editor.
- Controller collections are not directly mutable by UI callers.
- Admin email is injected through a Dart environment definition.

### 15.2 Required production controls

- Server-side authorization for every seller/admin mutation
- Firestore/Storage rules tested with emulator suites
- App Check and abuse/rate controls
- Secret storage outside source control
- Short-lived upload/download URLs
- Input validation on server and client
- Immutable, append-only audit events
- Payment webhook signature verification
- Data encryption, retention, deletion, and incident processes
- Dependency and mobile application security scanning

### 15.3 Trust boundaries

The Flutter client is untrusted. It may improve usability with validation but
must not be the authority for:

- Role approval
- Product approval
- Inventory
- Prices and discounts
- Tax and shipping totals
- Payment state
- Refunds and payouts
- Audit records

## 16. Error handling and resilience

Current approach:

- Form-level validation
- Snackbar confirmation and recoverable errors
- Empty states for lists
- Firebase exception mapping
- Stock and transform bounds
- No-op protection for invalid controller operations

Production additions:

- Typed repository failures
- Retry only for safe/idempotent requests
- Offline and stale-data indicators
- Loading, timeout, and partial-failure states
- Crash reporting and correlation IDs
- Provider circuit breakers on the backend

## 17. Testing strategy

Current automated suite:

- Controller unit tests for calculations and transitions
- Widget tests for critical customer journeys
- Tests run without external services through dependency injection and local
  authentication mode

Current gate:

```text
flutter analyze
flutter test
flutter build web --release
```

Production test pyramid:

1. Unit tests for domain rules and adapters
2. Widget tests for forms, navigation, permissions, and responsive states
3. Firebase emulator tests for rules and repository behavior
4. API contract tests for payments, shipping, and AI
5. End-to-end tests on staging
6. Physical-device camera/gallery and accessibility tests
7. Visual regression tests against approved designs
8. Load, security, backup, restore, and failure-recovery exercises

## 18. Performance and accessibility

Current design choices:

- `IndexedStack` preserves tab state and avoids rebuilding navigation roots.
- List/grid builders lazily create repeated items.
- Controllers notify only after state changes.
- Release builds tree-shake unused icon glyphs.
- Scrollable pages reduce small-screen overflow risk.

Required acceptance work:

- Image caching, thumbnails, and pagination for real catalogues
- Search indexes and bounded queries
- Memory profiling for large images
- Semantic labels and screen-reader audit
- Text scaling, contrast, focus order, and touch-target checks
- Low-end Android and poor-network performance testing

## 19. Deployment architecture

Recommended environments:

```text
development -> staging -> production
```

Each environment should have separate Firebase configuration, databases,
storage, provider credentials, monitoring, and access control.

Recommended CI stages:

1. Dependency restore
2. Formatting check
3. Static analysis
4. Unit and widget tests
5. Firebase rules tests
6. Web and Android/iOS builds
7. Security and dependency scans
8. Staging deployment and smoke test
9. Manual production approval
10. Signed release, monitoring, and rollback readiness

## 20. Architecture decisions

### ADR-001: One role-aware application

**Decision:** Customer, seller, and administrator interfaces remain in one app.  
**Reason:** The product requirement allows any customer to become a seller and
requires administrator access in the same application.  
**Consequence:** Navigation and permissions are role-aware; server
authorization becomes mandatory before production.

### ADR-002: Controller-driven local state

**Decision:** Use focused `ChangeNotifier` controllers and typed scopes.  
**Reason:** The current state is small, testable, dependency-light, and easy to
replace at repository boundaries.  
**Consequence:** Persistence and cross-device synchronization are deferred.

### ADR-003: Firebase Authentication

**Decision:** Use Firebase for identity.  
**Reason:** A Firebase project was supplied and FlutterFire supports target
platforms.  
**Consequence:** Production must add environment separation, claims, rules,
account recovery, verification policy, and operational ownership.

### ADR-004: Local try-on editor before provider selection

**Decision:** Deliver a deterministic manual overlay editor without making AI
accuracy claims.  
**Reason:** No AI provider, dataset, privacy contract, or accuracy criterion was
available.  
**Consequence:** Photorealistic try-on remains an explicit external integration.

### ADR-005: External financial behavior is not fabricated

**Decision:** Keep payments, refunds, tax, shipping, and payouts demonstrative.  
**Reason:** Provider credentials and business policies are required for safe,
correct implementation.  
**Consequence:** No real money movement occurs in the current app.

## 21. Evolution plan

### Phase A — Backend foundation

- Define interfaces and DTOs
- Add environment configuration
- Implement user, seller, product, and review persistence
- Add claims and Security Rules

### Phase B — Commerce authority

- Move totals and inventory to trusted services
- Add order state machine and idempotent commands
- Integrate shipping and payment gateways
- Add webhooks, refunds, commissions, and payouts

### Phase C — AI try-on

- Select provider and consent policy
- Implement asynchronous job gateway
- Add garment preprocessing and quality checks
- Validate accuracy and deletion behavior

### Phase D — Operations and release

- Monitoring, analytics, and support tooling
- CI/CD, signing, staging, rollback, and backups
- Accessibility, device, security, and visual acceptance
- Legal and store readiness

## 22. Final engineering constraints

- Do not duplicate this repository into separate seller or admin applications.
- Do not authorize privileged actions using client state alone.
- Do not calculate payable totals only on the device.
- Do not store secrets, private keys, or merchant credentials in Flutter code.
- Do not claim universal or error-free AI try-on without measurable evidence.
- Do not upload personal photos without explicit consent and deletion controls.
- Preserve current automated gates while integrating each external service.
