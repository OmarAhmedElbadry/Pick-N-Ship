/// ============================================================
/// booking_package_screen.dart — What is in the parcel
/// ============================================================
/// Third step of the courier booking flow: how big the parcel is and a
/// short description of it.
///
/// Size is what the price bracket will be built on later, so the cards
/// say what fits instead of just small/medium/large. The answer is kept
/// in BookingDraftProvider and a valid save moves on to the speed step;
/// nothing is saved or sent from here.
/// ============================================================
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../config/app_router.dart';
import '../../config/app_theme.dart';
import '../../models/delivery_order.dart';
import '../../providers/booking_draft_provider.dart';

class BookingPackageScreen extends StatefulWidget {
  const BookingPackageScreen({super.key});

  @override
  State<BookingPackageScreen> createState() => _BookingPackageScreenState();
}

class _BookingPackageScreenState extends State<BookingPackageScreen> {
  final _descriptionController = TextEditingController();
  late PackageSize _size;

  @override
  void initState() {
    super.initState();
    final draft = context.read<BookingDraftProvider>();
    _size = draft.packageSize;
    _descriptionController.text = draft.packageDescription;
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveAndContinue() {
    final draft = context.read<BookingDraftProvider>();
    if (!draft.hasDropoff) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add the drop-off address first')),
      );
      return;
    }

    draft.setPackage(
      size: _size,
      description: _descriptionController.text.trim(),
    );

    FocusScope.of(context).unfocus();
    context.push(AppRouter.bookingSpeed);
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<BookingDraftProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Parcel')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            if (draft.hasDropoff) _routeSummary(draft),
            const Text(
              'How big is the parcel?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pick the closest size. The driver checks it at pickup.',
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 16),
            _sizeCard(
              size: PackageSize.small,
              title: 'Small',
              detail: 'Envelope or small box, up to 2 kg',
              icon: Icons.inventory_2_outlined,
            ),
            const SizedBox(height: 10),
            _sizeCard(
              size: PackageSize.medium,
              title: 'Medium',
              detail: 'Shoebox or bag, up to 10 kg',
              icon: Icons.shopping_bag_outlined,
            ),
            const SizedBox(height: 10),
            _sizeCard(
              size: PackageSize.large,
              title: 'Large',
              detail: 'Carton, up to 25 kg',
              icon: Icons.local_shipping_outlined,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'What is inside? (optional)',
                hintText: 'Documents, a phone, a birthday gift',
                prefixIcon: Icon(Icons.description_outlined),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveAndContinue,
              child: const Text('Save parcel'),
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

  Widget _routeSummary(BookingDraftProvider draft) {
    final pickup = draft.pickup;
    final dropoff = draft.dropoff;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _summaryLine(Icons.place_outlined, 'From', pickup?.address ?? ''),
          const SizedBox(height: 8),
          _summaryLine(Icons.flag_outlined, 'To', dropoff?.address ?? ''),
        ],
      ),
    );
  }

  Widget _summaryLine(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppTheme.textMuted),
        const SizedBox(width: 8),
        SizedBox(
          width: 44,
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
    );
  }

  Widget _sizeCard({
    required PackageSize size,
    required String title,
    required String detail,
    required IconData icon,
  }) {
    final selected = _size == size;
    return InkWell(
      onTap: () => setState(() => _size = size),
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
