import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_for_yasa/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fitness_for_yasa/providers/workout_provider.dart';
import 'package:fitness_for_yasa/services/notification_service.dart';

void main() {
  testWidgets('App initializes', (WidgetTester tester) async {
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

    // Verify home screen is rendered
    expect(find.text('Fitness for Yasa'), findsOneWidget);
  });
}
