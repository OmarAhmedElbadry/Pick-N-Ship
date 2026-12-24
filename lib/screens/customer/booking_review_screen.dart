/// ============================================================
/// booking_review_screen.dart — One look at the whole booking
/// ============================================================
/// Last step of the booking flow: everything the customer filled in,
/// on one page, before anything is created.
///
/// The sample price is available only for complete demo drafts.
/// A confirmed demo is saved in memory until the booking flow ends.
/// ============================================================
library;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_theme.dart';
import '../../config/demo_data.dart';
import '../../models/delivery_order.dart';
import '../../providers/booking_draft_provider.dart';
import '../../services/delivery_repository.dart';
import '../../services/demo_booking_confirmation.dart';
import '../../services/demo_booking_quote.dart';
import '../../utils/currency.dart';

class BookingReviewScreen extends StatefulWidget {
  const BookingReviewScreen({super.key});

  @override
  State<BookingReviewScreen> createState() => _BookingReviewScreenState();
}

class _BookingReviewScreenState extends State<BookingReviewScreen> {
  Future<DeliveryOrder?>? _receipt;

  @override
  void initState() {
    super.initState();
    if (DemoData.isDemoMode) {
      // Each booking shell has its own empty store and saves at most one record.
      _receipt = context
          .read<InMemoryDeliveryRepository>()
          .byCustomer(DemoData.demoUser.uid)
          .then((orders) => orders.firstOrNull);
    }
  }

  void _confirm() {
    setState(() {
      _receipt = context.read<DemoBookingConfirmation>().confirm(
        isDemoMode: DemoData.isDemoMode,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DeliveryOrder?>(
      future: _receipt,
      builder: (context, receipt) => _review(context, receipt),
    );
  }

  Widget _review(BuildContext context, AsyncSnapshot<DeliveryOrder?> receipt) {
    final draft = context.watch<BookingDraftProvider>();
    final isDemo = DemoData.isDemoMode;
    final saved = isDemo ? receipt.data : null;
    final waiting = receipt.connectionState == ConnectionState.waiting;
    final pickup = saved?.pickup ?? draft.pickup;
    final dropoff = saved?.dropoff ?? draft.dropoff;
    final speed = saved?.speed ?? draft.speed;
    final sample = demoBookingQuoteEgp(
      isDemoMode: isDemo,
      pickup: pickup,
      dropoff: dropoff,
      speed: speed,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Review')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            const Text(
              'Check the booking',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              saved != null
                  ? 'Saved in this demo session only. No payment or driver request.'
                  : isDemo
                  ? 'You can save a local demo record. No real booking is created.'
                  : 'Live booking is not available yet.',
              style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 18),
            _stopCard(
              label: 'Pickup',
              icon: Icons.place_outlined,
              stop: pickup,
              emptyHint: 'No pickup address yet',
            ),
            const SizedBox(height: 10),
            _stopCard(
              label: 'Drop-off',
              icon: Icons.flag_outlined,
              stop: dropoff,
              emptyHint: 'No drop-off address yet',
            ),
            const SizedBox(height: 10),
            _detailsCard(
              size: saved?.packageSize ?? draft.packageSize,
              description:
                  saved?.packageDescription ?? draft.packageDescription,
              speed: speed,
              scheduledFor: saved == null
                  ? draft.scheduledFor
                  : saved.scheduledFor,
            ),
            const SizedBox(height: 10),
            _priceCard(sample: sample, isDemo: isDemo),
            const SizedBox(height: 8),
            const Text(
              'Delivery timing is not estimated.',
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 24),
            if (receipt.hasError && isDemo)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('Could not save the demo record. Try again.'),
              ),
            ElevatedButton(
              onPressed: sample != null && !waiting && saved == null
                  ? _confirm
                  : null,
              child: Text(
                saved == null ? 'Confirm demo booking' : 'Demo booking saved',
              ),
            ),
            if (isDemo) ...[
              const SizedBox(height: 12),
              const Text(
                'Demo mode: the booking stays on this device and no driver is '
                'called.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.hairline),
      ),
      child: child,
    );
  }

  Widget _stopCard({
    required String label,
    required IconData icon,
    required DeliveryStop? stop,
    required String emptyHint,
  }) {
    return _card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  stop?.address ?? emptyHint,
                  style: TextStyle(
                    fontSize: 14,
                    color: stop == null
                        ? AppTheme.textMuted
                        : AppTheme.textDark,
                  ),
                ),
                if (stop != null && stop.contactName.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    stop.contactPhone.isEmpty
                        ? stop.contactName
                        : '${stop.contactName} · ${stop.contactPhone}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsCard({
    required PackageSize size,
    required String description,
    required DeliverySpeed speed,
    required DateTime? scheduledFor,
  }) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _detailLine('Parcel', _sizeLabel(size)),
          if (description.isNotEmpty) _detailLine('Inside', description),
          _detailLine('Speed', _speedLabel(speed)),
          _detailLine(
            'Schedule',
            scheduledFor == null ? 'Not scheduled' : _dateLabel(scheduledFor),
          ),
        ],
      ),
    );
  }

  Widget _detailLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, color: AppTheme.textDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceCard({required int? sample, required bool isDemo}) {
    final message = sample != null
        ? 'Demo sample only. No payment will be taken.'
        : isDemo
        ? 'Add both addresses to see a demo sample.'
        : 'A live price is not available yet.';
    return _card(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            size: 18,
            color: AppTheme.warningAmber,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (sample != null) ...[
                  Text(
                    'Demo price: ${formatEgp(sample)}',
                    style: const TextStyle(
                      color: AppTheme.textDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _sizeLabel(PackageSize size) {
    switch (size) {
      case PackageSize.small:
        return 'Small, up to 2 kg';
      case PackageSize.medium:
        return 'Medium, up to 10 kg';
      case PackageSize.large:
        return 'Large, up to 25 kg';
    }
  }

  String _speedLabel(DeliverySpeed speed) {
    switch (speed) {
      case DeliverySpeed.standard:
        return 'Standard';
      case DeliverySpeed.express:
        return 'Express';
    }
  }

  String _dateLabel(DateTime when) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = when.hour.toString().padLeft(2, '0');
    final minute = when.minute.toString().padLeft(2, '0');
    return '${when.day} ${months[when.month - 1]}, $hour:$minute';
  }
}
