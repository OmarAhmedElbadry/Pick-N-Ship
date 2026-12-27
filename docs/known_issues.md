# Known issues and gaps

What is not built yet, as of the Day 30 closeout. Everything here is either
missing or works only in demo mode; nothing in this file should be read as
production behaviour.

## Pricing

- No pricing engine. Review shows one of two fixed sample amounts from the
  design (EGP 48 regular, EGP 80 faster) and labels it as a demo sample.
- The amount does not depend on distance, package size, weight or time of day.
- There is no breakdown (base fare, distance fee, extra fees, discount), because
  none of those values exist yet.
- The brief requires the final price to come from the backend. Until that
  exists, the app must keep showing the amount as a demo sample only.

## Distance and timing

- No routing and no distance calculation. The app never shows a distance, and
  it must not present a straight-line distance as a driving distance.
- No ETA. Review and Speed say that delivery timing is not estimated, on
  purpose: the design's "about 35 min" and "about 90 min" labels were removed
  because nothing could back them.

## Orders

- No order is created. The confirmation saves one record in
  `InMemoryDeliveryRepository`, as a draft with no rider, scoped to the booking
  flow that created it.
- That record disappears when the flow ends or the app closes. There is no
  order history for a courier booking and no order number.
- Duplicate protection exists only inside one flow: the confirmation service
  returns the first saved record instead of saving a second one.

## Driver side

- No courier driver flow: no assignment, accept, pickup confirmation or
  delivery confirmation.
- The rider home screen belongs to the older shop flow, not to courier jobs.
- A demo record can never reach a driver, because it is saved as a draft and the
  confirmation service only accepts the in-memory repository.

## Tracking

- No real-time tracking. No Socket.IO, no driver location updates, no map
  following a delivery.
- `flutter_map` and `geolocator` are in the project from the shop flow, and the
  courier booking flow does not use them yet.

## Payments

- No payment of any kind: no cash on delivery, no online payment, no provider
  configured.

## Authentication

- Login, OTP and profile screens exist, but OTP verification is not wired to a
  backend and demo mode does not authenticate anyone.
- No secure token storage or refresh.

## Localisation

- English only. No Arabic, no right-to-left layout.

## Firestore

- `lib/services/firestore_delivery_repository.dart`, `firestore.rules` and
  `firestore.indexes.json` are in the repo, and the rules are covered by tests
  against the local emulator.
- No Firebase project is configured, `lib/firebase_options.dart` is not
  committed, and the screens never read or write production Firestore.

## Build and release

- No Android release build has been generated or tested.
- No deployment of any kind.

## Stack differences from the brief

- The brief asks for Riverpod, Dio, Socket.IO, Freezed and Google Maps. This
  project uses Provider, `go_router` and `flutter_map`, and has no networking
  layer yet. The plan agreed on 2026-11-28 was to keep reshaping the existing
  repository instead of starting over.

## Documentation

- `docs/api_contract.md` and `docs/testing_checklist.md` are still missing.
