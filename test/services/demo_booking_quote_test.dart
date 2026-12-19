import 'package:flutter_test/flutter_test.dart';
import 'package:picknship/models/delivery_order.dart';
import 'package:picknship/services/demo_booking_quote.dart';

void main() {
  const pickup = DeliveryStop(address: 'Pickup address');
  const dropoff = DeliveryStop(address: 'Drop-off address');
  const blank = DeliveryStop(address: '   ');

  test('complete demo bookings use the sample amounts from the design', () {
    for (final (speed, sample) in [
      (DeliverySpeed.standard, 48),
      (DeliverySpeed.express, 80),
    ]) {
      expect(
        demoBookingQuoteEgp(
          isDemoMode: true,
          pickup: pickup,
          dropoff: dropoff,
          speed: speed,
        ),
        sample,
      );
    }
  });

  test('missing or blank stops do not produce a quote', () {
    for (final (from, to) in [
      (null, dropoff),
      (pickup, null),
      (blank, dropoff),
      (pickup, blank),
    ]) {
      expect(
        demoBookingQuoteEgp(
          isDemoMode: true,
          pickup: from,
          dropoff: to,
          speed: DeliverySpeed.standard,
        ),
        isNull,
      );
    }
  });

  test('a complete non-demo booking never uses the sample amounts', () {
    for (final speed in DeliverySpeed.values) {
      expect(
        demoBookingQuoteEgp(
          isDemoMode: false,
          pickup: pickup,
          dropoff: dropoff,
          speed: speed,
        ),
        isNull,
      );
    }
  });
}
