import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'qwen_coach_provider.dart';

// Unified AI Coach Engine Manager (Local First)
final aiCoachProvider = NotifierProvider<AICoachNotifier, AsyncValue<String?>>(() {
  return AICoachNotifier();
});

class AICoachNotifier extends Notifier<AsyncValue<String?>> {
  @override
  AsyncValue<String?> build() {
    // Watch local Qwen provider to trigger rebuilds
    ref.watch(qwenCoachProvider);
    return const AsyncValue.data(null);
  }

  Future<void> getCoachAdvice({
    required String currentWorkoutName,
    required int streak,
    required String mood,
    String? userQuestion,
  }) async {
    // Delegates directly to the local Qwen provider
    await ref.read(qwenCoachProvider.notifier).getCoachAdvice(
      currentWorkoutName: currentWorkoutName,
      streak: streak,
      mood: mood,
      userQuestion: userQuestion,
    );
    state = ref.read(qwenCoachProvider);
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}
