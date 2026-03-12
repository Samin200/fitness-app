import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/workout_provider.dart';
import '../models/workout_plan.dart';
import '../theme/app_theme.dart';
import 'plan_editor_screen.dart';
import 'workout_session_screen.dart';
import 'history_screen.dart';
import '../providers/ai_coach_provider.dart';
import '../providers/qwen_coach_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  // Helper to determine if a specific day has a planned workout
  bool _hasWorkoutOnDay(DateTime day, List<WorkoutPlan> plans) {
     return plans.any((plan) => plan.dayOfWeek == day.weekday);
  }

  // Helper to determine if a specific day has a completed log
  bool _hasCompletedWorkout(DateTime day, WidgetRef ref) {
    final logs = ref.watch(workoutProvider).logs;
    return logs.any((log) => 
      log.dateCompleted.year == day.year &&
      log.dateCompleted.month == day.month &&
      log.dateCompleted.day == day.day
    );
  }

  @override
  Widget build(BuildContext context) {
    final workoutState = ref.watch(workoutProvider);
    final streak = ref.watch(workoutProvider.notifier).currentStreak;
    final weeklyProgress = ref.watch(workoutProvider.notifier).weeklyProgress;
    final weeklyGoal = workoutState.weeklyGoal;
    final theme = Theme.of(context);

    // Find plans for selected day
    final selectedDayPlans = workoutState.plans
        .where((p) => p.dayOfWeek == (_selectedDay?.weekday ?? _focusedDay.weekday))
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      appBar: AppBar(
        backgroundColor: AppTheme.pureBlack,
        title: Text(
          'FITNESS APP',
          style: GoogleFonts.spaceGrotesk(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            color: AppTheme.electricCrimson,
          ),
        ),
        actions: [
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.robot, size: 20),
            onPressed: () => _showAISettings(context, ref),
            color: AppTheme.electricCrimson,
          ),
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.clockRotateLeft, size: 20),
            onPressed: () {
               Navigator.push(
                 context,
                 MaterialPageRoute(builder: (context) => const HistoryScreen()),
               );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Crimson Pulse Header: Streak & Weekly Goal
            Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.graphiteGrey,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.glassBorder, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.electricCrimson.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CURRENT STREAK',
                            style: GoogleFonts.spaceGrotesk(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '$streak',
                                style: GoogleFonts.spaceGrotesk(
                                  color: AppTheme.electricCrimson,
                                  fontSize: 48,
                                  fontWeight: FontWeight.w900,
                                ),
                              ).animate(onPlay: (controller) => controller.repeat())
                                .shimmer(duration: 2.seconds, color: Colors.white24),
                              const SizedBox(width: 4),
                              Text(
                                'DAYS',
                                style: GoogleFonts.spaceGrotesk(
                                  color: AppTheme.electricCrimson,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      CircularPercentIndicator(
                        radius: 45.0,
                        lineWidth: 8.0,
                        percent: (weeklyProgress / weeklyGoal).clamp(0.0, 1.0),
                        center: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$weeklyProgress/$weeklyGoal',
                              style: GoogleFonts.spaceGrotesk(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'GOAL',
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 8,
                                color: Colors.white60,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        progressColor: AppTheme.electricCrimson,
                        backgroundColor: Colors.white10,
                        circularStrokeCap: CircularStrokeCap.round,
                        animation: true,
                        animationDuration: 1000,
                      ).animate().scale(delay: 200.ms, curve: Curves.elasticOut),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2),
            
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Calendar View
                  Card(
                    color: AppTheme.graphiteGrey,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TableCalendar(
                        firstDay: DateTime.utc(2023, 1, 1),
                        lastDay: DateTime.utc(2030, 12, 31),
                        focusedDay: _focusedDay,
                        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                        onDaySelected: (selectedDay, focusedDay) {
                          setState(() {
                            _selectedDay = selectedDay;
                            _focusedDay = focusedDay;
                          });
                        },
                        calendarFormat: CalendarFormat.week,
                        headerStyle: HeaderStyle(
                          formatButtonVisible: false,
                          titleCentered: true,
                          titleTextStyle: GoogleFonts.spaceGrotesk(color: Colors.white, fontWeight: FontWeight.bold),
                          leftChevronIcon: const Icon(Icons.chevron_left, color: AppTheme.electricCrimson),
                          rightChevronIcon: const Icon(Icons.chevron_right, color: AppTheme.electricCrimson),
                        ),
                        daysOfWeekStyle: DaysOfWeekStyle(
                          weekdayStyle: GoogleFonts.spaceGrotesk(color: Colors.white70),
                          weekendStyle: GoogleFonts.spaceGrotesk(color: AppTheme.electricCrimson),
                        ),
                        calendarStyle: CalendarStyle(
                          defaultTextStyle: GoogleFonts.spaceGrotesk(color: Colors.white),
                          weekendTextStyle: GoogleFonts.spaceGrotesk(color: AppTheme.electricCrimson),
                          selectedDecoration: const BoxDecoration(
                            color: AppTheme.electricCrimson,
                            shape: BoxShape.circle,
                          ),
                          todayDecoration: BoxDecoration(
                            color: AppTheme.electricCrimson.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                        ),
                        calendarBuilders: CalendarBuilders(
                          markerBuilder: (context, date, events) {
                            if (_hasCompletedWorkout(date, ref)) {
                               return Positioned(
                                 bottom: 1,
                                 child: Container(
                                   decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.greenAccent),
                                   width: 6,
                                   height: 6,
                                 ),
                               ).animate().scale();
                            } else if (_hasWorkoutOnDay(date, workoutState.plans)) {
                               return Positioned(
                                 bottom: 1,
                                 child: Container(
                                   decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.electricCrimson),
                                   width: 6,
                                   height: 6,
                                 ),
                               );
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 24),
                  
                  // Selected Day Schedule
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: Text(
                      'DAILY AGENDA',
                      style: GoogleFonts.spaceGrotesk(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  if (selectedDayPlans.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Text(
                          'Rest day! No workouts planned.',
                          style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    ...selectedDayPlans.map((plan) {
                       final isCompleted = _hasCompletedWorkout(_selectedDay!, ref);
                       // Quick format for time AM/PM
                       final timeStr = TimeOfDay(hour: plan.hour, minute: plan.minute).format(context);
                       
                       return Card(
                         margin: const EdgeInsets.only(bottom: 16),
                         color: AppTheme.graphiteGrey,
                         shape: RoundedRectangleBorder(
                           borderRadius: BorderRadius.circular(20),
                           side: BorderSide(
                             color: isCompleted ? Colors.greenAccent.withOpacity(0.5) : AppTheme.glassBorder,
                             width: 1,
                           ),
                         ),
                         child: ListTile(
                           contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                           leading: Container(
                             width: 48,
                             height: 48,
                             decoration: BoxDecoration(
                               color: isCompleted ? Colors.greenAccent.withOpacity(0.1) : AppTheme.electricCrimson.withOpacity(0.1),
                               shape: BoxShape.circle,
                             ),
                             child: Center(
                               child: FaIcon(
                                 isCompleted ? FontAwesomeIcons.check : FontAwesomeIcons.bolt,
                                 color: isCompleted ? Colors.greenAccent : AppTheme.electricCrimson,
                                 size: 20,
                               ),
                             ),
                           ),
                           title: Text(
                             'PLAN: $timeStr',
                             style: GoogleFonts.spaceGrotesk(
                               fontWeight: FontWeight.w900,
                               color: Colors.white,
                               letterSpacing: 1,
                             ),
                           ),
                           subtitle: Text(
                             '${plan.exercises.length} EXERCISES',
                             style: GoogleFonts.spaceGrotesk(
                               color: Colors.white60,
                               fontSize: 12,
                               fontWeight: FontWeight.bold,
                             ),
                           ),
                           trailing: isCompleted 
                             ? Container(
                                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                 decoration: BoxDecoration(
                                   color: Colors.greenAccent.withOpacity(0.1),
                                   borderRadius: BorderRadius.circular(20),
                                 ),
                                 child: Text(
                                   'DONE',
                                   style: GoogleFonts.spaceGrotesk(
                                     color: Colors.greenAccent,
                                     fontWeight: FontWeight.bold,
                                     fontSize: 10,
                                   ),
                                 ),
                               )
                             : ElevatedButton(
                                 onPressed: () {
                                   if (isSameDay(_selectedDay, DateTime.now())) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => WorkoutSessionScreen(plan: plan),
                                        ),
                                      );
                                   } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Focus on today, warrior. ⚔️')),
                                      );
                                   }
                                 },
                                 style: ElevatedButton.styleFrom(
                                   backgroundColor: AppTheme.electricCrimson,
                                   padding: const EdgeInsets.symmetric(horizontal: 20),
                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                 ),
                                 child: Text(
                                   'START',
                                   style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold),
                                 ),
                               ),
                         ),
                       ).animate().slideX(begin: 0.2, duration: 400.ms, curve: Curves.easeOutQuad);
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PlanEditorScreen(
                initialDate: _selectedDay ?? DateTime.now(),
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAISettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.graphiteGrey,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final qwenModel = ref.watch(qwenModelProvider);

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI COACH CONFIGURATION',
                    style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.electricCrimson,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const FaIcon(FontAwesomeIcons.circleCheck, color: Colors.greenAccent, size: 14),
                      const SizedBox(width: 8),
                      Text(
                        'STATUS: OFFLINE-READY (OLLAMA)',
                        style: GoogleFonts.spaceGrotesk(
                          color: Colors.greenAccent,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'SELECT LOCAL QWEN MODEL',
                    style: GoogleFonts.spaceGrotesk(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: QwenModel.values.map((m) {
                      final isSelected = qwenModel == m;
                      return ChoiceChip(
                        label: Text(m.name.replaceAll('qwen', 'Qwen ')),
                        selected: isSelected,
                        onSelected: (_) => ref.read(qwenModelProvider.notifier).setModel(m),
                        selectedColor: AppTheme.electricCrimson,
                        labelStyle: GoogleFonts.spaceGrotesk(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Note: Ensure Ollama is running at http://localhost:11434 before starting your session.',
                    style: GoogleFonts.spaceGrotesk(
                      color: Colors.white24,
                      fontSize: 10,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
