import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout_plan.dart';
import '../models/workout_log.dart';

class StorageService {
  static const String _plansKey = 'workout_plans';
  static const String _logsKey = 'workout_logs';
  static const String _weeklyGoalKey = 'weekly_goal';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  // --- Plans ---

  Future<void> savePlans(List<WorkoutPlan> plans) async {
    final List<Map<String, dynamic>> plansJson = plans.map((p) => p.toJson()).toList();
    await _prefs.setString(_plansKey, jsonEncode(plansJson));
  }

  List<WorkoutPlan> loadPlans() {
    final String? plansString = _prefs.getString(_plansKey);
    if (plansString == null) {
      return [];
    }

    try {
      final List<dynamic> decodedList = jsonDecode(plansString) as List<dynamic>;
      return decodedList.map((e) => WorkoutPlan.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Error loading plans from storage: $e');
      return [];
    }
  }

  // --- Logs ---

  Future<void> saveLogs(List<WorkoutLog> logs) async {
    final List<Map<String, dynamic>> logsJson = logs.map((l) => l.toJson()).toList();
    await _prefs.setString(_logsKey, jsonEncode(logsJson));
  }

  List<WorkoutLog> loadLogs() {
    final String? logsString = _prefs.getString(_logsKey);
    if (logsString == null) {
      return [];
    }

    try {
      final List<dynamic> decodedList = jsonDecode(logsString) as List<dynamic>;
      return decodedList.map((e) => WorkoutLog.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Error loading logs from storage: $e');
      return [];
    }
  }

  // --- Weekly Goal ---

  Future<void> saveWeeklyGoal(int goal) async {
    await _prefs.setInt(_weeklyGoalKey, goal);
  }

  int loadWeeklyGoal() {
    return _prefs.getInt(_weeklyGoalKey) ?? 3; // Default to 3 workouts a week
  }
}
