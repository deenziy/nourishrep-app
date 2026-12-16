import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../services/nourish_ai_service.dart';
import '../../viewmodels/food_diary_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../viewmodels/workout_viewmodel.dart';
import '../widgets/markdown_text.dart';

class NourishAiPage extends StatefulWidget {
  const NourishAiPage({super.key});

  @override
  State<NourishAiPage> createState() => _NourishAiPageState();
}

class _NourishAiPageState extends State<NourishAiPage> {
  static const _suggestions = [
    'Menu apa yang cocok untuk sisa kalori hari ini?',
    'Bagaimana cara memenuhi target protein?',
    'Beri saran untuk latihan berikutnya',
  ];

  final _input = TextEditingController();
  final List<({bool fromUser, String text})> _messages = [];
  NourishAiService? _service;
  bool _busy = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  // Only what is needed for advice. Name and email are not sent.
  String _userContext() {
    final profile = context.read<ProfileViewModel>().profile;
    final target = context.read<ProfileViewModel>().target;
    final diary = context.read<FoodDiaryViewModel>();
    final workouts = context.read<WorkoutViewModel>();
    final today = DateTime.now();

    final foods = diary
        .getEntriesForDate(today)
        .map((e) => '${e.foodName} ${e.consumedGrams.round()} g')
        .join(', ');
    final sessions = workouts.sessions
        .take(3)
        .map(
          (s) =>
              '${s.date.day}/${s.date.month} ${s.name}: '
              '${s.exercises.map((e) => '${e.exerciseName} '
                  '${e.sets.length} sets, top ${e.topWeight} kg').join('; ')}',
        )
        .join(' | ');

    return '''
Profile: ${profile == null ? 'unknown' : '${profile.age} years, ${profile.gender.name}, ${profile.heightCm} cm, ${profile.weightKg} kg, activity ${profile.activityLevel.name}, goal ${profile.goal.name}'}
Food preferences / restrictions: ${profile?.foodPreferences ?? ''}
Daily target: ${target == null ? 'not set' : '${target.calories.round()} kcal, protein ${target.protein.round()} g, carbs ${target.carbohydrates.round()} g, fat ${target.fat.round()} g'}
Eaten today: ${diary.getTotalCalories(today).round()} kcal, protein ${diary.getTotalProtein(today).round()} g, carbs ${diary.getTotalCarbohydrates(today).round()} g, fat ${diary.getTotalFat(today).round()} g
Foods today: ${foods.isEmpty ? 'none logged' : foods}
Recent workouts: ${sessions.isEmpty ? 'none logged' : sessions}''';
  }

  Future<void> _send(String text) async {
    final message = text.trim();
    if (message.isEmpty || _busy) return;

    setState(() {
      _busy = true;
      _messages.add((fromUser: true, text: message));
      _input.clear();
    });

    // Empty placeholder, filled in while the answer arrives.
    _messages.add((fromUser: false, text: ''));

    void showAnswer(String text) {
      if (!mounted) return;
      setState(
        () => _messages[_messages.length - 1] = (fromUser: false, text: text),
      );
    }

    try {
      _service ??= NourishAiService(_userContext());
      await for (final answer in _service!.sendStream(message)) {
        showAnswer(answer);
      }
    } catch (error) {
      debugPrint('Nourish AI error: $error');
      showAnswer('Nourish AI is unavailable right now.\n\n$error');
    }

    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nourish AI')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'AI answers can be wrong and are not medical advice.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          Expanded(
            // Reversed, so the newest message stays visible.
            child: ListView(
              reverse: true,
              padding: const EdgeInsets.all(16),
              children: [
                if (_busy && (_messages.isEmpty || _messages.last.text.isEmpty))
                  const Center(child: CircularProgressIndicator()),
                for (final message in _messages.reversed)
                  if (message.text.isNotEmpty)
                    Align(
                      alignment: message.fromUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        constraints: const BoxConstraints(maxWidth: 520),
                        decoration: BoxDecoration(
                          color: message.fromUser
                              ? const Color(0xFFE8F0EA)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: message.fromUser
                            ? SelectableText(message.text)
                            : SelectionArea(child: MarkdownText(message.text)),
                      ),
                    ),
                if (_messages.isEmpty)
                  for (final suggestion in _suggestions.reversed)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ActionChip(
                        label: Text(suggestion),
                        onPressed: () => _send(suggestion),
                      ),
                    ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _input,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: _send,
                decoration: InputDecoration(
                  hintText: 'Ask about food or training...',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: 'Send',
                    icon: const Icon(Icons.send),
                    onPressed: _busy ? null : () => _send(_input.text),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
