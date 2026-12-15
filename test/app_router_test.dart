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

  testWidgets('saving a valid pickup opens drop-off and keeps the draft', (
    tester,
  ) async {
    final router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    final savePickup = find.widgetWithText(ElevatedButton, 'Save pickup');
    final pickupAddress = find.widgetWithText(TextField, 'Pickup address');
    await tester.ensureVisible(savePickup);
    await tester.tap(savePickup);
    await tester.pumpAndSettle();
    expect(find.text('Add the pickup address first'), findsOneWidget);
    expect(find.byType(BookingDropoffScreen), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.ensureVisible(pickupAddress);
    await tester.enterText(pickupAddress, '12 Abbas St, Heliopolis');
    await tester.ensureVisible(savePickup);
    await tester.tap(savePickup);
    await tester.pumpAndSettle();
    expect(find.byType(BookingDropoffScreen), findsOneWidget);
    expect(find.text('12 Abbas St, Heliopolis'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(BookingPickupScreen), findsOneWidget);
    final field = tester.widget<TextField>(pickupAddress);
    expect(field.controller!.text, '12 Abbas St, Heliopolis');
  });

  testWidgets('saving drop-off opens Parcel and keeps the draft', (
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
    router.push(AppRouter.bookingDropoff);
    await tester.pumpAndSettle();

    final saveDropoff = find.widgetWithText(ElevatedButton, 'Save drop-off');
    final fields = find.byType(Scrollable).first;
    final address = find.widgetWithText(TextField, 'Drop-off address');
    await tester.scrollUntilVisible(
      saveDropoff.hitTestable(),
      200,
      scrollable: fields,
    );
    await tester.tap(saveDropoff);
    await tester.pumpAndSettle();
    expect(find.text('Add the drop-off address first'), findsOneWidget);
    expect(find.byType(BookingPackageScreen), findsNothing);
    expect(draft.dropoff, isNull);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.ensureVisible(address);
    await tester.enterText(address, '  4 Talaat Harb, Downtown  ');
    await tester.scrollUntilVisible(
      saveDropoff.hitTestable(),
      200,
      scrollable: fields,
    );
    await tester.tap(saveDropoff);
    await tester.pumpAndSettle();
    expect(find.byType(BookingPackageScreen), findsOneWidget);
    expect(find.text('12 Abbas St, Heliopolis'), findsOneWidget);
    expect(find.text('4 Talaat Harb, Downtown'), findsOneWidget);
    expect(draft.dropoff?.address, '4 Talaat Harb, Downtown');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(BookingDropoffScreen), findsOneWidget);
    expect(
      tester.widget<TextField>(address).controller!.text.trim(),
      '4 Talaat Harb, Downtown',
    );
  });

  testWidgets('saving the parcel opens Speed and keeps the draft', (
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
    router.push(AppRouter.bookingPackage);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Medium'));
    await tester.pumpAndSettle();

    final description = find.widgetWithText(
      TextField,
      'What is inside? (optional)',
    );
    await tester.ensureVisible(description);
    await tester.enterText(description, '  Birthday gift  ');

    final saveParcel = find.widgetWithText(ElevatedButton, 'Save parcel');
    final fields = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      saveParcel.hitTestable(),
      200,
      scrollable: fields,
    );
    await tester.tap(saveParcel);
    await tester.pumpAndSettle();

    expect(find.byType(BookingSpeedScreen), findsOneWidget);
    expect(
      find.text('Medium parcel to 4 Talaat Harb, Downtown'),
      findsOneWidget,
    );
    expect(draft.packageSize, PackageSize.medium);
    expect(draft.packageDescription, 'Birthday gift');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(BookingPackageScreen), findsOneWidget);
    expect(
      tester.widget<TextField>(description).controller!.text.trim(),
      'Birthday gift',
    );
  });

  testWidgets('saving the speed opens Review with the whole booking', (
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
    draft.setPackage(size: PackageSize.medium, description: 'Birthday gift');
    router.push(AppRouter.bookingSpeed);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Express'));
    await tester.pumpAndSettle();

    final saveSpeed = find.widgetWithText(ElevatedButton, 'Save speed');
    final fields = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      saveSpeed.hitTestable(),
      200,
      scrollable: fields,
    );
    await tester.tap(saveSpeed);
    await tester.pumpAndSettle();

    expect(find.byType(BookingReviewScreen), findsOneWidget);
    expect(find.text('12 Abbas St, Heliopolis'), findsOneWidget);
    expect(find.text('4 Talaat Harb, Downtown'), findsOneWidget);
    expect(find.text('Medium, up to 10 kg'), findsOneWidget);
    expect(find.text('Birthday gift'), findsOneWidget);
    expect(find.text('Express, within 90 minutes'), findsOneWidget);
    expect(draft.speed, DeliverySpeed.express);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(BookingSpeedScreen), findsOneWidget);
    expect(draft.speed, DeliverySpeed.express);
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
