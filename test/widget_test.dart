import 'package:embim_apps/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
  });
}
