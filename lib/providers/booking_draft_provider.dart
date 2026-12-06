/// ============================================================
/// booking_draft_provider.dart — The booking being filled in
/// ============================================================
/// Holds the booking a customer is filling in, one step at a time, and
/// turns it into a [DeliveryOrder] when they confirm.
///
/// The draft lives in memory only. Nothing is saved until
/// [toDeliveryOrder] hands a finished order to the repository, so
/// backing out of the flow throws the draft away.
/// ============================================================
library;

import 'package:flutter/foundation.dart';

import '../models/delivery_order.dart';

/// The steps of the booking flow, in the order the screens ask for them.
enum BookingStep { pickup, dropoff, package, speed, review }

class BookingDraftProvider extends ChangeNotifier {
  DeliveryStop? _pickup;
  DeliveryStop? _dropoff;
  PackageSize _packageSize = PackageSize.small;
  String _packageDescription = '';
  DeliverySpeed _speed = DeliverySpeed.standard;
  DateTime? _scheduledFor;

  DeliveryStop? get pickup => _pickup;
  DeliveryStop? get dropoff => _dropoff;
  PackageSize get packageSize => _packageSize;
  String get packageDescription => _packageDescription;
  DeliverySpeed get speed => _speed;

  /// Set when the customer books for later instead of now.
  DateTime? get scheduledFor => _scheduledFor;

  bool get hasPickup => _pickup != null;
  bool get hasDropoff => _dropoff != null;

  /// True when the order has everything it needs to be created.
  bool get isReady => hasPickup && hasDropoff;

  /// The steps that still need something from the customer, in order.
  List<BookingStep> get missingSteps => [
    if (!hasPickup) BookingStep.pickup,
    if (!hasDropoff) BookingStep.dropoff,
  ];

  void setPickup(DeliveryStop stop) {
    _pickup = stop;
    notifyListeners();
  }

  void setDropoff(DeliveryStop stop) {
    _dropoff = stop;
    notifyListeners();
  }

  void setPackage({PackageSize? size, String? description}) {
    if (size != null) _packageSize = size;
    if (description != null) _packageDescription = description;
    notifyListeners();
  }

  void setSpeed(DeliverySpeed value) {
    _speed = value;
    notifyListeners();
  }

  void setScheduledFor(DateTime? when) {
    _scheduledFor = when;
    notifyListeners();
  }

  /// Throw the draft away, for example when the customer backs out or
  /// after the order has been created.
  void reset() {
    _pickup = null;
    _dropoff = null;
    _packageSize = PackageSize.small;
    _packageDescription = '';
    _speed = DeliverySpeed.standard;
    _scheduledFor = null;
    notifyListeners();
  }

  /// Build the order to save. Throws while a stop is still missing.
  ///
  /// The fee is passed in because pricing is not decided yet; until it
  /// is, the screens pass 0 and the review step shows no price.
  DeliveryOrder toDeliveryOrder({
    required String id,
    required String customerId,
    double deliveryFee = 0,
  }) {
    if (!isReady) {
      throw StateError(
        'Booking is still missing: ${missingSteps.map((step) => step.name).join(', ')}',
      );
    }
    return DeliveryOrder(
      id: id,
      customerId: customerId,
      pickup: _pickup!,
      dropoff: _dropoff!,
      packageSize: _packageSize,
      packageDescription: _packageDescription,
      speed: _speed,
      status: DeliveryStatus.searching,
      deliveryFee: deliveryFee,
      scheduledFor: _scheduledFor,
    );
  }
}
