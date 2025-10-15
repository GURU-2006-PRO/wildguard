import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../domain/entities/chat_message.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

final aiAssistantProvider = StateNotifierProvider<AiAssistantNotifier, List<ChatMessage>>((ref) {
  return AiAssistantNotifier();
});

class AiAssistantNotifier extends StateNotifier<List<ChatMessage>> {
  AiAssistantNotifier() : super([]);

  final GenerativeModel _model = GenerativeModel(
    model: 'gemini-pro',
    apiKey: 'AIzaSyCI-iL4uLqE4im7jsi9k-Eb6huhFG7mQz0', // Replace with actual API key from secure storage
  );
  final FlutterTts _flutterTts = FlutterTts();
  final SpeechToText _speechToText = SpeechToText();
  String _currentLanguage = 'en-US';

  Future<void> initializeSpeech() async {
    await _speechToText.initialize();
  }

  Future<void> setLanguage(String languageCode) async {
    _currentLanguage = languageCode;
    switch (languageCode) {
      case 'hi-IN':
        await _flutterTts.setLanguage('hi-IN');
        break;
      case 'mr-IN':
        await _flutterTts.setLanguage('mr-IN');
        break;
      default:
        await _flutterTts.setLanguage('en-US');
    }
  }

  Future<void> startListening() async {
    await _speechToText.listen(
      onResult: (result) {
        if (result.finalResult) {
          addUserMessage(result.recognizedWords);
        }
      },
      localeId: _currentLanguage,
    );
  }

  void stopListening() {
    _speechToText.stop();
  }

  Future<void> addUserMessage(String text) async {
    final message = ChatMessage(
      text: text,
      isUser: true,
      language: _currentLanguage,
      timestamp: DateTime.now(),
    );
    state = [...state, message];
    await generateResponse(text);
  }

  Future<void> generateResponse(String userInput) async {
    try {
      final content = [Content.text(userInput)];
      final response = await _model.generateContent(content);
      final botMessage = ChatMessage(
        text: response.text ?? 'Sorry, I could not generate a response.',
        isUser: false,
        language: _currentLanguage,
        timestamp: DateTime.now(),
      );
      state = [...state, botMessage];
      await speakResponse(botMessage.text);
    } catch (e) {
      final errorMessage = ChatMessage(
        text: 'Sorry, an error occurred while generating the response.',
        isUser: false,
        language: _currentLanguage,
        timestamp: DateTime.now(),
      );
      state = [...state, errorMessage];
    }
  }

  Future<void> speakResponse(String text) async {
    await _flutterTts.speak(text);
  }

  void clearChat() {
    state = [];
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _speechToText.stop();
    super.dispose();
  }
}