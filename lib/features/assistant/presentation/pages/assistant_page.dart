import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../sos/presentation/widgets/sos_button.dart';

class AssistantPage extends ConsumerStatefulWidget {
  const AssistantPage({super.key});

  @override
  ConsumerState<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends ConsumerState<AssistantPage> {
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  bool _isListening = false;
  String _lastWords = '';
  String _selectedLanguage = 'en-US'; // Default to English
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _initTts();
  }

  Future<void> _initSpeech() async {
    await _speechToText.initialize();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage(_selectedLanguage);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.9);

    _flutterTts.setCompletionHandler(() {
      setState(() {
        _isSpeaking = false;
      });
    });
  }

  Future<void> _startListening() async {
    if (!_isListening) {
      if (await _speechToText.initialize()) {
        setState(() {
          _isListening = true;
        });
        await _speechToText.listen(
          onResult: _onSpeechResult,
          localeId: _selectedLanguage,
        );
      }
    }
  }

  Future<void> _stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      setState(() {
        _isListening = false;
      });
    }
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      _lastWords = result.recognizedWords;
    });
    if (!_speechToText.isListening) {
      _processQuery(_lastWords);
    }
  }

  Future<void> _speak(String text) async {
    if (_isSpeaking) {
      await _flutterTts.stop();
    }

    setState(() {
      _isSpeaking = true;
    });

    await _flutterTts.speak(text);
  }

  Future<void> _processQuery(String query) async {
    // TODO: Implement AI processing logic here
    // For now, just echo back
    String response = _selectedLanguage.startsWith('mr') 
        ? 'तुमचा संदेश मिळाला: $query'
        : 'I received your message: $query';
    await _speak(response);
  }

  void _toggleLanguage() {
    setState(() {
      if (_selectedLanguage == 'en-US') {
        _selectedLanguage = 'mr-IN';
        _flutterTts.setLanguage('mr-IN');
      } else {
        _selectedLanguage = 'en-US';
        _flutterTts.setLanguage('en-US');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedLanguage.startsWith('mr') ? 'सहाय्यक' : 'Assistant',
          style: AppTextStyles.h6,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.language),
            onPressed: _toggleLanguage,
            tooltip: _selectedLanguage.startsWith('mr') ? 'भाषा बदला' : 'Change Language',
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      _lastWords.isEmpty
                          ? (_selectedLanguage.startsWith('mr')
                              ? 'मदतीसाठी बोला...'
                              : 'Speak for assistance...')
                          : _lastWords,
                      style: AppTextStyles.body1,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: GestureDetector(
                  onTapDown: (_) => _startListening(),
                  onTapUp: (_) => _stopListening(),
                  onTapCancel: _stopListening,
                  child: Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isListening ? AppColors.forestGreen : AppColors.grey300,
                    ),
                    child: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      size: 40,
                      color: _isListening ? Colors.white : AppColors.grey600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 80), // Space for SOS button
            ],
          ),
          // SOS Button
          Positioned(
            bottom: 16,
            right: 16,
            child: SOSButton(
              onPressed: () {
                // TODO: Implement SOS logic
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _speechToText.cancel();
    _flutterTts.stop();
    super.dispose();
  }
}