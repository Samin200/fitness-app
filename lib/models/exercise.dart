class Exercise {
  final String id;
  final String name;
  final String instructions;
  final String? gifPath;

  const Exercise({
    required this.id,
    required this.name,
    required this.instructions,
    this.gifPath,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      instructions: json['instructions'] as String? ?? '',
      gifPath: json['gifPath'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'instructions': instructions,
      'gifPath': gifPath,
    };
  }
}

// Predefined list of common exercises
final List<Exercise> predefinedExercises = [
  const Exercise(
    id: 'ex_1',
    name: 'Push-ups',
    instructions: 'Start in a plank position. Lower your body until your chest nearly touches the floor. Push back up to the starting position.',
    gifPath: 'assets/exercises/pushups.gif',
  ),
  const Exercise(
    id: 'ex_2',
    name: 'Squats',
    instructions: 'Stand with feet shoulder-width apart. Lower your hips as if sitting in a chair. Keep your chest up and back straight. Return to standing.',
    gifPath: 'assets/exercises/squats.gif',
  ),
  const Exercise(
    id: 'ex_3',
    name: 'Planks',
    instructions: 'Hold a push-up position but rest on your elbows. Keep your body in a straight line from head to heels. Engage your core.',
    gifPath: 'assets/exercises/planks.gif',
  ),
  const Exercise(
    id: 'ex_4',
    name: 'Burpees',
    instructions: 'From standing, drop into a squat, kick feet back for a push-up, jump feet back in, and jump up with hands in the air.',
  ),
  const Exercise(
    id: 'ex_5',
    name: 'Lunges',
    instructions: 'Step one foot forward and lower your hips until both knees are bent at a 90-degree angle. Push back to starting position.',
  ),
  const Exercise(
    id: 'ex_6',
    name: 'Pull-ups',
    instructions: 'Hang from a bar with palms facing away. Pull your body up until your chin is over the bar. Lower back down with control.',
  ),
  const Exercise(
    id: 'ex_7',
    name: 'Jumping Jacks',
    instructions: 'Jump while spreading your legs and clapping hands overhead. Jump back to starting position.',
  ),
  const Exercise(
    id: 'ex_8',
    name: 'Running',
    instructions: 'Move at a steady pace faster than a walk. Maintain a good posture and breathe steadily.',
  ),
  const Exercise(
    id: 'ex_9',
    name: 'Deadlifts',
    instructions: 'With a weighted bar on the floor, bend at hips and knees, grab the bar, and stand up while keeping your back straight.',
  ),
  const Exercise(
    id: 'ex_10',
    name: 'Yoga',
    instructions: 'Perform a series of postures and breathing exercises to improve flexibility, strength, and mental focus.',
  ),
];
