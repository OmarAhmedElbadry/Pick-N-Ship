/// ============================================================
/// firestore_delivery_repository.dart — Firestore Delivery Store
/// ============================================================
/// The real implementation of [DeliveryRepository], used when demo
/// mode is off. Each delivery is one document in /deliveries/{id},
/// stored as the plain map from DeliveryOrder.toMap(), so the shape
/// is identical to what the in-memory store keeps and to what a test
/// fake would hold.
///
/// Two things Firestore needs that this file cannot set up on its
/// own:
///   - an index on (customerId, createdAt) for byCustomer();
///   - security rules that only let a customer read their own
///     deliveries and only let a driver update the ones assigned
///     to them. Until those rules exist the collection is open.
/// ============================================================
library;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/delivery_order.dart';
import 'delivery_repository.dart';

class FirestoreDeliveryRepository implements DeliveryRepository {
  FirestoreDeliveryRepository({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _deliveries =>
      _db.collection('deliveries');

  @override
  Future<DeliveryOrder> create(DeliveryOrder order) async {
    final ref = _deliveries.doc(order.id);
    final existing = await ref.get();
    if (existing.exists) {
      throw StateError('Delivery ${order.id} already exists');
    }
    await ref.set(order.toMap());
    return order;
  }

  @override
  Future<DeliveryOrder?> findById(String id) async {
    final snapshot = await _deliveries.doc(id).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return DeliveryOrder.fromMap(data);
  }

  /// `createdAt` is an ISO-8601 string, so ordering it as a string is
  /// the same as ordering it by time. The query needs the composite
  /// index on (customerId, createdAt) mentioned in the file header.
  @override
  Future<List<DeliveryOrder>> byCustomer(String customerId) async {
    final snapshot = await _deliveries
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .get();
    return List.unmodifiable(
      snapshot.docs.map((doc) => DeliveryOrder.fromMap(doc.data())),
    );
  }

  @override
  Stream<DeliveryOrder?> watch(String id) {
    return _deliveries.doc(id).snapshots().map((snapshot) {
      final data = snapshot.data();
      return data == null ? null : DeliveryOrder.fromMap(data);
    });
  }

  @override
  Future<DeliveryOrder> save(DeliveryOrder order) async {
    await _deliveries.doc(order.id).set(order.toMap());
    return order;
  }

  @override
  Future<DeliveryOrder> assignRider(String id, String riderId) async {
    final order = await _require(id);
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
    final order = await _require(id);
    return save(order.moveTo(status));
  }

  Future<DeliveryOrder> _require(String id) async {
    final order = await findById(id);
    if (order == null) throw StateError('No delivery with id $id');
    return order;
  }
}
