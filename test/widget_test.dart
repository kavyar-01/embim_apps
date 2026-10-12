<<<<<<< HEAD
import 'package:embim_apps/main.dart';
=======
// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:embim_car_detail/main.dart';
>>>>>>> fb5023e3ce684da70ebf3d821c9ed8cae292b9e7
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
<<<<<<< HEAD
<<<<<<< Updated upstream
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const EmbimApp());
=======
  setUp(() => useGoogleFonts = false);

  testWidgets('Landing page tampil di bingkai HP dengan navigasi bawah', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
>>>>>>> Stashed changes

    expect(find.byType(PhoneFrame), findsOneWidget);
    expect(find.text('Featured Vehicles'), findsOneWidget);
    expect(find.text('Daihatsu Sigra'), findsOneWidget);
    expect(find.text('Rp 250.000'), findsOneWidget);
    expect(find.byType(EmbimBottomNavBar), findsOneWidget);
    expect(find.text('My Booking'), findsOneWidget);
    expect(find.text('Maintenance'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
  });

  testWidgets('Tombol masih UI saja: tidak ada sidebar atau pesan', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.menu));
    await tester.tap(find.text('Sign Up'));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
=======
  test('Rupiah formatter uses Indonesian separators', () {
    expect(rupiah(750000), 'Rp 750.000');
    expect(rupiah(1500000), 'Rp 1.500.000');
    expect(rupiah(0), 'Rp 0');
>>>>>>> fb5023e3ce684da70ebf3d821c9ed8cae292b9e7
  });

  test('Booking total is based on calendar rental days', () {
    final request = BookingRequest(
      pickup: DateTime(2026, 10, 10),
      returnDate: DateTime(2026, 10, 12),
    );

    expect(request.days, 2);
    expect(request.total, 1500000);
  });

  test('Next calendar day crosses month and year boundaries', () {
    expect(
      nextCalendarDay(DateTime(2026, 12, 31)),
      DateTime(2027, 1, 1),
    );

    expect(
      nextCalendarDay(DateTime(2028, 2, 28)),
      DateTime(2028, 2, 29),
    );
  });

  testWidgets(
    'Details render and booking starts disabled',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const EmbimApp());
      await tester.pumpAndSettle();

      expect(find.text('EMBIM'), findsOneWidget);
      expect(find.text('TOYOTA FORTUNER'), findsOneWidget);

      final button = tester.widget<FilledButton>(
        find.widgetWithText(
          FilledButton,
          'Continue Booking',
        ),
      );

      expect(button.onPressed, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Host receives navigation callbacks',
    (tester) async {
      String? destination;

      await tester.pumpWidget(
        MaterialApp(
          home: CarDetailPage(
            onNavigate: (route) => destination = route,
          ),
        ),
      );

      await tester.tap(find.text('Login'));

      expect(destination, 'login');
    },
  );

  testWidgets(
    'Pickup opens a date picker',
    (tester) async {
      await tester.pumpWidget(const EmbimApp());

      final field = find.text('Select pickup date');

      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.pumpAndSettle();

      expect(find.byType(DatePickerDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Mobile navigation stays fixed when content scrolls',
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? destination;

      await tester.pumpWidget(
        MaterialApp(
          home: CarDetailPage(
            onNavigate: (route) => destination = route,
          ),
        ),
      );

      await tester.pumpAndSettle();

      final navigation = find.byType(MobileNavigationBar);
      final originalRect = tester.getRect(navigation);

      expect(
        tester.widget<MobileNavigationBar>(navigation).selectedIndex,
        0,
      );
      expect(originalRect.height, 64);

      await tester.ensureVisible(find.text('Toyota Innova'));
      await tester.pumpAndSettle();

      expect(tester.getRect(navigation), originalRect);

      await tester.tap(
        find.descendant(
          of: navigation,
          matching: find.text('Account'),
        ),
      );

      expect(destination, 'account');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Mobile navigation sends routes and respects host selection',
    (tester) async {
      final destinations = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: CarDetailPage(
            navigationIndex: 2,
            onNavigate: destinations.add,
          ),
        ),
      );

      final navigation = find.byType(MobileNavigationBar);

      for (final label in [
        'Home',
        'My Booking',
        'Maintenance',
        'Account',
      ]) {
        await tester.tap(
          find.descendant(
            of: navigation,
            matching: find.text(label),
          ),
        );

        await tester.pump();
      }

      expect(
        destinations,
        ['home', 'bookings', 'maintenance', 'account'],
      );

      final activeIcon = tester.widget<Icon>(
        find.descendant(
          of: navigation,
          matching: find.byIcon(Icons.build_outlined),
        ),
      );

      expect(activeIcon.color, primaryBlue);
      expect(
        tester.widget<MobileNavigationBar>(navigation).selectedIndex,
        2,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Mobile navigation fits narrow screens with enlarged text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;

      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(2),
              ),
              child: child!,
            );
          },
          home: Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: MobileNavigationBar(
              onNavigate: (_) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Maintenance'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
