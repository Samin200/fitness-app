// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fitness_for_yasa/main.dart';
import 'package:fitness_for_yasa/providers/workout_provider.dart';
import 'package:fitness_for_yasa/services/notification_service.dart';

// NOTE: This file uses WidgetsFlutterBinding (not IntegrationTestWidgetsFlutterBinding)
// so it can be run with `flutter test integration_test/app_test.dart` on any
// machine without requiring a connected device or Xcode.
//
// To run as a true on-device integration test (requires a simulator/device):
//   Replace WidgetsFlutterBinding.ensureInitialized() with
//   IntegrationTestWidgetsFlutterBinding.ensureInitialized()
//   and run: flutter test integration_test/app_test.dart -d <device-id>

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Smoke test: App launches and shows home screen title',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final sharedPrefs = await SharedPreferences.getInstance();
    final notificationService = NotificationService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPrefs),
          notificationServiceProvider.overrideWithValue(notificationService),
        ],
        child: const FitnessForYasaApp(),
      ),
    );

    await tester.pumpAndSettle();

    // App bar title is visible
    expect(find.text('Fitness for Yasa'), findsOneWidget);
  });

  testWidgets('Home screen has Streak header text',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final sharedPrefs = await SharedPreferences.getInstance();
    final notificationService = NotificationService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPrefs),
          notificationServiceProvider.overrideWithValue(notificationService),
        ],
        child: const FitnessForYasaApp(),
      ),
    );

    await tester.pumpAndSettle();

    // Streak counter text is visible
    expect(find.textContaining('Streak'), findsOneWidget);
  });

  testWidgets('Home screen has a FAB to add a workout plan',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final sharedPrefs = await SharedPreferences.getInstance();
    final notificationService = NotificationService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPrefs),
          notificationServiceProvider.overrideWithValue(notificationService),
        ],
        child: const FitnessForYasaApp(),
      ),
    );

    await tester.pumpAndSettle();

    // FAB should be present
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('Tapping FAB opens Plan Editor screen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final sharedPrefs = await SharedPreferences.getInstance();
    final notificationService = NotificationService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPrefs),
          notificationServiceProvider.overrideWithValue(notificationService),
        ],
        child: const FitnessForYasaApp(),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Plan editor should say "Create Plan"
    expect(find.text('Create Plan'), findsOneWidget);
  });
}
