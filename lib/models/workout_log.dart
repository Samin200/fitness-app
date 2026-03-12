import 'workout_plan.dart';

enum Feeling {
  great,
  okay,
  tired,
}

class CompletedExerciseLog {
  final PlannedExercise plannedExercise;
  final int actualSets;
  final int actualReps;

  const CompletedExerciseLog({
    required this.plannedExercise,
    required this.actualSets,
    required this.actualReps,
  });

  factory CompletedExerciseLog.fromJson(Map<String, dynamic> json) {
    return CompletedExerciseLog(
      plannedExercise: PlannedExercise.fromJson(json['plannedExercise'] as Map<String, dynamic>),
      actualSets: json['actualSets'] as int,
      actualReps: json['actualReps'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'plannedExercise': plannedExercise.toJson(),
      'actualSets': actualSets,
      'actualReps': actualReps,
    };
  }
}

class WorkoutLog {
  final String id;
  final String planId; // Reference to the plan that was completed
  final DateTime dateCompleted;
  final List<CompletedExerciseLog> exerciseLogs;
  final Feeling feeling;
  final String notes;

  const WorkoutLog({
    required this.id,
    required this.planId,
    required this.dateCompleted,
    required this.exerciseLogs,
    required this.feeling,
    this.notes = '',
  });

  factory WorkoutLog.fromJson(Map<String, dynamic> json) {
    return WorkoutLog(
      id: json['id'] as String,
      planId: json['planId'] as String,
      dateCompleted: DateTime.parse(json['dateCompleted'] as String),
      exerciseLogs: (json['exerciseLogs'] as List<dynamic>)
          .map((e) => CompletedExerciseLog.fromJson(e as Map<String, dynamic>))
          .toList(),
      feeling: Feeling.values.firstWhere(
        (e) => e.name == json['feeling'],
        orElse: () => Feeling.okay,
      ),
      notes: json['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'planId': planId,
      'dateCompleted': dateCompleted.toIso8601String(),
      'exerciseLogs': exerciseLogs.map((e) => e.toJson()).toList(),
      'feeling': feeling.name,
      'notes': notes,
    };
  }
}
