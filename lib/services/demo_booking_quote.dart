import '../models/delivery_order.dart';

/// Sample amounts from the Pick-N-Ship design for the booking demo.
///
/// These are not tariffs. They do not measure distance or depend on parcel
/// size. A live booking must request its quote from the backend instead.
int? demoBookingQuoteEgp({
  required bool isDemoMode,
  required DeliveryStop? pickup,
  required DeliveryStop? dropoff,
  required DeliverySpeed speed,
}) {
  if (!isDemoMode ||
      pickup == null ||
      pickup.address.trim().isEmpty ||
      dropoff == null ||
      dropoff.address.trim().isEmpty) {
    return null;
  }

  return switch (speed) {
    DeliverySpeed.standard => 48,
    DeliverySpeed.express => 80,
  };
}
