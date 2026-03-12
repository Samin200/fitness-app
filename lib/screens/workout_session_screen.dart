import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:vibration/vibration.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../models/workout_plan.dart';
import '../models/workout_log.dart';
import '../providers/workout_provider.dart';
import '../providers/ai_coach_provider.dart';
import '../theme/app_theme.dart';
import 'workout_summary_screen.dart';

class WorkoutSessionScreen extends ConsumerStatefulWidget {
  final WorkoutPlan plan;

  const WorkoutSessionScreen({super.key, required this.plan});

  @override
  ConsumerState<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  // Map of exercise ID to a tuple of (Actual Sets, Actual Reps)
  final Map<String, _ExerciseLogData> _exerciseLogs = {};
  Feeling _feeling = Feeling.okay;
  final TextEditingController _notesController = TextEditingController();

  // Timer State
  Timer? _restTimer;
  int _remainingSeconds = 0;
  bool _isTimerActive = false;
  int _defaultRestTime = 60;

  @override
  void initState() {
    super.initState();
    // Pre-fill the logs with target values assuming they complete it perfectly
    for (var ex in widget.plan.exercises) {
      _exerciseLogs[ex.exercise.id] = _ExerciseLogData(
        actualSets: ex.sets,
        actualReps: ex.reps,
      );
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _restTimer?.cancel();
    super.dispose();
  }

  void _startTimer(int seconds) {
    _restTimer?.cancel();
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      Vibration.vibrate(duration: 50);
    }
    setState(() {
      _remainingSeconds = seconds;
      _isTimerActive = true;
    });
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
        if (_remainingSeconds <= 5 && _remainingSeconds > 0) {
          if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
            Vibration.vibrate(duration: 30);
          }
        }
      } else {
        timer.cancel();
        if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
          Vibration.vibrate(pattern: [0, 200, 100, 200]);
        }
        setState(() {
          _isTimerActive = false;
        });
        _showTimerCompleteDialog();
      }
    });
  }

  void _showTimerCompleteDialog() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Rest time is over! Next set?'),
        backgroundColor: Colors.blueAccent,
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _cancelTimer() {
    _restTimer?.cancel();
    setState(() {
      _isTimerActive = false;
      _remainingSeconds = 0;
    });
  }

  void _showAICoachSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _AICoachBottomSheet(planName: widget.plan.dayName),
    );
  }

  void _showInstructions(String name, String instructions, String? gifPath) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.transparent,
        contentPadding: EdgeInsets.zero,
        content: Container(
          decoration: BoxDecoration(
            color: AppTheme.graphiteGrey,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.electricCrimson, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppTheme.electricCrimson.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (gifPath != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    gifPath,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 180,
                      color: Colors.white10,
                      child: const Center(child: Icon(Icons.image_not_supported, color: Colors.white24)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
              Text(
                name.toUpperCase(),
                style: GoogleFonts.spaceGrotesk(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.electricCrimson,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                instructions,
                style: GoogleFonts.spaceGrotesk(color: Colors.white70, fontSize: 16, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('LOUD AND CLEAR'),
                ),
              ),
            ],
          ),
        ).animate().scale(curve: Curves.easeOutBack),
      ),
    );
  }

  Future<void> _completeWorkout() async {
    final List<CompletedExerciseLog> finalLogs = [];
    
    for (var plannedEx in widget.plan.exercises) {
      final logData = _exerciseLogs[plannedEx.exercise.id]!;
      finalLogs.add(CompletedExerciseLog(
        plannedExercise: plannedEx,
        actualSets: logData.actualSets,
        actualReps: logData.actualReps,
      ));
    }

    final newLog = WorkoutLog(
      id: const Uuid().v4(),
      planId: widget.plan.id,
      dateCompleted: DateTime.now(),
      exerciseLogs: finalLogs,
      feeling: _feeling,
      notes: _notesController.text,
    );

    // Instead of just popping, navigate to summary
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => WorkoutSummaryScreen(log: newLog),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      appBar: AppBar(
        title: Text(
          'CRIMSON PULSE',
          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w900, letterSpacing: 2),
        ),
        actions: [
          IconButton(
            onPressed: _showAICoachSheet,
            icon: const FaIcon(FontAwesomeIcons.robot, color: AppTheme.electricCrimson),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'EXECUTE PLAN',
                    style: GoogleFonts.spaceGrotesk(
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      fontSize: 20,
                      letterSpacing: 1,
                    ),
                  ),
                  if (_isTimerActive)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.electricCrimson.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.electricCrimson, width: 1),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.timer, color: AppTheme.electricCrimson, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'REST: ${(_remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(_remainingSeconds % 60).toString().padLeft(2, '0')}',
                            style: GoogleFonts.spaceGrotesk(
                              color: AppTheme.electricCrimson,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _cancelTimer,
                            child: const Icon(Icons.close, color: AppTheme.electricCrimson, size: 16),
                          ),
                        ],
                      ),
                    ).animate(onPlay: (c) => c.repeat(reverse: true))
                     .custom(builder: (context, value, child) => Container(
                       decoration: BoxDecoration(
                         boxShadow: [
                           BoxShadow(
                             color: AppTheme.electricCrimson.withOpacity(0.3 * value),
                             blurRadius: 10 * value,
                             spreadRadius: 2 * value,
                           )
                         ]
                       ),
                       child: child,
                     )),
                ],
              ),
            const SizedBox(height: 16),
            
            // Exercise Checklist & Log
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.plan.exercises.length,
              itemBuilder: (context, index) {
                 final ex = widget.plan.exercises[index];
                 final logData = _exerciseLogs[ex.exercise.id]!;
                 
                 return Card(
                   margin: const EdgeInsets.only(bottom: 20),
                   color: AppTheme.graphiteGrey,
                   shape: RoundedRectangleBorder(
                     borderRadius: BorderRadius.circular(24),
                     side: const BorderSide(color: AppTheme.glassBorder, width: 1),
                   ),
                   child: Padding(
                     padding: const EdgeInsets.all(20.0),
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             Expanded(
                               child: Column(
                                 crossAxisAlignment: CrossAxisAlignment.start,
                                 children: [
                                   Text(ex.exercise.name.toUpperCase(), 
                                     style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
                                   Text('GOAL: ${ex.sets} SETS • ${ex.reps} REPS', 
                                     style: GoogleFonts.spaceGrotesk(color: AppTheme.electricCrimson, fontWeight: FontWeight.bold, fontSize: 12)),
                                 ],
                               ),
                             ),
                             IconButton(
                               onPressed: () => _showInstructions(ex.exercise.name, ex.exercise.instructions, ex.exercise.gifPath),
                               icon: const FaIcon(FontAwesomeIcons.circleInfo, color: Colors.white54, size: 20),
                             ),
                           ],
                         ),
                         const SizedBox(height: 24),
                         Row(
                           children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('SETS DONE', style: GoogleFonts.spaceGrotesk(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold)),
                                  Row(
                                    children: [
                                      _CircularButton(
                                        icon: Icons.remove, 
                                        onPressed: () {
                                          if (logData.actualSets > 0) {
                                            setState(() => logData.actualSets--);
                                          }
                                        },
                                      ),
                                      const SizedBox(width: 12),
                                      Text('${logData.actualSets}', style: GoogleFonts.spaceGrotesk(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
                                      const SizedBox(width: 12),
                                      _CircularButton(
                                        icon: Icons.add, 
                                        onPressed: () {
                                          setState(() => logData.actualSets++);
                                          if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
                                            Vibration.vibrate(duration: 40);
                                          }
                                          _startTimer(_defaultRestTime); // Auto-start rest timer
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('REPS', style: GoogleFonts.spaceGrotesk(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold)),
                                  Row(
                                    children: [
                                      _CircularButton(
                                        icon: Icons.remove, 
                                        onPressed: () {
                                          if (logData.actualReps > 0) {
                                            setState(() => logData.actualReps--);
                                          }
                                        },
                                      ),
                                      const SizedBox(width: 12),
                                      Text('${logData.actualReps}', style: GoogleFonts.spaceGrotesk(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
                                      const SizedBox(width: 12),
                                      _CircularButton(
                                        icon: Icons.add, 
                                        onPressed: () {
                                          setState(() => logData.actualReps++);
                                          if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
                                            Vibration.vibrate(duration: 40);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                           ],
                         ),
                       ],
                     ),
                   ),
                 ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1);
              },
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 24),
            
            // Feelings & Notes
            Text('How did it feel?', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SegmentedButton<Feeling>(
              segments: const [
                ButtonSegment(value: Feeling.great, label: Text('Great 😄')),
                ButtonSegment(value: Feeling.okay, label: Text('Okay 🙂')),
                ButtonSegment(value: Feeling.tired, label: Text('Tired 🥵')),
              ],
              selected: {_feeling},
              onSelectionChanged: (Set<Feeling> newSelection) {
                setState(() {
                  _feeling = newSelection.first;
                });
              },
            ),
            const SizedBox(height: 24),
            
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Workout Notes (Optional)',
                border: OutlineInputBorder(),
                hintText: 'Felt strong today, increased weight...',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            
            // Done Button
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _completeWorkout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.electricCrimson,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 8,
                  shadowColor: AppTheme.electricCrimson.withOpacity(0.5),
                ),
                child: Text('LOG FINAL RESULTS', 
                  style: GoogleFonts.spaceGrotesk(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 2)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _CircularButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  const _CircularButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white10),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _AICoachBottomSheet extends ConsumerStatefulWidget {
  final String planName;
  const _AICoachBottomSheet({required this.planName});

  @override
  ConsumerState<_AICoachBottomSheet> createState() => _AICoachBottomSheetState();
}

class _AICoachBottomSheetState extends ConsumerState<_AICoachBottomSheet> {
  final TextEditingController _chatController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(aiCoachProvider);
    final streak = ref.watch(workoutProvider.notifier).currentStreak;

    return Container(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: AppTheme.graphiteGrey,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: AppTheme.electricCrimson, width: 2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const FaIcon(FontAwesomeIcons.fire, color: AppTheme.electricCrimson),
                const SizedBox(width: 12),
                Text('IGNIS: AI COACH', 
                  style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w900, fontSize: 20, color: Colors.white)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.pureBlack,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white10),
              ),
              child: aiState.when(
                data: (response) => Text(
                  response ?? "Ready to crush this session? Ask me anything or just start moving. I'm watching. 👁️",
                  style: GoogleFonts.spaceGrotesk(color: Colors.white, fontSize: 16, height: 1.4),
                ),
                loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.electricCrimson)),
                error: (e, _) => Text('Ignis is currently offline: $e', style: const TextStyle(color: Colors.redAccent)),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Talk to Ignis...',
                      hintStyle: const TextStyle(color: Colors.white24),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton.filled(
                  onPressed: () {
                    if (_chatController.text.isNotEmpty) {
                      ref.read(aiCoachProvider.notifier).getCoachAdvice(
                        currentWorkoutName: widget.planName, 
                        streak: streak, 
                        mood: 'Unknown',
                        userQuestion: _chatController.text,
                      );
                      _chatController.clear();
                    }
                  },
                  style: IconButton.styleFrom(backgroundColor: AppTheme.electricCrimson),
                  icon: const FaIcon(FontAwesomeIcons.arrowUp, color: Colors.white, size: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseLogData {
  int actualSets;
  int actualReps;
  _ExerciseLogData({required this.actualSets, required this.actualReps});
}
