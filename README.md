# Pick-N-Ship

Pick-N-Ship is a Flutter app for on-demand courier delivery. A customer picks a pickup point and a drop-off point, enters sender, recipient and package details, gets a price estimate, and confirms the request. A company driver then collects the package and delivers it, with live tracking.

## Status

Work in progress. The project started as a multi-shop delivery app (shops, products, cart, riders, admin) and is being reshaped step by step into a courier app. Today:

- Customer login with phone and OTP screens, profile setup.
- A courier booking flow in demo mode: pickup, drop-off, parcel, service tier and review, ending in a saved local demo record.
- Shop browsing, cart, checkout, order history and order tracking (the older shop flow, still present).
- A rider home screen and an admin dashboard.
- Demo mode with bundled sample data, so the app runs without a backend.

The courier flow prices nothing live, creates no real order, calls no driver, takes no payment and is deployed nowhere. "What the demo does and does not do" below lists the limits.

Planned courier work is tracked in `docs/development_log.md` as it lands.

## Stack

- Flutter and Dart
- Provider for state management
- go_router for navigation
- Firebase Auth, Cloud Firestore and Firebase Messaging
- flutter_map (OpenStreetMap) and geolocator for maps and location

## Project layout

```
lib/
  config/     router, theme, demo data
  models/     data models (order, product, shop, user, cart item)
  providers/  Provider state classes
  screens/    auth, customer, rider, admin screens
  services/   Firebase and device services
  utils/      helpers
  widgets/    shared widgets
```

## Running the app

Demo mode is on by default. It uses sample data only and talks to no backend.

```
flutter pub get
flutter run
```

To run against Firebase, add your own Firebase configuration (`lib/firebase_options.dart`, generated with FlutterFire) and turn demo mode off:

```
flutter run --dart-define=DEMO_MODE=false
```

### Try the courier demo

Demo mode is on by default, so `flutter run` is enough.

1. On customer Home, tap "Send a parcel". That card only appears in demo mode.
2. Fill in Pickup, then Drop-off, then the parcel details, then choose a service tier.
3. Review lists both addresses, the parcel, the tier and a demo amount: EGP 48 for the regular tier and EGP 80 for the faster one.
4. Tap "Confirm demo booking". The screen then shows the saved demo record, and tapping again does not save a second one.

The draft and the saved record live in memory for that one booking flow. Going back to Home and starting again gives a fresh draft, and nothing survives closing the app.

### What the demo does and does not do

Works offline in demo mode:

- The five booking steps, each with its own validation, and Back keeping what was already typed.
- One saved record per booking flow at the demo amount, with no rider assigned.

Not built, and not faked to look real:

- Live pricing. The brief requires the final price from the backend; the two amounts above are samples from the design, not tariffs, and the screen labels them as demo.
- Real orders and order history. The Firestore repository, rules and indexes are in the repo, but nothing in the app points at a real project, and the screens never read or write production Firestore.
- Driver dispatch and tracking for a courier booking. The rider screens still belong to the older shop flow.
- Payment of any kind.
- Deployment. There is no released build.

## Roadmap

1. Courier delivery model and repository layer.
2. Booking flow: pickup, drop-off, contacts, package, speed, price, confirm.
3. Order tracking and delivery confirmation with a photo and a recipient code.
4. Driver screens: online status, requests, active delivery, earnings.
5. Arabic and English with right-to-left layout.
6. Tests and docs for each step.
