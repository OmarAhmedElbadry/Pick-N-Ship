import 'package:flutter_test/flutter_test.dart';

import 'package:picknship/models/delivery_order.dart';
import 'package:picknship/services/delivery_repository.dart';

DeliveryOrder buildOrder({
  String id = 'dlv-1',
  String customerId = 'user-1',
  DeliveryStatus status = DeliveryStatus.draft,
  DateTime? createdAt,
}) {
  return DeliveryOrder(
    id: id,
    customerId: customerId,
    pickup: const DeliveryStop(address: '12 El Geish St, Suez'),
    dropoff: const DeliveryStop(address: '5 Corniche El Nil, Cairo'),
    status: status,
    deliveryFee: 45,
    createdAt: createdAt,
  );
}

/// Let the repository's broadcast stream deliver what it has queued.
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  group('create and find', () {
    test('stores a new delivery', () async {
      final repo = InMemoryDeliveryRepository();
      await repo.create(buildOrder());

      final found = await repo.findById('dlv-1');
      expect(found, isNotNull);
      expect(found!.customerId, 'user-1');
      expect(found.deliveryFee, 45);
      repo.dispose();
    });

    test('refuses a second delivery with the same id', () async {
      final repo = InMemoryDeliveryRepository(seed: [buildOrder()]);

      expect(
        () => repo.create(buildOrder()),
        throwsA(isA<StateError>()),
      );
      repo.dispose();
    });

    test('returns null for an unknown id', () async {
      final repo = InMemoryDeliveryRepository();

      expect(await repo.findById('nope'), isNull);
      repo.dispose();
    });
  });

  group('byCustomer', () {
    test('keeps only that customer and puts the newest first', () async {
      final repo = InMemoryDeliveryRepository(
        seed: [
          buildOrder(
            id: 'old',
            createdAt: DateTime(2026, 11, 1, 9),
          ),
          buildOrder(
            id: 'new',
            createdAt: DateTime(2026, 12, 1, 9),
          ),
          buildOrder(
            id: 'other',
            customerId: 'user-2',
            createdAt: DateTime(2026, 12, 2, 9),
          ),
        ],
      );

      final mine = await repo.byCustomer('user-1');

      expect(mine.map((order) => order.id), ['new', 'old']);
      repo.dispose();
    });
  });

  group('watch', () {
    test('starts with the current state and follows changes', () async {
      final repo = InMemoryDeliveryRepository(seed: [buildOrder()]);
      final seen = <DeliveryOrder?>[];

      final subscription = repo.watch('dlv-1').listen(seen.add);
      await settle();
      await repo.updateStatus('dlv-1', DeliveryStatus.searching);
      await settle();
      await subscription.cancel();

      expect(seen.first?.status, DeliveryStatus.draft);
      expect(seen.last?.status, DeliveryStatus.searching);
      repo.dispose();
    });

    test('does not leak another delivery into the stream', () async {
      final repo = InMemoryDeliveryRepository(
        seed: [buildOrder(id: 'dlv-1'), buildOrder(id: 'dlv-2')],
      );
      final seen = <DeliveryOrder?>[];

      final subscription = repo.watch('dlv-1').listen(seen.add);
      await settle();
      await repo.updateStatus('dlv-2', DeliveryStatus.searching);
      await settle();
      await subscription.cancel();

      expect(seen.every((order) => order == null || order.id == 'dlv-1'), isTrue);
      repo.dispose();
    });
  });

  group('assignRider', () {
    test('attaches the driver and moves the delivery to assigned', () async {
      final repo = InMemoryDeliveryRepository(
        seed: [buildOrder(status: DeliveryStatus.searching)],
      );

      final assigned = await repo.assignRider('dlv-1', 'rider-9');

      expect(assigned.riderId, 'rider-9');
      expect(assigned.status, DeliveryStatus.assigned);
      expect((await repo.findById('dlv-1'))!.riderId, 'rider-9');
      repo.dispose();
    });

    test('refuses while the delivery is still a draft', () async {
      final repo = InMemoryDeliveryRepository(seed: [buildOrder()]);

      expect(
        () => repo.assignRider('dlv-1', 'rider-9'),
        throwsA(isA<StateError>()),
      );
      repo.dispose();
    });

    test('refuses an unknown delivery', () async {
      final repo = InMemoryDeliveryRepository();

      expect(
        () => repo.assignRider('missing', 'rider-9'),
        throwsA(isA<StateError>()),
      );
      repo.dispose();
    });
  });

  group('updateStatus', () {
    test('walks the allowed path', () async {
      final repo = InMemoryDeliveryRepository(
        seed: [buildOrder(status: DeliveryStatus.assigned)],
      );

      await repo.updateStatus('dlv-1', DeliveryStatus.pickedUp);
      final moving = await repo.updateStatus('dlv-1', DeliveryStatus.inTransit);
      expect(moving.status, DeliveryStatus.inTransit);

      final done = await repo.updateStatus('dlv-1', DeliveryStatus.delivered);
      expect(done.deliveredAt, isNotNull);
      repo.dispose();
    });

    test('refuses a move the model does not allow', () async {
      final repo = InMemoryDeliveryRepository(seed: [buildOrder()]);

      expect(
        () => repo.updateStatus('dlv-1', DeliveryStatus.delivered),
        throwsA(isA<StateError>()),
      );
      expect((await repo.findById('dlv-1'))!.status, DeliveryStatus.draft);
      repo.dispose();
    });
  });
}
