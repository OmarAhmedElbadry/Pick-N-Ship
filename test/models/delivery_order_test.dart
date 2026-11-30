import 'package:flutter_test/flutter_test.dart';

import 'package:picknship/models/delivery_order.dart';

DeliveryOrder buildOrder({DeliveryStatus status = DeliveryStatus.draft}) {
  return DeliveryOrder(
    id: 'dlv-1',
    customerId: 'user-1',
    pickup: const DeliveryStop(
      address: '12 El Geish St, Suez',
      contactName: 'Omar',
      contactPhone: '01000000000',
      notes: 'Ground floor',
      latitude: 29.9668,
      longitude: 32.5498,
    ),
    dropoff: const DeliveryStop(
      address: '5 Corniche El Nil, Cairo',
      contactName: 'Mona',
      contactPhone: '01111111111',
    ),
    packageSize: PackageSize.medium,
    packageDescription: 'Documents in an envelope',
    speed: DeliverySpeed.express,
    status: status,
    deliveryFee: 45,
    createdAt: DateTime(2026, 11, 30, 9, 30),
  );
}

void main() {
  group('DeliveryStop', () {
    test('knows when it has been pinned on the map', () {
      const pinned = DeliveryStop(address: 'A', latitude: 30, longitude: 31);
      const loose = DeliveryStop(address: 'B');

      expect(pinned.hasCoordinates, isTrue);
      expect(loose.hasCoordinates, isFalse);
    });
  });

  group('DeliveryOrder map round trip', () {
    test('keeps every field', () {
      final order = buildOrder();
      final copy = DeliveryOrder.fromMap(order.toMap());

      expect(copy.id, 'dlv-1');
      expect(copy.customerId, 'user-1');
      expect(copy.pickup.address, '12 El Geish St, Suez');
      expect(copy.pickup.notes, 'Ground floor');
      expect(copy.pickup.latitude, 29.9668);
      expect(copy.dropoff.contactPhone, '01111111111');
      expect(copy.packageSize, PackageSize.medium);
      expect(copy.packageDescription, 'Documents in an envelope');
      expect(copy.speed, DeliverySpeed.express);
      expect(copy.status, DeliveryStatus.draft);
      expect(copy.deliveryFee, 45);
      expect(copy.createdAt, DateTime(2026, 11, 30, 9, 30));
    });

    test('fills defaults for an old or partial document', () {
      final copy = DeliveryOrder.fromMap({
        'id': 'dlv-2',
        'customerId': 'user-2',
        'status': 'not-a-real-status',
        'deliveryFee': 30,
      });

      expect(copy.pickup.address, '');
      expect(copy.packageSize, PackageSize.small);
      expect(copy.speed, DeliverySpeed.standard);
      expect(copy.status, DeliveryStatus.draft);
      expect(copy.riderId, isNull);
      expect(copy.deliveryFee, 30);
    });
  });

  group('status moves', () {
    test('the happy path runs draft to delivered', () {
      final steps = [
        DeliveryStatus.searching,
        DeliveryStatus.assigned,
        DeliveryStatus.pickedUp,
        DeliveryStatus.inTransit,
        DeliveryStatus.delivered,
      ];

      var order = buildOrder();
      for (final step in steps) {
        expect(order.canMoveTo(step), isTrue, reason: 'to ${step.name}');
        order = order.moveTo(step);
      }

      expect(order.status, DeliveryStatus.delivered);
      expect(order.deliveredAt, isNotNull);
      expect(order.isOpen, isFalse);
    });

    test('cannot skip the pickup', () {
      final order = buildOrder(status: DeliveryStatus.assigned);

      expect(order.canMoveTo(DeliveryStatus.delivered), isFalse);
      expect(
        () => order.moveTo(DeliveryStatus.delivered),
        throwsA(isA<StateError>()),
      );
    });

    test('a delivered order is final', () {
      final order = buildOrder(status: DeliveryStatus.delivered);

      expect(order.canMoveTo(DeliveryStatus.cancelled), isFalse);
      expect(order.isOpen, isFalse);
    });

    test('a draft can be cancelled', () {
      final order = buildOrder().moveTo(DeliveryStatus.cancelled);

      expect(order.status, DeliveryStatus.cancelled);
      expect(order.isOpen, isFalse);
    });
  });

  group('copyWith', () {
    test('changes only what it is given', () {
      final order = buildOrder();
      final updated = order.copyWith(deliveryFee: 60, riderId: 'rider-9');

      expect(updated.deliveryFee, 60);
      expect(updated.riderId, 'rider-9');
      expect(updated.id, order.id);
      expect(updated.pickup.address, order.pickup.address);
      expect(updated.status, order.status);
    });
  });
}
