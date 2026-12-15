/// ============================================================
/// booking_speed_screen.dart — How fast it should arrive
/// ============================================================
/// Fourth step of the courier booking flow: standard or express.
///
/// Speed is one of the things the price will depend on, so the cards say
/// what each one means in hours instead of leaving the customer to guess.
/// The choice is kept in BookingDraftProvider and a valid save moves on to
/// the review step, which shows the whole booking before anything exists.
/// ============================================================
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../config/app_router.dart';
import '../../config/app_theme.dart';
import '../../models/delivery_order.dart';
import '../../providers/booking_draft_provider.dart';

class BookingSpeedScreen extends StatefulWidget {
  const BookingSpeedScreen({super.key});

  @override
  State<BookingSpeedScreen> createState() => _BookingSpeedScreenState();
}

class _BookingSpeedScreenState extends State<BookingSpeedScreen> {
  late DeliverySpeed _speed;

  @override
  void initState() {
    super.initState();
    _speed = context.read<BookingDraftProvider>().speed;
  }

  void _saveAndContinue() {
    final draft = context.read<BookingDraftProvider>();
    if (!draft.hasDropoff) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add the drop-off address first')),
      );
      return;
    }

    draft.setSpeed(_speed);

    FocusScope.of(context).unfocus();
    context.push(AppRouter.bookingReview);
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<BookingDraftProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Speed')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            if (draft.hasDropoff) _parcelSummary(draft),
            const Text(
              'How fast should it get there?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'The price is shown on the review step before you confirm.',
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 16),
            _speedCard(
              speed: DeliverySpeed.standard,
              title: 'Standard',
              detail: 'Same day, within 3 to 5 hours',
              icon: Icons.schedule_outlined,
            ),
            const SizedBox(height: 10),
            _speedCard(
              speed: DeliverySpeed.express,
              title: 'Express',
              detail: 'Within 90 minutes, if a driver is nearby',
              icon: Icons.bolt_outlined,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveAndContinue,
              child: const Text('Save speed'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Demo mode: the booking stays on this device and no driver is '
              'called.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _parcelSummary(BookingDraftProvider draft) {
    final dropoff = draft.dropoff;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 16,
            color: AppTheme.textMuted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${_sizeLabel(draft.packageSize)} parcel to '
              '${dropoff?.address ?? 'the drop-off address'}',
              style: const TextStyle(fontSize: 13, color: AppTheme.textDark),
            ),
          ),
        ],
      ),
    );
  }

  String _sizeLabel(PackageSize size) {
    switch (size) {
      case PackageSize.small:
        return 'Small';
      case PackageSize.medium:
        return 'Medium';
      case PackageSize.large:
        return 'Large';
    }
  }

  Widget _speedCard({
    required DeliverySpeed speed,
    required String title,
    required String detail,
    required IconData icon,
  }) {
    final selected = _speed == speed;
    return InkWell(
      onTap: () => setState(() => _speed = speed),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppTheme.bgLight : AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.primaryColor : AppTheme.hairline,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle,
                size: 18,
                color: AppTheme.successGreen,
              ),
          ],
        ),
      ),
    );
  }
}
