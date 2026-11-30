/// ============================================================
/// delivery_order.dart — Courier Delivery Order Model
/// ============================================================
/// One courier booking: a pickup, a drop-off and a package.
///
/// This is the courier side of the app. The shop/order models that
/// came first (order_model.dart, product_model.dart) describe a
/// grocery marketplace; a delivery order describes moving a parcel
/// from A to B for one customer, with a price and a driver.
///
/// Deliberately plain Dart: no Firebase types live here. Mapping to
/// and from Firestore happens in the repository layer, so the model
/// can be unit tested without a device, an emulator or a network.
///
/// Firestore collection (planned): /deliveries/{deliveryId}
/// ============================================================
library;

/// How big the parcel is. Drives the price bracket later on.
enum PackageSize { small, medium, large }

/// How fast the customer wants it there.
enum DeliverySpeed { standard, express }

/// Where a delivery is in its life cycle.
///
/// draft → searching → assigned → pickedUp → inTransit → delivered
/// with `cancelled` allowed until the parcel is actually moving.
enum DeliveryStatus { draft, searching, assigned, pickedUp, inTransit, delivered, cancelled }

/// One end of a delivery: the pickup point or the drop-off point.
class DeliveryStop {
  /// Street address as the customer typed it.
  final String address;

  /// Who to call at this stop.
  final String contactName;
  final String contactPhone;

  /// Free text for the driver: gate number, floor, landmark.
  final String notes;

  /// Coordinates, when the map picker supplied them. Null means the
  /// address has not been pinned yet.
  final double? latitude;
  final double? longitude;

  const DeliveryStop({
    required this.address,
    this.contactName = '',
    this.contactPhone = '',
    this.notes = '',
    this.latitude,
    this.longitude,
  });

  bool get hasCoordinates => latitude != null && longitude != null;

  DeliveryStop copyWith({
    String? address,
    String? contactName,
    String? contactPhone,
    String? notes,
    double? latitude,
    double? longitude,
  }) => DeliveryStop(
    address: address ?? this.address,
    contactName: contactName ?? this.contactName,
    contactPhone: contactPhone ?? this.contactPhone,
    notes: notes ?? this.notes,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
  );

  Map<String, dynamic> toMap() => {
    'address': address,
    'contactName': contactName,
    'contactPhone': contactPhone,
    'notes': notes,
    'latitude': latitude,
    'longitude': longitude,
  };

  factory DeliveryStop.fromMap(Map<String, dynamic> map) => DeliveryStop(
    address: map['address'] as String? ?? '',
    contactName: map['contactName'] as String? ?? '',
    contactPhone: map['contactPhone'] as String? ?? '',
    notes: map['notes'] as String? ?? '',
    latitude: (map['latitude'] as num?)?.toDouble(),
    longitude: (map['longitude'] as num?)?.toDouble(),
  );
}

/// A courier delivery order.
class DeliveryOrder {
  final String id;

  /// The customer who booked it (Firebase UID).
  final String customerId;

  final DeliveryStop pickup;
  final DeliveryStop dropoff;

  final PackageSize packageSize;

  /// What is in the box, in the customer's words.
  final String packageDescription;

  final DeliverySpeed speed;
  final DeliveryStatus status;

  /// What the customer pays, in EGP. 0 until the price is quoted.
  final double deliveryFee;

  /// The driver, once one has accepted the job.
  final String? riderId;

  final DateTime createdAt;

  /// Set when the customer books for later instead of now.
  final DateTime? scheduledFor;

  /// Set when the delivery completes.
  final DateTime? deliveredAt;

  DeliveryOrder({
    required this.id,
    required this.customerId,
    required this.pickup,
    required this.dropoff,
    this.packageSize = PackageSize.small,
    this.packageDescription = '',
    this.speed = DeliverySpeed.standard,
    this.status = DeliveryStatus.draft,
    this.deliveryFee = 0,
    this.riderId,
    DateTime? createdAt,
    this.scheduledFor,
    this.deliveredAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// True while the delivery still needs something to happen.
  bool get isOpen =>
      status != DeliveryStatus.delivered && status != DeliveryStatus.cancelled;

  /// The moves allowed from each status. Anything not listed is refused,
  /// so a screen cannot skip the parcel from `assigned` straight to
  /// `delivered` without the driver ever picking it up.
  static const Map<DeliveryStatus, Set<DeliveryStatus>> allowedNext = {
    DeliveryStatus.draft: {DeliveryStatus.searching, DeliveryStatus.cancelled},
    DeliveryStatus.searching: {DeliveryStatus.assigned, DeliveryStatus.cancelled},
    DeliveryStatus.assigned: {DeliveryStatus.pickedUp, DeliveryStatus.cancelled},
    DeliveryStatus.pickedUp: {DeliveryStatus.inTransit},
    DeliveryStatus.inTransit: {DeliveryStatus.delivered},
    DeliveryStatus.delivered: <DeliveryStatus>{},
    DeliveryStatus.cancelled: <DeliveryStatus>{},
  };

  bool canMoveTo(DeliveryStatus next) =>
      allowedNext[status]?.contains(next) ?? false;

  /// Move to [next], or throw if that move is not allowed.
  /// Marking a delivery delivered also stamps [deliveredAt].
  DeliveryOrder moveTo(DeliveryStatus next) {
    if (!canMoveTo(next)) {
      throw StateError(
        'Delivery $id cannot move from ${status.name} to ${next.name}',
      );
    }
    return copyWith(
      status: next,
      deliveredAt: next == DeliveryStatus.delivered ? DateTime.now() : null,
    );
  }

  DeliveryOrder copyWith({
    String? id,
    String? customerId,
    DeliveryStop? pickup,
    DeliveryStop? dropoff,
    PackageSize? packageSize,
    String? packageDescription,
    DeliverySpeed? speed,
    DeliveryStatus? status,
    double? deliveryFee,
    String? riderId,
    DateTime? createdAt,
    DateTime? scheduledFor,
    DateTime? deliveredAt,
  }) => DeliveryOrder(
    id: id ?? this.id,
    customerId: customerId ?? this.customerId,
    pickup: pickup ?? this.pickup,
    dropoff: dropoff ?? this.dropoff,
    packageSize: packageSize ?? this.packageSize,
    packageDescription: packageDescription ?? this.packageDescription,
    speed: speed ?? this.speed,
    status: status ?? this.status,
    deliveryFee: deliveryFee ?? this.deliveryFee,
    riderId: riderId ?? this.riderId,
    createdAt: createdAt ?? this.createdAt,
    scheduledFor: scheduledFor ?? this.scheduledFor,
    deliveredAt: deliveredAt ?? this.deliveredAt,
  );

  /// Plain map for the repository layer. Dates are ISO-8601 strings so
  /// the map survives a round trip through Firestore or local storage.
  Map<String, dynamic> toMap() => {
    'id': id,
    'customerId': customerId,
    'pickup': pickup.toMap(),
    'dropoff': dropoff.toMap(),
    'packageSize': packageSize.name,
    'packageDescription': packageDescription,
    'speed': speed.name,
    'status': status.name,
    'deliveryFee': deliveryFee,
    'riderId': riderId,
    'createdAt': createdAt.toIso8601String(),
    'scheduledFor': scheduledFor?.toIso8601String(),
    'deliveredAt': deliveredAt?.toIso8601String(),
  };

  /// Rebuild a delivery from [toMap] output. Missing or unreadable
  /// values fall back to defaults instead of throwing, because old
  /// documents outlive new code.
  factory DeliveryOrder.fromMap(Map<String, dynamic> map) => DeliveryOrder(
    id: map['id'] as String? ?? '',
    customerId: map['customerId'] as String? ?? '',
    pickup: DeliveryStop.fromMap(
      (map['pickup'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    dropoff: DeliveryStop.fromMap(
      (map['dropoff'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    packageSize: _byName(
      PackageSize.values,
      map['packageSize'],
      PackageSize.small,
    ),
    packageDescription: map['packageDescription'] as String? ?? '',
    speed: _byName(DeliverySpeed.values, map['speed'], DeliverySpeed.standard),
    status: _byName(
      DeliveryStatus.values,
      map['status'],
      DeliveryStatus.draft,
    ),
    deliveryFee: (map['deliveryFee'] as num?)?.toDouble() ?? 0,
    riderId: map['riderId'] as String?,
    createdAt: DateTime.tryParse(map['createdAt'] as String? ?? ''),
    scheduledFor: DateTime.tryParse(map['scheduledFor'] as String? ?? ''),
    deliveredAt: DateTime.tryParse(map['deliveredAt'] as String? ?? ''),
  );
}

/// Look up an enum value by its `name`, falling back when the stored
/// string is missing or was written by an older version of the app.
T _byName<T extends Enum>(List<T> values, Object? raw, T fallback) {
  if (raw is String) {
    for (final value in values) {
      if (value.name == raw) return value;
    }
  }
  return fallback;
}
