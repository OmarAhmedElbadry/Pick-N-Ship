import 'package:uuid/uuid.dart';

import '../models/delivery_order.dart';
import '../providers/booking_draft_provider.dart';
import 'delivery_repository.dart';
import 'demo_booking_quote.dart';

/// One confirmation per booking flow. Start a new instance for a new draft.
/// This boundary accepts only the in-memory store, never the live repository.
class DemoBookingConfirmation {
  DemoBookingConfirmation({
    required BookingDraftProvider draft,
    required InMemoryDeliveryRepository repository,
    required String customerId,
  }) : _draft = draft,
       _repository = repository,
       _customerId = customerId;

  final BookingDraftProvider _draft;
  final InMemoryDeliveryRepository _repository;
  final String _customerId;
  Future<DeliveryOrder>? _confirmation;

  Future<DeliveryOrder> confirm({required bool isDemoMode}) async {
    if (!isDemoMode) {
      throw StateError('Demo confirmation requires demo mode');
    }
    final existing = _confirmation;
    if (existing != null) return existing;

    final sample = demoBookingQuoteEgp(
      isDemoMode: isDemoMode,
      pickup: _draft.pickup,
      dropoff: _draft.dropoff,
      speed: _draft.speed,
    );
    if (sample == null || _customerId.trim().isEmpty) {
      throw StateError(
        'Demo confirmation requires both addresses and a customer',
      );
    }
    final order = _draft
        .toDeliveryOrder(
          id: 'demo-${const Uuid().v4()}',
          customerId: _customerId,
          deliveryFee: sample.toDouble(),
        )
        .copyWith(status: DeliveryStatus.draft);
    // Take the snapshot before saving and reuse the first successful result.
    // A demo record remains a draft so it never enters the driver queue.
    return _confirmation = _save(order);
  }

  Future<DeliveryOrder> _save(DeliveryOrder order) async {
    try {
      return await _repository.create(order);
    } catch (_) {
      _confirmation = null;
      rethrow;
    }
  }
}
