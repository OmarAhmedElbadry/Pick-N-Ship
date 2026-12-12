/// ============================================================
/// booking_pickup_screen.dart — Where the parcel is collected
/// ============================================================
/// First step of the courier booking flow: the pickup address and the
/// person the driver asks for there.
///
/// What the customer types is kept in BookingDraftProvider, so the
/// later steps can read it back and the review screen can show it.
/// Demo mode note: this screen only fills the draft; nothing is saved
/// until the review step hands the order to the repository.
/// ============================================================
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../config/app_router.dart';
import '../../config/app_theme.dart';
import '../../models/delivery_order.dart';
import '../../providers/booking_draft_provider.dart';

class BookingPickupScreen extends StatefulWidget {
  const BookingPickupScreen({super.key});

  @override
  State<BookingPickupScreen> createState() => _BookingPickupScreenState();
}

class _BookingPickupScreenState extends State<BookingPickupScreen> {
  final _addressController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Coming back to this step shows what was already typed.
    final draft = context.read<BookingDraftProvider>();
    final stop = draft.pickup;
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
    final address = _addressController.text.trim();
    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add the pickup address first')),
      );
      return;
    }

    context.read<BookingDraftProvider>().setPickup(
      DeliveryStop(
        address: address,
        contactName: _nameController.text.trim(),
        contactPhone: _phoneController.text.trim(),
        notes: _notesController.text.trim(),
      ),
    );

    FocusScope.of(context).unfocus();
    context.push(AppRouter.bookingDropoff);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pickup')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            const Text(
              'Where should the driver collect the parcel?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Be specific: street, building, floor, and a landmark if the '
              'address is hard to find.',
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 20),
            _field(
              controller: _addressController,
              label: 'Pickup address',
              hint: 'Street, building, floor',
              icon: Icons.place_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 14),
            _field(
              controller: _nameController,
              label: 'Who is handing it over',
              hint: 'Name the driver should ask for',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 14),
            _field(
              controller: _phoneController,
              label: 'Phone at pickup',
              hint: '01xxxxxxxxx',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 14),
            _field(
              controller: _notesController,
              label: 'Notes for the driver (optional)',
              hint: 'Gate code, floor, what the parcel looks like',
              icon: Icons.sticky_note_2_outlined,
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveAndContinue,
              child: const Text('Save pickup'),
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
