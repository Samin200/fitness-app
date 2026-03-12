import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/workout_provider.dart';
import '../models/workout_log.dart';
import '../theme/app_theme.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch logs and sort descending
    final logs = ref.watch(workoutProvider).logs.toList()
      ..sort((a, b) => b.dateCompleted.compareTo(a.dateCompleted));

    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      appBar: AppBar(
        title: Text(
          'WARRIOR LEGACY',
          style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w900, letterSpacing: 2),
        ),
      ),
      body: logs.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   const FaIcon(FontAwesomeIcons.clockRotateLeft, size: 64, color: Colors.white10),
                   const SizedBox(height: 24),
                   Text(
                      'THE ARCHIVES ARE EMPTY.\nGO MAKE SOME HISTORY. ⚔️',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.spaceGrotesk(color: Colors.white24, fontWeight: FontWeight.bold),
                   ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20.0),
              itemCount: logs.length,
              itemBuilder: (context, index) {
                final log = logs[index];
                return _LogCard(log: log).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.1);
              },
            ),
    );
  }
}

class _LogCard extends StatelessWidget {
  final WorkoutLog log;

  const _LogCard({required this.log});

  String _getFeelingEmoji() {
    switch (log.feeling) {
      case Feeling.great:
        return '😄 Great';
      case Feeling.okay:
        return '🙂 Okay';
      case Feeling.tired:
        return '🥵 Tired';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateStr = DateFormat('EEEE, MMM d, yyyy - h:mm a').format(log.dateCompleted);

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      color: AppTheme.graphiteGrey,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppTheme.glassBorder, width: 1),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
          collapsedShape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
          title: Text(
            dateStr.toUpperCase(),
            style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.white),
          ),
          subtitle: Text(
            '${log.exerciseLogs.length} EXERCISES CRUSHED',
            style: GoogleFonts.spaceGrotesk(color: AppTheme.electricCrimson, fontSize: 10, fontWeight: FontWeight.bold),
          ),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.greenAccent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const FaIcon(FontAwesomeIcons.check, color: Colors.greenAccent, size: 16),
          ),
          children: [
             Padding(
               padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   const Divider(color: Colors.white10, height: 32),
                   Row(
                     children: [
                       Text('ENERGY: ', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: Colors.white60, fontSize: 12)),
                       Text(_getFeelingEmoji(), style: const TextStyle(color: Colors.white)),
                     ],
                   ),
                   if (log.notes.isNotEmpty) ...[
                     const SizedBox(height: 12),
                     Text('INTEL:', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: Colors.white60, fontSize: 12)),
                     Text(log.notes, style: GoogleFonts.spaceGrotesk(fontStyle: FontStyle.italic, color: Colors.white70)),
                   ],
                   const SizedBox(height: 20),
                   Text('RESULTS:', style: GoogleFonts.spaceGrotesk(fontWeight: FontWeight.bold, color: Colors.white60, fontSize: 12)),
                   const SizedBox(height: 8),
                   ...log.exerciseLogs.map((eLog) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(eLog.plannedExercise.exercise.name.toUpperCase(), 
                              style: GoogleFonts.spaceGrotesk(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                            Text('${eLog.actualSets}S • ${eLog.actualReps}R', 
                              style: GoogleFonts.spaceGrotesk(color: AppTheme.electricCrimson, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                      );
                   }),
                 ],
               ),
             )
          ],
        ),
      ),
    );
  }
}
