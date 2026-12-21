import 'package:flutter_test/flutter_test.dart';
import 'package:picknship/models/delivery_order.dart';
import 'package:picknship/providers/booking_draft_provider.dart';
import 'package:picknship/services/delivery_repository.dart';
import 'package:picknship/services/demo_booking_confirmation.dart';

void main() {
  late BookingDraftProvider draft;
  late InMemoryDeliveryRepository repository;
  late DemoBookingConfirmation confirmation;

  setUp(() {
    draft = BookingDraftProvider()
      ..setPickup(const DeliveryStop(address: 'Pickup'))
      ..setDropoff(const DeliveryStop(address: 'Drop-off'))
      ..setSpeed(DeliverySpeed.express);
    repository = InMemoryDeliveryRepository();
    confirmation = DemoBookingConfirmation(
      draft: draft,
      repository: repository,
      customerId: 'demo-customer',
    );
  });

  tearDown(() {
    repository.dispose();
    draft.dispose();
  });

  test('repeat calls save one local draft with the sample fee', () async {
    final results = await Future.wait([
      confirmation.confirm(isDemoMode: true),
      confirmation.confirm(isDemoMode: true),
    ]);
    final later = await confirmation.confirm(isDemoMode: true);
    expect(results.last.id, results.first.id);
    expect(later.id, results.first.id);
    final stored = (await repository.byCustomer('demo-customer')).single;
    expect(stored.id, later.id);
    expect(stored.status, DeliveryStatus.draft);
    expect(stored.riderId, isNull);
    expect(stored.deliveryFee, 80);
    expect(stored.dropoff.address, 'Drop-off');
  });

  test('non-demo mode never confirms a demo draft', () async {
    await expectLater(
      confirmation.confirm(isDemoMode: false),
      throwsStateError,
    );
    expect(await repository.byCustomer('demo-customer'), isEmpty);
  });

  test('a blank address cannot be confirmed or leave a record', () async {
    draft.setDropoff(const DeliveryStop(address: '  '));
    await expectLater(confirmation.confirm(isDemoMode: true), throwsStateError);
    expect(await repository.byCustomer('demo-customer'), isEmpty);
  });
}
