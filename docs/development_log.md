# Development log

One entry per change. Newest first.

## 2026-12-16

- Added the "Send a parcel" demo card to customer Home. It opens Pickup without creating a delivery.
- Added a widget test that starts at Home, taps through all five steps, and checks both addresses, the parcel size and the speed on Review. The Flutter suite passed 41/41.

## 2026-12-15

- Saving the delivery speed now opens Review. A widget test checks that the chosen speed and the earlier booking details appear there, and that Back returns to Speed with the choice intact.

## 2026-12-14

- Saving the parcel now opens Speed with a summary of its size and destination. A widget test covers the transition, description trimming, and going back to Parcel.

## 2026-12-13

- Saving a valid drop-off now opens Parcel. A widget test checks that a blank address is refused, both addresses appear on Parcel, and Back keeps the drop-off address.

## 2026-12-12

- Saving a valid pickup now opens Drop-off. A widget test covers the missing-address guard and going back without losing the pickup address.

## 2026-12-11

- Registered Pickup, Drop-off, Parcel, Speed, and Review in go_router. The booking shell gives the five steps one shared in-memory draft. Added widget coverage for the routes and the shared draft.

## 2026-12-10

- Added Review, a read-only summary of the draft. Pricing is not wired, and the confirmation button is disabled.
- Extended the draft tests for parcel, speed, and scheduled time, then restored the complete test file after an incomplete edit.

## 2026-12-09

- Added Parcel and Speed. Parcel captures the size and optional description; Speed offers Standard and Express. The new screens work with the in-memory draft.

## 2026-12-08

- Added `lib/screens/customer/booking_dropoff_screen.dart`: the drop-off step, with the address, the person receiving the parcel, a phone number and notes for the driver, plus a summary of the pickup saved in the previous step so a wrong address is caught early.
- The screen refuses to continue without a drop-off address and saves a `DeliveryStop` into `BookingDraftProvider`. Nothing leaves the device: the demo store is still the only storage the screens touch.

## 2026-12-07

- Added `test/providers/booking_draft_provider_test.dart`: eight tests for the draft order (empty start, pickup and drop-off, readiness and missing steps, package and speed, reset, and the guarded `toDeliveryOrder`). The suite is 30/30 passing on Flutter 3.44.9.
- Added `lib/screens/customer/booking_pickup_screen.dart`: the first booking screen (pickup address, who hands the parcel over, a phone number, notes), writing a `DeliveryStop` into `BookingDraftProvider` and saying on screen that the booking stays on the device in demo mode.

## 2026-12-06

- Added `lib/providers/booking_draft_provider.dart`: holds the booking being filled in (pickup, drop-off, package, speed, scheduled time) and turns it into a `DeliveryOrder` once both stops are there.
- Filled in the missing Dec 3, Dec 4 and Dec 5 entries in this log.

## 2026-12-05

- Added `firebase.json` (points Firestore at the committed rules and indexes, emulator UI off) and `firestore.indexes.json` (the composite index the customer query needs: customerId ascending, createdAt descending).
- A fresh clone boots the emulator from that config and the rules tests run 19/19. The emulator does not enforce indexes, so the index is checked against the query by reading, not by a test.

## 2026-12-04

- Added `firestore.rules`: a delivery is readable by the customer who booked it and by the driver carrying it, only the customer can create one (for themselves, with no driver, before it moves), a driver can accept a searching job, the assigned driver can move it along, and deletes are closed.
- Added `test/firestore/rules.test.js`: nineteen checks against the local emulator with four synthetic users, covering both the allowed and the refused cases.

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
- The courier side has its data model (`DeliveryOrder`) and a storage boundary (`DeliveryRepository`), with a tested in-memory demo implementation and an untested Firestore one. Firestore rules, config and their emulator tests are in place; nothing points at a real project.
- The demo booking flow is reachable from Home and runs from Pickup through Review. Booking data lives in the in-memory draft; no booking is created and no driver is contacted.

## Next

- Show a demo price on Review, then add a confirmation step that uses only the in-memory demo store. Keep production Firestore and deployment out of this flow.
- Align the theme palette with the reference screens.
