import 'exercise.dart';

class PlannedExercise {
  final Exercise exercise;
  final int sets;
  final int reps; // Or duration in seconds for things like Planks

  const PlannedExercise({
    required this.exercise,
    this.sets = 3,
    this.reps = 10,
  });

  factory PlannedExercise.fromJson(Map<String, dynamic> json) {
    return PlannedExercise(
      exercise: Exercise.fromJson(json['exercise'] as Map<String, dynamic>),
      sets: json['sets'] as int,
      reps: json['reps'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exercise': exercise.toJson(),
      'sets': sets,
      'reps': reps,
    };
  }
}

class WorkoutPlan {
  final String id;
  final int dayOfWeek; // 1 = Monday, 7 = Sunday (matches DateTime.weekday)
  final int hour;
  final int minute;
  final List<PlannedExercise> exercises;

  const WorkoutPlan({
    required this.id,
    required this.dayOfWeek,
    required this.hour,
    required this.minute,
    required this.exercises,
  });

  factory WorkoutPlan.fromJson(Map<String, dynamic> json) {
    return WorkoutPlan(
      id: json['id'] as String,
      dayOfWeek: json['dayOfWeek'] as int,
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      exercises: (json['exercises'] as List<dynamic>)
          .map((e) => PlannedExercise.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dayOfWeek': dayOfWeek,
      'hour': hour,
      'minute': minute,
      'exercises': exercises.map((e) => e.toJson()).toList(),
    };
  }

  String get dayName {
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    return days[dayOfWeek - 1];
  }

  WorkoutPlan copyWith({
    String? id,
    int? dayOfWeek,
    int? hour,
    int? minute,
    List<PlannedExercise>? exercises,
  }) {
    return WorkoutPlan(
      id: id ?? this.id,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      exercises: exercises ?? this.exercises,
    );
  }
}
