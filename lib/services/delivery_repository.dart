/// ============================================================
/// delivery_repository.dart — Courier Delivery Repository
/// ============================================================
/// The boundary between the courier screens and wherever deliveries
/// are stored. Screens talk to this interface only, so the same
/// screens run against the in-memory demo store, Firestore later, or
/// a fake in a test.
///
/// Demo rule (docs/architecture.md): [InMemoryDeliveryRepository]
/// holds demo data. Any screen using it has to say so on the screen.
/// ============================================================
library;

import 'dart:async';

import '../models/delivery_order.dart';

/// Everything the app needs to store and read deliveries.
abstract class DeliveryRepository {
  /// Store a brand new delivery. Throws if the id is already taken.
  Future<DeliveryOrder> create(DeliveryOrder order);

  Future<DeliveryOrder?> findById(String id);

  /// The customer's deliveries, newest first.
  Future<List<DeliveryOrder>> byCustomer(String customerId);

  /// The current state of one delivery, then every later change.
  Stream<DeliveryOrder?> watch(String id);

  /// Write an edited delivery back.
  Future<DeliveryOrder> save(DeliveryOrder order);

  /// Attach a driver and move the delivery to `assigned`.
  Future<DeliveryOrder> assignRider(String id, String riderId);

  /// Move a delivery along its status flow, refusing moves the model
  /// does not allow.
  Future<DeliveryOrder> updateStatus(String id, DeliveryStatus status);
}

/// Demo implementation: deliveries live in memory and disappear when
/// the app closes. Used while demo mode is on.
class InMemoryDeliveryRepository implements DeliveryRepository {
  final Map<String, DeliveryOrder> _orders = {};
  final StreamController<DeliveryOrder> _changes =
      StreamController<DeliveryOrder>.broadcast();

  InMemoryDeliveryRepository({Iterable<DeliveryOrder> seed = const []}) {
    for (final order in seed) {
      _orders[order.id] = order;
    }
  }

  @override
  Future<DeliveryOrder> create(DeliveryOrder order) async {
    if (_orders.containsKey(order.id)) {
      throw StateError('Delivery ${order.id} already exists');
    }
    return save(order);
  }

  @override
  Future<DeliveryOrder?> findById(String id) async => _orders[id];

  @override
  Future<List<DeliveryOrder>> byCustomer(String customerId) async {
    final mine =
        _orders.values.where((order) => order.customerId == customerId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(mine);
  }

  @override
  Stream<DeliveryOrder?> watch(String id) async* {
    yield _orders[id];
    yield* _changes.stream
        .where((order) => order.id == id)
        .map((order) => _orders[order.id]);
  }

  @override
  Future<DeliveryOrder> save(DeliveryOrder order) async {
    _orders[order.id] = order;
    _changes.add(order);
    return order;
  }

  @override
  Future<DeliveryOrder> assignRider(String id, String riderId) async {
    final order = _require(id);
    if (order.status != DeliveryStatus.searching) {
      throw StateError(
        'Delivery $id is ${order.status.name}, not searching for a driver',
      );
    }
    return save(
      order.copyWith(riderId: riderId, status: DeliveryStatus.assigned),
    );
  }

  @override
  Future<DeliveryOrder> updateStatus(String id, DeliveryStatus status) async {
    final order = _require(id);
    return save(order.moveTo(status));
  }

  /// Close the change stream. Call this when the app tears the
  /// repository down.
  void dispose() => _changes.close();

  DeliveryOrder _require(String id) {
    final order = _orders[id];
    if (order == null) throw StateError('No delivery with id $id');
    return order;
  }
}
