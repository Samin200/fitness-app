import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/workout_log.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';

class WorkoutSummaryScreen extends ConsumerStatefulWidget {
  final WorkoutLog log;

  const WorkoutSummaryScreen({super.key, required this.log});

  @override
  ConsumerState<WorkoutSummaryScreen> createState() => _WorkoutSummaryScreenState();
}

class _WorkoutSummaryScreenState extends ConsumerState<WorkoutSummaryScreen> {
  late ConfettiController _confettiController;
  Feeling _selectedFeeling = Feeling.okay;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    _confettiController.play();
    _selectedFeeling = widget.log.feeling;
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _saveAndExit() async {
    final updatedLog = WorkoutLog(
      id: widget.log.id,
      planId: widget.log.planId,
      dateCompleted: widget.log.dateCompleted,
      exerciseLogs: widget.log.exerciseLogs,
      feeling: _selectedFeeling,
      notes: widget.log.notes,
    );

    await ref.read(workoutProvider.notifier).addLog(updatedLog);
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalSets = widget.log.exerciseLogs.fold(0, (sum, item) => sum + item.actualSets);
    int totalReps = widget.log.exerciseLogs.fold(0, (sum, item) => sum + item.actualReps);

    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const FaIcon(FontAwesomeIcons.crown, color: Colors.amber, size: 60)
                      .animate()
                      .scale(duration: 600.ms, curve: Curves.elasticOut)
                      .then()
                      .shimmer(duration: 2.seconds),
                  const SizedBox(height: 24),
                  Text(
                    'UNSTOPPABLE',
                    style: GoogleFonts.spaceGrotesk(
                      color: AppTheme.electricCrimson,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                    ),
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),
                  const SizedBox(height: 8),
                  Text(
                    'SESSION COMPLETE. GOD MODE ACTIVE.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.spaceGrotesk(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate().fadeIn(delay: 600.ms),
                  const SizedBox(height: 40),
                  
                  // Stats Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.graphiteGrey,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: AppTheme.glassBorder, width: 2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatItem(label: 'TOTAL SETS', value: '$totalSets'),
                        Container(width: 1, height: 40, color: Colors.white10),
                        _StatItem(label: 'TOTAL REPS', value: '$totalReps'),
                      ],
                    ),
                  ).animate().fadeIn(delay: 800.ms).scale(),
                  
                  const SizedBox(height: 40),
                  
                  // Feeling Picker
                  Text(
                    'HOW DO YOU FEEL, WARRIOR?',
                    style: GoogleFonts.spaceGrotesk(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _FeelingButton(
                        feeling: Feeling.great,
                        emoji: '🤩',
                        label: 'GODLY',
                        isSelected: _selectedFeeling == Feeling.great,
                        onTap: () => setState(() => _selectedFeeling = Feeling.great),
                      ),
                      const SizedBox(width: 16),
                      _FeelingButton(
                        feeling: Feeling.okay,
                        emoji: '💪',
                        label: 'STRONG',
                        isSelected: _selectedFeeling == Feeling.okay,
                        onTap: () => setState(() => _selectedFeeling = Feeling.okay),
                      ),
                      const SizedBox(width: 16),
                      _FeelingButton(
                        feeling: Feeling.tired,
                        emoji: '🥵',
                        label: 'SPENT',
                        isSelected: _selectedFeeling == Feeling.tired,
                        onTap: () => setState(() => _selectedFeeling = Feeling.tired),
                      ),
                    ],
                  ).animate().fadeIn(delay: 1.seconds),
                  
                  const SizedBox(height: 60),
                  
                  // Finalize Button
                  SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: ElevatedButton(
                      onPressed: _saveAndExit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.electricCrimson,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        elevation: 12,
                        shadowColor: AppTheme.electricCrimson.withOpacity(0.5),
                      ),
                      child: Text(
                        'RETURN TO BASE',
                        style: GoogleFonts.spaceGrotesk(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          letterSpacing: 2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 1200.ms).slideY(begin: 0.5),
                ],
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [AppTheme.electricCrimson, Colors.white, Colors.amber],
            numberOfParticles: 20,
            gravity: 0.1,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.spaceGrotesk(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.spaceGrotesk(
            color: AppTheme.electricCrimson,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _FeelingButton extends StatelessWidget {
  final Feeling feeling;
  final String emoji;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FeelingButton({
    required this.feeling,
    required this.emoji,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: 300.ms,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.electricCrimson.withOpacity(0.2) : AppTheme.graphiteGrey,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.electricCrimson : Colors.white10,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.spaceGrotesk(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
