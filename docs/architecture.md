# Architecture

## Layers

- `lib/models`: plain data classes. They map to Firestore documents.
- `lib/services`: talk to Firebase and the device (auth, location, notifications, orders).
- `lib/providers`: Provider `ChangeNotifier` classes. Screens read state from here and call services through them.
- `lib/screens` and `lib/widgets`: UI only. No business rules inside screens.
- `lib/config`: router, theme, demo data.

## Demo mode vs real mode

`DemoData.isDemoMode` is set from `--dart-define=DEMO_MODE` (default `true`).

- Demo mode: no Firebase. Data comes from `lib/config/demo_data.dart`. This is mock data, not a real backend.
- Real mode: Firebase is initialised and services use Firestore.

Rule: new features must not mix the two. Mock data stays behind the demo flag.

## Direction

The app is moving from a shop delivery flow to a courier flow:

1. Add a courier `DeliveryOrder` model next to the existing `OrderModel`.
2. Put data access behind a repository interface, with a Firestore implementation and a labelled mock one.
3. Build the booking flow on top of that repository.
4. The final price must come from the backend. The app only shows an estimate it was given.

## Order status (current shop flow)

`pending` -> `confirmed` -> `assigned` -> `picked_up` -> `in_transit` -> `delivered`, or `cancelled`.
