/// ============================================================
/// booking_dropoff_screen.dart — Where the parcel is delivered
/// ============================================================
/// Second step of the courier booking flow: the drop-off address and
/// the person the driver hands the parcel to.
///
/// The pickup entered in the previous step is shown at the top, so the
/// customer can spot a wrong address before going further. Like the
/// pickup step, everything typed here lives in BookingDraftProvider and
/// nothing reaches the repository until the review step.
/// ============================================================
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../config/app_router.dart';
import '../../config/app_theme.dart';
import '../../models/delivery_order.dart';
import '../../providers/booking_draft_provider.dart';

class BookingDropoffScreen extends StatefulWidget {
  const BookingDropoffScreen({super.key});

  @override
  State<BookingDropoffScreen> createState() => _BookingDropoffScreenState();
}

class _BookingDropoffScreenState extends State<BookingDropoffScreen> {
  final _addressController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final stop = context.read<BookingDraftProvider>().dropoff;
    if (stop != null) {
      _addressController.text = stop.address;
      _nameController.text = stop.contactName;
      _phoneController.text = stop.contactPhone;
      _notesController.text = stop.notes;
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveAndContinue() {
    final draft = context.read<BookingDraftProvider>();
    if (!draft.hasPickup) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add the pickup address first')),
      );
      return;
    }

    final address = _addressController.text.trim();
    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add the drop-off address first')),
      );
      return;
    }

    draft.setDropoff(
      DeliveryStop(
        address: address,
        contactName: _nameController.text.trim(),
        contactPhone: _phoneController.text.trim(),
        notes: _notesController.text.trim(),
      ),
    );

    FocusScope.of(context).unfocus();
    context.push(AppRouter.bookingPackage);
  }

  @override
  Widget build(BuildContext context) {
    final pickup = context.watch<BookingDraftProvider>().pickup;

    return Scaffold(
      appBar: AppBar(title: const Text('Drop-off')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            if (pickup != null) _pickupSummary(pickup),
            const Text(
              'Where is the parcel going?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'The driver will call the number below when they arrive.',
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 20),
            _field(
              controller: _addressController,
              label: 'Drop-off address',
              hint: 'Street, building, floor',
              icon: Icons.flag_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 14),
            _field(
              controller: _nameController,
              label: 'Who receives it',
              hint: 'Name the driver should ask for',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 14),
            _field(
              controller: _phoneController,
              label: 'Phone at drop-off',
              hint: '01xxxxxxxxx',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 14),
            _field(
              controller: _notesController,
              label: 'Notes for the driver (optional)',
              hint: 'Gate code, floor, leave with the doorman',
              icon: Icons.sticky_note_2_outlined,
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveAndContinue,
              child: const Text('Save drop-off'),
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

  /// What the customer already entered, so a wrong pickup is easy to
  /// catch here instead of after the parcel is booked.
  Widget _pickupSummary(DeliveryStop pickup) {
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
          const Icon(Icons.check_circle, size: 18, color: AppTheme.successGreen),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Picking up from',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pickup.address,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
      ),
    );
  }
}
