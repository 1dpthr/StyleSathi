# Style Sathi Customer

Flutter customer application for Style Sathi. The currently implemented slice
covers Home, Search, Product Details, and an in-memory Cart.

## Run locally

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

## Current limitations

- Catalogue data is local mock data.
- Product artwork is generated placeholder content.
- The cart is cleared when the app restarts.
- Account, checkout, orders, payments, and virtual try-on are not connected.
- Seller and Admin experiences are role-gated areas inside this application.

Do not treat placeholder pricing, tax, shipping, or checkout behavior as a
production business rule. The repository-level production roadmap documents
the required implementation sequence and release gates.
