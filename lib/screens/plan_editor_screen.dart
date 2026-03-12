import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/exercise.dart';
import '../models/workout_plan.dart';
import '../providers/workout_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class PlanEditorScreen extends ConsumerStatefulWidget {
  final DateTime initialDate;

  const PlanEditorScreen({super.key, required this.initialDate});

  @override
  ConsumerState<PlanEditorScreen> createState() => _PlanEditorScreenState();
}

class _PlanEditorScreenState extends ConsumerState<PlanEditorScreen> {
  late int _selectedDayOfWeek;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);
  final List<PlannedExercise> _selectedExercises = [];

  @override
  void initState() {
    super.initState();
    _selectedDayOfWeek = widget.initialDate.weekday;
  }

  void _addExercise(Exercise exercise) {
    if (!_selectedExercises.any((e) => e.exercise.id == exercise.id)) {
      setState(() {
        // Default 3 sets of 10
        _selectedExercises.add(PlannedExercise(exercise: exercise));
      });
    }
  }

  void _removeExercise(PlannedExercise exercise) {
    setState(() {
      _selectedExercises.removeWhere((e) => e.exercise.id == exercise.exercise.id);
    });
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _savePlan() async {
    if (_selectedExercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one exercise.')),
      );
      return;
    }

    final newPlan = WorkoutPlan(
      id: const Uuid().v4(),
      dayOfWeek: _selectedDayOfWeek,
      hour: _selectedTime.hour,
      minute: _selectedTime.minute,
      exercises: _selectedExercises,
    );

    // Save to provider
    await ref.read(workoutProvider.notifier).addPlan(newPlan);
    
    // Schedule local notification
    await ref.read(notificationServiceProvider).scheduleWorkoutReminders(newPlan);

    if (mounted) {
       Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      appBar: AppBar(
        title: Text(
          'FORGE NEW PLAN',
          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w900, letterSpacing: 2),
        ),
        actions: [
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.check, color: AppTheme.electricCrimson, size: 20),
            onPressed: _savePlan,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Day Selector
            Text('CHOOSE YOUR DAY', style: GoogleFonts.spaceGrotesk(color: Colors.white70, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<int>(
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: AppTheme.electricCrimson,
                  selectedForegroundColor: Colors.white,
                  backgroundColor: AppTheme.graphiteGrey,
                  foregroundColor: Colors.white54,
                  side: const BorderSide(color: AppTheme.glassBorder),
                ),
                segments: const [
                  ButtonSegment(value: 1, label: Text('MON')),
                  ButtonSegment(value: 2, label: Text('TUE')),
                  ButtonSegment(value: 3, label: Text('WED')),
                  ButtonSegment(value: 4, label: Text('THU')),
                  ButtonSegment(value: 5, label: Text('FRI')),
                  ButtonSegment(value: 6, label: Text('SAT')),
                  ButtonSegment(value: 7, label: Text('SUN')),
                ],
                selected: {_selectedDayOfWeek},
                onSelectionChanged: (Set<int> newSelection) {
                  setState(() {
                    _selectedDayOfWeek = newSelection.first;
                  });
                },
              ),
            ),
            const SizedBox(height: 32),

            // Time Selector
            Text('ZERO HOUR', style: GoogleFonts.spaceGrotesk(color: Colors.white70, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
            const SizedBox(height: 12),
            Card(
              color: AppTheme.graphiteGrey,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppTheme.glassBorder)),
              child: ListTile(
                leading: const FaIcon(FontAwesomeIcons.clock, color: AppTheme.electricCrimson),
                title: Text(_selectedTime.format(context), style: GoogleFonts.spaceGrotesk(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                trailing: Text('SELECT', style: GoogleFonts.spaceGrotesk(color: AppTheme.electricCrimson, fontWeight: FontWeight.bold)),
                onTap: _pickTime,
              ),
            ),
            const SizedBox(height: 32),

            // Exercise List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('COMBAT MANEUVERS', style: GoogleFonts.spaceGrotesk(color: Colors.white70, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1)),
                TextButton.icon(
                  icon: const FaIcon(FontAwesomeIcons.plus, size: 12, color: AppTheme.electricCrimson),
                  label: Text('ADD', style: GoogleFonts.spaceGrotesk(color: AppTheme.electricCrimson, fontWeight: FontWeight.bold)),
                  onPressed: () {
                     _showAddExerciseModal(context);
                  },
                )
              ],
            ),
            const SizedBox(height: 12),
            
            if (_selectedExercises.isEmpty)
               Center(
                 child: Padding(
                   padding: const EdgeInsets.all(40.0),
                   child: Text('NO MANEUVERS ASSIGNED.\nMISSION START IS IMPOSSIBLE.', textAlign: TextAlign.center, 
                     style: GoogleFonts.spaceGrotesk(color: Colors.white10, fontWeight: FontWeight.bold)),
                 ),
               )
            else
               ListView.builder(
                 shrinkWrap: true,
                 physics: const NeverScrollableScrollPhysics(),
                 itemCount: _selectedExercises.length,
                 itemBuilder: (context, index) {
                   final pEx = _selectedExercises[index];
                   return Card(
                     margin: const EdgeInsets.only(bottom: 12),
                     color: AppTheme.graphiteGrey,
                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppTheme.glassBorder)),
                     child: ListTile(
                       title: Text(pEx.exercise.name.toUpperCase(), style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: Colors.white)),
                       subtitle: Text('${pEx.sets} SETS • ${pEx.reps} REPS', style: GoogleFonts.spaceGrotesk(color: AppTheme.electricCrimson, fontSize: 10, fontWeight: FontWeight.bold)),
                       trailing: IconButton(
                         icon: const FaIcon(FontAwesomeIcons.circleMinus, color: Colors.redAccent, size: 20),
                         onPressed: () => _removeExercise(pEx),
                       ),
                     ),
                   );
                 },
               )
          ],
        ),
      ),
    );
  }

  void _showAddExerciseModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.graphiteGrey,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32)), side: BorderSide(color: AppTheme.electricCrimson)),
      builder: (context) {
         return Container(
           padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
           child: Column(
             mainAxisSize: MainAxisSize.min,
             children: [
               Text('RECRUIT EXERCISE', style: GoogleFonts.spaceGrotesk(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1)),
               const SizedBox(height: 24),
               Expanded(
                 child: ListView.builder(
                    itemCount: predefinedExercises.length,
                    itemBuilder: (context, index) {
                      final ex = predefinedExercises[index];
                      final isSelected = _selectedExercises.any((e) => e.exercise.id == ex.id);
                      return ListTile(
                        title: Text(ex.name.toUpperCase(), style: GoogleFonts.spaceGrotesk(color: isSelected ? AppTheme.electricCrimson : Colors.white, fontWeight: FontWeight.bold)),
                        trailing: isSelected ? const FaIcon(FontAwesomeIcons.check, color: AppTheme.electricCrimson, size: 16) : null,
                        onTap: () {
                           if (!isSelected) {
                              _addExercise(ex);
                              Navigator.pop(context);
                           }
                        },
                      );
                    },
                 ),
               ),
             ],
           ),
         );
      }
    );
  }
}
