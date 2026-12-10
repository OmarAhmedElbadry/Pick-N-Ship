import 'package:flutter_test/flutter_test.dart';

import 'package:picknship/models/delivery_order.dart';
import 'package:picknship/providers/booking_draft_provider.dart';

const pickup = DeliveryStop(
  address: '12 El Geish St, Suez',
  contactName: 'Omar',
  contactPhone: '01000000000',
);

const dropoff = DeliveryStop(
  address: '5 Corniche El Nil, Cairo',
  contactName: 'Mona',
  contactPhone: '01111111111',
);

void main() {
  group('an empty draft', () {
    test('is not ready and asks for both stops', () {
      final draft = BookingDraftProvider();

      expect(draft.isReady, isFalse);
      expect(draft.missingSteps, [BookingStep.pickup, BookingStep.dropoff]);
      expect(draft.pickup, isNull);
      expect(draft.dropoff, isNull);
    });

import 'package:picknship/models/delivery_order.dart';
import 'package:picknship/providers/booking_draft_provider.dart';

const pickup = DeliveryStop(
  address: '12 El Geish St, Suez',
  contactName: 'Omar',
  contactPhone: '01000000000',
);

const dropoff = DeliveryStop(
  address: '5 Corniche El Nil, Cairo',
  contactName: 'Mona',
  contactPhone: '01111111111',
);

void main() {
  group('an empty draft', () {
    test('is not ready and asks for both stops', () {
      final draft = BookingDraftProvider();

      expect(draft.isReady, isFalse);
      expect(draft.missingSteps, [BookingStep.pickup, BookingStep.dropoff]);
      expect(draft.pickup, isNull);
      expect(draft.dropoff, isNull);
    });

    test('refuses to build an order', () {
      final draft = BookingDraftProvider();

      expect(
        () => draft.toDeliveryOrder(id: 'dlv-1', customerId: 'user-1'),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('filling the draft', () {
    test('one stop leaves the other one missing', () {
      final draft = BookingDraftProvider()..setPickup(pickup);

      expect(draft.isReady, isFalse);
      expect(draft.missingSteps, [BookingStep.dropoff]);
    });

    test('two stops make it ready', () {
      final draft = BookingDraftProvider()
        ..setPickup(pickup)
        ..setDropoff(dropoff);

      expect(draft.isReady, isTrue);
      expect(draft.missingSteps, isEmpty);
    });

    test('tells listeners about every change', () {
      final draft = BookingDraftProvider();
      var notifications = 0;
      draft.addListener(() => notifications += 1);

      draft
        ..setPickup(pickup)
        ..setDropoff(dropoff)
        ..setPackage(size: PackageSize.large, description: 'A chair')
        ..setSpeed(DeliverySpeed.express)
        ..setScheduledFor(DateTime(2026, 12, 8, 10));

      expect(notifications, 5);
    });
  });

  group('toDeliveryOrder', () {
    test('builds a searching delivery from the draft', () {
      final draft = BookingDraftProvider()
        ..setPickup(pickup)
        ..setDropoff(dropoff)
        ..setPackage(size: PackageSize.large, description: 'A chair')
        ..setSpeed(DeliverySpeed.express)
        ..setScheduledFor(DateTime(2026, 12, 8, 10));

      final order = draft.toDeliveryOrder(
        id: 'dlv-9',
        customerId: 'user-1',
        deliveryFee: 70,
      );

      expect(order.id, 'dlv-9');
      expect(order.customerId, 'user-1');
      expect(order.pickup.address, pickup.address);
      expect(order.dropoff.contactPhone, dropoff.contactPhone);
      expect(order.packageSize, PackageSize.large);
      expect(order.packageDescription, 'A chair');
      expect(order.speed, DeliverySpeed.express);
      expect(order.status, DeliveryStatus.searching);
      expect(order.deliveryFee, 70);
      expect(order.riderId, isNull);
      expect(order.scheduledFor, DateTime(2026, 12, 8, 10));
    });

    test('defaults to a small parcel at standard speed for now', () {
      final draft = BookingDraftProvider()
        ..setPickup(pickup)
        ..setDropoff(dropoff);

      final order = draft.toDeliveryOrder(id: 'dlv-2', customerId: 'user-1');

      expect(order.packageSize, PackageSize.small);
      expect(order.speed, DeliverySpeed.standard);
      expect(order.deliveryFee, 0);
      expect(order.scheduledFor, isNull);
    });
  });

  group('reset', () {
    test('empties the draft again', () {
      final draft = BookingDraftProvider()
        ..setPickup(pickup)
        ..setDropoff(dropoff)
        ..setPackage(size: PackageSize.medium, description: 'Papers')
        ..setSpeed(DeliverySpeed.express)
        ..setScheduledFor(DateTime(2026, 12, 8, 10));

      draft.reset();

      expect(draft.isReady, isFalse);
      expect(draft.missingSteps, [BookingStep.pickup, BookingStep.dropoff]);
      expect(draft.packageSize, PackageSize.small);
      expect(draft.packageDescription, '');
      expect(draft.speed, DeliverySpeed.standard);
      expect(draft.scheduledFor, isNull);
    });
  });
  group('package, speed and time', () {
    test('changing the description keeps the size', () {
      final draft = BookingDraftProvider()
        ..setPackage(size: PackageSize.medium)
        ..setPackage(description: 'Two books');

      expect(draft.packageSize, PackageSize.medium);
      expect(draft.packageDescription, 'Two books');
    });

    test('changing the size keeps the description', () {
      final draft = BookingDraftProvider()
        ..setPackage(size: PackageSize.medium, description: 'Two books')
        ..setPackage(size: PackageSize.large);

      expect(draft.packageSize, PackageSize.large);
      expect(draft.packageDescription, 'Two books');
    });

    test('switches between standard and express', () {
      final draft = BookingDraftProvider();

      expect(draft.speed, DeliverySpeed.standard);
      draft.setSpeed(DeliverySpeed.express);
      expect(draft.speed, DeliverySpeed.express);
      draft.setSpeed(DeliverySpeed.standard);
      expect(draft.speed, DeliverySpeed.standard);
    });

    test('can book for later and go back to now', () {
      final draft = BookingDraftProvider()..setScheduledFor(DateTime(2026, 12, 12, 9));
      expect(draft.scheduledFor, DateTime(2026, 12, 12, 9));

      draft.setScheduledFor(null);
      expect(draft.scheduledFor, isNull);
    });
  });
}
