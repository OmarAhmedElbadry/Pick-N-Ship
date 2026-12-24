import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:picknship/config/app_router.dart';
import 'package:picknship/config/demo_data.dart';
import 'package:picknship/models/delivery_order.dart';
import 'package:picknship/providers/booking_draft_provider.dart';
import 'package:picknship/screens/customer/booking_pickup_screen.dart';
import 'package:picknship/screens/customer/booking_dropoff_screen.dart';
import 'package:picknship/screens/customer/booking_package_screen.dart';
import 'package:picknship/screens/customer/booking_speed_screen.dart';
import 'package:picknship/screens/customer/booking_review_screen.dart';
import 'package:picknship/screens/customer/home_screen.dart';
import 'package:picknship/providers/auth_provider.dart';
import 'package:picknship/providers/cart_provider.dart';
import 'package:picknship/providers/order_provider.dart';
import 'package:picknship/providers/shop_provider.dart';
import 'package:picknship/services/delivery_repository.dart';
import 'package:picknship/services/demo_booking_confirmation.dart';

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
    expect(find.text('Express'), findsOneWidget);
    expect(draft.speed, DeliverySpeed.express);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(BookingSpeedScreen), findsOneWidget);
    expect(draft.speed, DeliverySpeed.express);
  });

  testWidgets('the courier demo entry is hidden outside demo mode', (
    tester,
  ) async {
    final previousMode = DemoData.isDemoMode;
    DemoData.isDemoMode = false;
    addTearDown(() => DemoData.isDemoMode = previousMode);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider<ShopProvider>(
            create: (_) => _OfflineShopProvider(),
          ),
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Browse categories'), findsOneWidget);
    expect(find.text('Send a parcel'), findsNothing);
  });

  testWidgets('the Home entry saves a demo booking through the full flow', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: AppRouter.home,
      routes: [
        GoRoute(path: AppRouter.home, builder: (_, _) => const HomeScreen()),
        AppRouter.bookingFlow,
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => ShopProvider()),
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    final entry = find.text('Send a parcel');
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.byType(BookingPickupScreen), findsOneWidget);

    final pickupAddress = find.widgetWithText(TextField, 'Pickup address');
    await tester.ensureVisible(pickupAddress);
    await tester.enterText(pickupAddress, '12 Abbas St, Heliopolis');
    final savePickup = find.widgetWithText(ElevatedButton, 'Save pickup');
    await tester.ensureVisible(savePickup);
    await tester.tap(savePickup);
    await tester.pumpAndSettle();
    expect(find.byType(BookingDropoffScreen), findsOneWidget);

    final dropoffAddress = find.widgetWithText(TextField, 'Drop-off address');
    await tester.ensureVisible(dropoffAddress);
    await tester.enterText(dropoffAddress, '4 Talaat Harb, Downtown');
    final saveDropoff = find.widgetWithText(ElevatedButton, 'Save drop-off');
    final dropoffScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      saveDropoff.hitTestable(),
      200,
      scrollable: dropoffScroll,
    );
    await tester.tap(saveDropoff);
    await tester.pumpAndSettle();
    expect(find.byType(BookingPackageScreen), findsOneWidget);

    final saveParcel = find.widgetWithText(ElevatedButton, 'Save parcel');
    final parcelScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      saveParcel.hitTestable(),
      200,
      scrollable: parcelScroll,
    );
    await tester.tap(saveParcel);
    await tester.pumpAndSettle();
    expect(find.byType(BookingSpeedScreen), findsOneWidget);

    final saveSpeed = find.widgetWithText(ElevatedButton, 'Save speed');
    final speedScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      saveSpeed.hitTestable(),
      200,
      scrollable: speedScroll,
    );
    await tester.tap(saveSpeed);
    await tester.pumpAndSettle();

    expect(find.byType(BookingReviewScreen), findsOneWidget);
    expect(find.text('12 Abbas St, Heliopolis'), findsOneWidget);
    expect(find.text('4 Talaat Harb, Downtown'), findsOneWidget);
    expect(find.text('Small, up to 2 kg'), findsOneWidget);
    expect(find.text('Standard'), findsOneWidget);

    final confirm = find.widgetWithText(ElevatedButton, 'Confirm demo booking');
    await tester.scrollUntilVisible(
      confirm.hitTestable(),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Demo price: EGP 48'), findsOneWidget);
    expect(find.text('Delivery timing is not estimated.'), findsOneWidget);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('Demo booking saved'), findsOneWidget);
    final repository = tester
        .element(find.byType(BookingReviewScreen))
        .read<InMemoryDeliveryRepository>();
    final record = (await repository.byCustomer(DemoData.demoUser.uid)).single;
    expect(record.status, DeliveryStatus.draft);
    expect(record.riderId, isNull);
    expect(record.deliveryFee, 48);
  });

  for (final (mode, complete, label) in [
    (true, true, 'Demo price: EGP 80'),
    (true, false, 'Add both addresses to see a demo sample.'),
    (false, true, 'A live price is not available yet.'),
  ]) {
    testWidgets('Review price with demo=$mode and complete=$complete', (
      tester,
    ) async {
      final previousMode = DemoData.isDemoMode;
      DemoData.isDemoMode = mode;
      addTearDown(() => DemoData.isDemoMode = previousMode);
      final router = buildRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      final draft = tester
          .element(find.byType(BookingPickupScreen))
          .read<BookingDraftProvider>();
      draft.setPickup(const DeliveryStop(address: '12 Abbas St, Heliopolis'));
      if (complete) {
        draft.setDropoff(
          const DeliveryStop(address: '4 Talaat Harb, Downtown'),
        );
      }
      draft.setSpeed(DeliverySpeed.express);
      router.push(AppRouter.bookingReview);
      await tester.pumpAndSettle();

      final price = find.text(label);
      await tester.scrollUntilVisible(
        price.hitTestable(),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(price, findsOneWidget);
      if (mode && complete) {
        expect(
          find.text('Demo sample only. No payment will be taken.'),
          findsOneWidget,
        );
      } else {
        expect(find.textContaining('EGP'), findsNothing);
      }
      final confirm = find.widgetWithText(
        ElevatedButton,
        'Confirm demo booking',
      );
      await tester.scrollUntilVisible(
        confirm.hitTestable(),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.widget<ElevatedButton>(confirm).onPressed,
        mode && complete ? isNotNull : isNull,
      );
    });
  }

  testWidgets('Review saves one demo record and shows it after a revisit', (
    tester,
  ) async {
    final router = buildRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    final pickup = tester.element(find.byType(BookingPickupScreen));
    final draft = pickup.read<BookingDraftProvider>()
      ..setPickup(const DeliveryStop(address: 'Maadi'))
      ..setDropoff(const DeliveryStop(address: 'Nasr City'));
    final repository = pickup.read<InMemoryDeliveryRepository>();
    final confirmation = pickup.read<DemoBookingConfirmation>();
    router.push(AppRouter.bookingReview);
    await tester.pumpAndSettle();

    final review = tester.element(find.byType(BookingReviewScreen));
    expect(review.read<BookingDraftProvider>(), same(draft));
    expect(review.read<DemoBookingConfirmation>(), same(confirmation));
    final button = find.widgetWithText(ElevatedButton, 'Confirm demo booking');
    await tester.scrollUntilVisible(
      button.hitTestable(),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Demo booking saved'), findsOneWidget);
    final saved = (await repository.byCustomer(DemoData.demoUser.uid)).single;

    router.pop();
    await tester.pumpAndSettle();
    draft.setDropoff(const DeliveryStop(address: 'Unsaved address'));
    router.push(AppRouter.bookingReview);
    await tester.pumpAndSettle();
    expect(find.text('Nasr City'), findsOneWidget);
    expect(find.text('Unsaved address'), findsNothing);
    final savedButton = find.widgetWithText(
      ElevatedButton,
      'Demo booking saved',
    );
    await tester.scrollUntilVisible(
      savedButton.hitTestable(),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.widget<ElevatedButton>(savedButton).onPressed, isNull);
    expect(await repository.byCustomer(DemoData.demoUser.uid), [saved]);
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

// The non-demo Home test must not run the ordinary Firestore shop query.
class _OfflineShopProvider extends ShopProvider {
  @override
  Future<void> loadShops() async {}
}
