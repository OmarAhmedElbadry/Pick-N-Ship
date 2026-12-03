# Development log

One entry per change. Newest first.

## 2026-12-03

- Added `lib/services/firestore_delivery_repository.dart`: the Firestore implementation of `DeliveryRepository`, storing each delivery as a `/deliveries/{id}` document with the same map shape as the in-memory store. No tests here, because it needs a live Firebase project; the file header lists the composite index and security rules the project still needs.

## 2026-12-02

- Added `test/services/delivery_repository_test.dart`: eleven tests for the in-memory repository (create and duplicate ids, unknown ids, `byCustomer` ordering, `watch`, `assignRider`, `updateStatus`). The suite is 22/22 passing on Flutter 3.44.9.

## 2026-12-01

- Filled in the missing Nov 29 and Nov 30 entries in this log.
- Added `lib/services/delivery_repository.dart`: the `DeliveryRepository` interface plus `InMemoryDeliveryRepository` for demo mode.

## 2026-11-30

- Added `lib/models/delivery_order.dart`: a plain-Dart model for one courier job (pickup and drop-off stops, package size, speed, fee, rider, timestamps) with a guarded status flow.
- Added `test/models/delivery_order_test.dart`: eight tests for the model. The suite is 11/11 passing on Flutter 3.44.9.

## 2026-11-29

- Replaced the default counter test with `formatEgp` unit tests (`test/widget_test.dart`).
- Added `docs/architecture.md`: layers, folder layout, demo-mode rules, and how the courier app will differ from the shop app.

## 2026-11-28

- Rewrote the README: what the app is, current status, stack, layout, how to run in demo mode and against Firebase, roadmap.
- Started this log.

## Where things stand

- The codebase began as a multi-shop delivery app. It is being reshaped into a courier app (pickup, drop-off, package, price, driver, tracking).
- Stack stays as is: Flutter, Provider, go_router, Firebase, flutter_map.
- Demo mode (`DEMO_MODE`, default true) uses bundled sample data. Anything that only works in demo mode is mock data and must stay labelled that way.
- The courier side has its data model (`DeliveryOrder`) and a storage boundary (`DeliveryRepository`), with a tested in-memory demo implementation and an untested Firestore one. Nothing is wired into a screen yet.

## Next

- Wire the repository in: demo mode uses the in-memory store, otherwise Firestore, and the screen says which one it is using.
- Align the theme palette with the reference screens.
- Build the customer booking flow: pickup and drop-off, contacts, package, speed, review, confirm.
