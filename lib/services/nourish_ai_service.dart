import 'package:firebase_ai/firebase_ai.dart';

// Chat with Gemini through Firebase AI Logic (no API key in the app).
class NourishAiService {
  static const _model = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.8-flash',
  );

  final ChatSession _chat;

  NourishAiService(String userContext)
    : _chat = FirebaseAI.googleAI()
          .generativeModel(
            model: _model,
            systemInstruction: Content.system('''
You are Nourish AI, a nutrition and workout assistant inside the NourishRep app.
Answer in the language the user writes in. Be concise and practical.
Use the user data below when relevant, and respect food restrictions.
You are not a doctor: do not diagnose, and suggest a professional for medical
conditions, pain or injuries. Never recommend extreme diets or very low calorie
intake. For users under 18, give no calorie targets or weight loss advice.
Only discuss nutrition, training and healthy habits.
Format: plain short paragraphs, "- " bullet lists, and **bold** for key
numbers. No tables, no headings, no nested lists.

USER DATA
$userContext'''),
          )
          .startChat();

  static bool _isBusy(Object error) {
    final text = '$error'.toLowerCase();

    return text.contains('overloaded') ||
        text.contains('503') ||
        text.contains('unavailable') ||
        text.contains('high demand');
  }

  // Yields the answer so far each time a new piece arrives. Retries a few
  // times when Google's servers are busy, but only before any text arrived.
  Stream<String> sendStream(String message) async* {
    for (var attempt = 1; ; attempt++) {
      var text = '';

      try {
        await for (final chunk in _chat.sendMessageStream(
          Content.text(message),
        )) {
          text += chunk.text ?? '';
          if (text.isNotEmpty) yield text;
        }
        if (text.isEmpty) yield 'No answer was returned. Try rephrasing.';
        return;
      } catch (error) {
        if (attempt >= 3 || text.isNotEmpty || !_isBusy(error)) rethrow;
        await Future<void>.delayed(Duration(seconds: attempt * 3));
      }
    }
  }
}
