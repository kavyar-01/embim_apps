import 'package:embim_apps/landing_page.dart';
import 'package:embim_apps/main.dart' show EmbimApp;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Landing page renders core content', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());

    expect(find.text('EMBIM'), findsWidgets);
    expect(find.text('Featured Vehicles'), findsOneWidget);
    expect(find.text('Daihatsu Sigra'), findsOneWidget);
    expect(find.byType(EmbimBottomNavBar), findsOneWidget);
    expect(find.text('My Booking'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
  });

  testWidgets('Account opens login and create account opens registration', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EmbimApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.byType(EmbimBottomNavBar), findsOneWidget);

    await tester.tap(find.text('Create New Account'));
    await tester.pumpAndSettle();

    expect(find.text('Create New Account!'), findsOneWidget);
  });
}
