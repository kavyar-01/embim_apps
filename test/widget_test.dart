import 'package:embim_apps/car_catalog.dart';
import 'package:embim_apps/detail_car.dart';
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

    await tester.pumpWidget(const EmbimApp());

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

  testWidgets('View All navigates to Car Catalog page', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EmbimApp());
    await tester.pumpAndSettle();

    final viewAllFinder = find.text('View All');
    await tester.scrollUntilVisible(
      viewAllFinder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(viewAllFinder);
    await tester.pumpAndSettle();

    expect(find.text('Car Catalog'), findsOneWidget);
    expect(find.byType(CarCatalogPage), findsOneWidget);
  });

  testWidgets('Tapping top car in Car Catalog navigates to Car Detail page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EmbimApp());
    await tester.pumpAndSettle();

    final viewAllFinder = find.text('View All');
    await tester.scrollUntilVisible(
      viewAllFinder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(viewAllFinder);
    await tester.pumpAndSettle();

    expect(find.byType(CarCatalogPage), findsOneWidget);

    final viewDetailsFinder = find.text('View Details').first;
    await tester.scrollUntilVisible(
      viewDetailsFinder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(viewDetailsFinder);
    await tester.pumpAndSettle();

    expect(find.byType(CarDetailPage), findsOneWidget);
    expect(find.text('Back to Cars'), findsOneWidget);
  });
}

