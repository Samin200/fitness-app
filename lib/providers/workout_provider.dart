import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout_plan.dart';
import '../models/workout_log.dart';
import '../services/storage_service.dart';

// --- Shared Preferences Provider ---
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize shared preferences before using');
});

// --- Storage Service Provider ---
final storageServiceProvider = Provider<StorageService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return StorageService(prefs);
});

// --- Workout State ---
class WorkoutState {
  final List<WorkoutPlan> plans;
  final List<WorkoutLog> logs;
  final int weeklyGoal;

  WorkoutState({
    required this.plans,
    required this.logs,
    required this.weeklyGoal,
  });

  WorkoutState copyWith({
    List<WorkoutPlan>? plans,
    List<WorkoutLog>? logs,
    int? weeklyGoal,
  }) {
    return WorkoutState(
      plans: plans ?? this.plans,
      logs: logs ?? this.logs,
      weeklyGoal: weeklyGoal ?? this.weeklyGoal,
    );
  }
}

// --- Workout Notifier ---
class WorkoutNotifier extends Notifier<WorkoutState> {
  late StorageService _storage;

  @override
  WorkoutState build() {
    _storage = ref.watch(storageServiceProvider);
    
    // Load initial data from storage
    return WorkoutState(
      plans: _storage.loadPlans(),
      logs: _storage.loadLogs(),
      weeklyGoal: _storage.loadWeeklyGoal(),
    );
  }

  // --- Plan Actions ---

  Future<void> addPlan(WorkoutPlan plan) async {
    final updatedPlans = [...state.plans, plan];
    state = state.copyWith(plans: updatedPlans);
    await _storage.savePlans(updatedPlans);
    // TODO: Schedule notification for this plan
  }

  Future<void> updatePlan(WorkoutPlan updatedPlan) async {
    final updatedPlans = state.plans.map((p) => p.id == updatedPlan.id ? updatedPlan : p).toList();
    state = state.copyWith(plans: updatedPlans);
    await _storage.savePlans(updatedPlans);
    // TODO: Update notification for this plan
  }

  Future<void> removePlan(String planId) async {
    final updatedPlans = state.plans.where((p) => p.id != planId).toList();
    state = state.copyWith(plans: updatedPlans);
    await _storage.savePlans(updatedPlans);
    // TODO: Cancel notification for this plan
  }

  // --- Log Actions ---

  Future<void> addLog(WorkoutLog log) async {
    final updatedLogs = [...state.logs, log];
    state = state.copyWith(logs: updatedLogs);
    await _storage.saveLogs(updatedLogs);
  }

  Future<void> updateWeeklyGoal(int goal) async {
    state = state.copyWith(weeklyGoal: goal);
    await _storage.saveWeeklyGoal(goal);
  }

  // --- Computed Properties ---

  int get currentStreak {
    if (state.logs.isEmpty) return 0;

    // Sort logs descending by date
    final sortedLogs = List<WorkoutLog>.from(state.logs)
      ..sort((a, b) => b.dateCompleted.compareTo(a.dateCompleted));

    int streak = 0;
    DateTime today = DateTime.now();
    DateTime dateToCheck = DateTime(today.year, today.month, today.day);

    for (var log in sortedLogs) {
      DateTime logDate = DateTime(log.dateCompleted.year, log.dateCompleted.month, log.dateCompleted.day);
      
      if (logDate.isAtSameMomentAs(dateToCheck)) {
        streak++;
        dateToCheck = dateToCheck.subtract(const Duration(days: 1));
      } else if (logDate.isBefore(dateToCheck.subtract(const Duration(days: 1)))) {
        // If there's a gap greater than 1 day, break the streak loop unless the gap is between today and yesterday
        // allowing the streak if they haven't worked out yet today.
         if (streak > 0 || logDate.isBefore(dateToCheck.subtract(const Duration(days: 2)))) {
           break;
         }
      }
    }
    return streak;
  }

  int get weeklyProgress {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final normalizedStart = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    
    return state.logs.where((l) => l.dateCompleted.isAfter(normalizedStart) || l.dateCompleted.isAtSameMomentAs(normalizedStart)).length;
  }
}

final workoutProvider = NotifierProvider<WorkoutNotifier, WorkoutState>(() => WorkoutNotifier());
