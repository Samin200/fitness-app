import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/workout_plan.dart';
import 'dart:io' show Platform;

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  
  static const int _exactTimeBaseId = 1000;
  static const int _eveningBeforeBaseId = 2000;
  static const int _dailyWaterId = 9999;

  NotificationService();

  Future<void> init() async {
    if (kIsWeb) return; // Notifications not supported in this web demo
    debugPrint('NotificationService: Initializing...');
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        debugPrint('Notification tapped: ${response.payload}');
      },
    );
  }

  Future<void> requestPermissions() async {
    if (kIsWeb) return;
    debugPrint('NotificationService: Requesting permissions...');
    if (!kIsWeb && (Platform.isIOS || Platform.isMacOS)) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
    } else if (Platform.isAndroid) {
      // Use permission_handler for Android 13+ and Exact Alarms
      Map<Permission, PermissionStatus> statuses = await [
        Permission.notification,
        Permission.scheduleExactAlarm,
      ].request();
      
      debugPrint('NotificationService: Permission statuses: $statuses');

      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      await androidImplementation?.requestNotificationsPermission();
      await androidImplementation?.requestExactAlarmsPermission();
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int dayOfWeek, int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    if (scheduledDate.isBefore(now)) {
       scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    while (scheduledDate.weekday != dayOfWeek) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  Future<void> scheduleWorkoutReminders(WorkoutPlan plan) async {
    if (kIsWeb) return;
    final int hash = plan.id.hashCode.abs() % 1000;
    
    // 1. Exact Time Reminder
    final exactTimeId = _exactTimeBaseId + hash;
    final exactScheduledDate = _nextInstanceOfTime(plan.dayOfWeek, plan.hour, plan.minute);
    
    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
          id: exactTimeId,
          title: 'Time to Train!',
          body: 'Your workout is scheduled now: ${plan.exercises.map((e) => e.exercise.name).join(", ")}',
          scheduledDate: exactScheduledDate,
          notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                  'workout_reminders', 'Workout Reminders',
                  channelDescription: 'Reminders for your scheduled workouts',
                  importance: Importance.max,
                  priority: Priority.high,
                  showWhen: true)),
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle);

      debugPrint('NotificationService: Scheduled exact reminder ($exactTimeId) for $exactScheduledDate');

      // 2. Evening Before Reminder
      final eveningBeforeId = _eveningBeforeBaseId + hash;
      int previousDay = plan.dayOfWeek - 1;
      if (previousDay == 0) previousDay = 7;
      
      final eveningScheduledDate = _nextInstanceOfTime(previousDay, 20, 0);

      String workoutDayName;
      switch (plan.dayOfWeek) {
        case 1: workoutDayName = 'Monday'; break;
        case 2: workoutDayName = 'Tuesday'; break;
        case 3: workoutDayName = 'Wednesday'; break;
        case 4: workoutDayName = 'Thursday'; break;
        case 5: workoutDayName = 'Friday'; break;
        case 6: workoutDayName = 'Saturday'; break;
        case 7: workoutDayName = 'Sunday'; break;
        default: workoutDayName = 'Tomorrow';
      }

      final formattedMinute = plan.minute.toString().padLeft(2, '0');
      final formattedHour = plan.hour > 12 ? plan.hour - 12 : (plan.hour == 0 ? 12 : plan.hour);
      final amPm = plan.hour >= 12 ? 'PM' : 'AM';
      final timeString = '$formattedHour:$formattedMinute $amPm';

      await flutterLocalNotificationsPlugin.zonedSchedule(
          id: eveningBeforeId,
          title: 'Upcoming Workout',
          body: 'Tomorrow\'s workout is on $workoutDayName at $timeString',
          scheduledDate: eveningScheduledDate,
          notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                  'workout_reminders', 'Workout Reminders',
                  channelDescription: 'Reminders for your scheduled workouts',
                  importance: Importance.defaultImportance,
                  priority: Priority.defaultPriority)),
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle);
      
      debugPrint('NotificationService: Scheduled evening reminder ($eveningBeforeId) for $eveningScheduledDate');
    } catch (e) {
      debugPrint('NotificationService ERROR scheduling: $e');
    }
  }

  Future<void> cancelWorkoutReminders(WorkoutPlan plan) async {
     final int hash = plan.id.hashCode.abs() % 1000;
     await flutterLocalNotificationsPlugin.cancel(id: _exactTimeBaseId + hash);
     await flutterLocalNotificationsPlugin.cancel(id: _eveningBeforeBaseId + hash);
  }

  Future<void> scheduleDailyWaterReminder() async {
     final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
     tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, 10, 0);
     if (scheduledDate.isBefore(now)) {
       scheduledDate = scheduledDate.add(const Duration(days: 1));
     }

     await flutterLocalNotificationsPlugin.zonedSchedule(
        id: _dailyWaterId,
        title: 'Stay Hydrated!',
        body: 'Time to drink some water 💧',
        scheduledDate: scheduledDate,
        notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
                'daily_reminders', 'Daily Reminders',
                channelDescription: 'General daily health reminders')),
        matchDateTimeComponents: DateTimeComponents.time,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle);
  }
}
