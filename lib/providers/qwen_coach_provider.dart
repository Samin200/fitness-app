import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

enum QwenModel {
  qwen06b('qwen3:0.6b'),
  qwen2b('qwen3:2b');

  final String id;
  const QwenModel(this.id);
}

class QwenModelNotifier extends Notifier<QwenModel> {
  @override
  QwenModel build() => QwenModel.qwen2b;

  void setModel(QwenModel model) => state = model;
}

final qwenModelProvider = NotifierProvider<QwenModelNotifier, QwenModel>(() {
  return QwenModelNotifier();
});

final qwenOllamaUrlProvider = Provider<String>((ref) {
  // Local host for Ollama - works offline
  return 'http://localhost:11434/api/chat'; 
});

class QwenCoachNotifier extends Notifier<AsyncValue<String?>> {
  @override
  AsyncValue<String?> build() {
    return const AsyncValue.data(null);
  }

  Future<void> getCoachAdvice({
    required String currentWorkoutName,
    required int streak,
    required String mood,
    String? userQuestion,
  }) async {
    final model = ref.read(qwenModelProvider);
    final baseUrl = ref.read(qwenOllamaUrlProvider);

    state = const AsyncValue.loading();

    try {
      final prompt = '''
You are Ignis, a strict yet highly motivational AI coach for a fitness app.
Your tone is "Crimson Pulse": intense, energetic, and slightly dominant/strict but always encouraging.
Use frequent fire emojis (🔥) and high-energy words.
Always keep responses short (under 3 sentences).

Context:
- Workout: $currentWorkoutName
- Streak: $streak days
- User Feeling: $mood
- User Question: ${userQuestion ?? "Give me a motivation boost for my next set!"}
''';

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': model.id,
          'messages': [
            {'role': 'user', 'content': prompt}
          ],
          'stream': false,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['message']['content'] as String;
        state = AsyncValue.data(content.trim());
      } else {
        throw Exception('Local model not running. Start Ollama and try again.');
      }
    } catch (e, st) {
      debugPrint('Qwen Error: $e');
      state = AsyncValue.error('Local model not running. Start Ollama and try again.', st);
    }
  }

  void reset() {
    state = const AsyncValue.data(null);
  }
}

final qwenCoachProvider = NotifierProvider<QwenCoachNotifier, AsyncValue<String?>>(() {
  return QwenCoachNotifier();
});
