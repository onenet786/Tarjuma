import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  static final SpeechService _instance = SpeechService._internal();
  factory SpeechService() => _instance;
  SpeechService._internal();

  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isListening = false;
  bool _ttsInitialized = false;
  bool _speechInitialized = false;

  final StreamController<String> _transcriptController = StreamController<String>.broadcast();
  Stream<String> get transcriptStream => _transcriptController.stream;

  Future<void> initialize() async {
    await _initTts();
    await _initSpeech();
  }

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.45);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _ttsInitialized = true;
    } catch (e) {
      debugPrint('TTS init error: $e');
    }
  }

  Future<void> _initSpeech() async {
    try {
      final status = await Permission.microphone.request();
      if (status.isGranted) {
        _speechInitialized = await _speech.initialize(
          onError: (error) => debugPrint('Speech error: $error'),
          onStatus: (status) => debugPrint('Speech status: $status'),
        );
      } else {
        debugPrint('Microphone permission denied');
      }
    } catch (e) {
      debugPrint('Speech init error: $e');
    }
  }

  Future<void> speak(String text, {String language = 'en-US'}) async {
    if (!_ttsInitialized) await _initTts();
    try {
      await _tts.setLanguage(language);
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS speak error: $e');
    }
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
  }

  Future<bool> startListening({String localeId = 'ur_PK'}) async {
    if (!_speechInitialized) await _initSpeech();
    if (!_speechInitialized) return false;

    if (_isListening) {
      await stopListening();
      return false;
    }

    _isListening = true;
    _transcriptController.add('');

    try {
      await _speech.listen(
        onResult: (result) {
          final text = result.recognizedWords;
          _transcriptController.add(text);
          if (result.finalResult) {
            _isListening = false;
          }
        },
        listenOptions: stt.SpeechListenOptions(
          localeId: localeId,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          cancelOnError: true,
          listenMode: stt.ListenMode.confirmation,
        ),
      );
      return true;
    } catch (e) {
      debugPrint('Listen error: $e');
      _isListening = false;
      return false;
    }
  }

  Future<void> stopListening() async {
    _isListening = false;
    await _speech.stop();
  }

  bool get isListening => _isListening && _speech.isListening;

  Future<List<String>> getAvailableLanguages() async {
    if (!_ttsInitialized) await _initTts();
    final languages = await _tts.getLanguages;
    return (languages as List<dynamic>?)?.cast<String>() ?? ['en-US', 'ur-PK'];
  }

  void dispose() {
    _transcriptController.close();
    _speech.cancel();
    _tts.stop();
  }
}
