import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:picknship/config/app_router.dart';
import 'package:picknship/models/delivery_order.dart';
import 'package:picknship/providers/booking_draft_provider.dart';
import 'package:picknship/screens/customer/booking_pickup_screen.dart';
import 'package:picknship/screens/customer/booking_dropoff_screen.dart';
import 'package:picknship/screens/customer/booking_package_screen.dart';
import 'package:picknship/screens/customer/booking_speed_screen.dart';
import 'package:picknship/screens/customer/booking_review_screen.dart';

void main() {
  GoRouter buildRouter() => GoRouter(
    initialLocation: AppRouter.bookingPickup,
    routes: [AppRouter.bookingFlow],
  );

  testWidgets('every booking route builds its step screen', (tester) async {
    final router = buildRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.byType(BookingPickupScreen), findsOneWidget);
    expect(find.text('Pickup'), findsOneWidget);

    router.push(AppRouter.bookingDropoff);
    await tester.pumpAndSettle();
    expect(find.byType(BookingDropoffScreen), findsOneWidget);
    expect(find.text('Drop-off'), findsOneWidget);

    router.push(AppRouter.bookingPackage);
    await tester.pumpAndSettle();
    expect(find.byType(BookingPackageScreen), findsOneWidget);
    expect(find.text('Parcel'), findsOneWidget);

    router.push(AppRouter.bookingSpeed);
    await tester.pumpAndSettle();
    expect(find.byType(BookingSpeedScreen), findsOneWidget);
    expect(find.text('Speed'), findsOneWidget);

    router.push(AppRouter.bookingReview);
    await tester.pumpAndSettle();
    expect(find.byType(BookingReviewScreen), findsOneWidget);
    expect(find.text('Review'), findsOneWidget);
  });

  testWidgets('the review step reads the draft from the provider', (
    tester,
  ) async {
    final router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    final draft = tester
        .element(find.byType(BookingPickupScreen))
        .read<BookingDraftProvider>();
    draft.setPickup(const DeliveryStop(address: '12 Abbas St, Heliopolis'));
    draft.setDropoff(const DeliveryStop(address: '4 Talaat Harb, Downtown'));

    router.push(AppRouter.bookingReview);
    await tester.pumpAndSettle();

    expect(find.text('12 Abbas St, Heliopolis'), findsOneWidget);
    expect(find.text('4 Talaat Harb, Downtown'), findsOneWidget);
  });
}
