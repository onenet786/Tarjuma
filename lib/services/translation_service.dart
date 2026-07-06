import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import '../constants/data.dart';

class TranslationResult {
  final String sourceText;
  final String translatedText;
  final String romanUrdu;
  final String sourceLanguage;
  final String targetLanguage;
  final bool fromCache;
  final String? error;

  TranslationResult({
    required this.sourceText,
    required this.translatedText,
    required this.romanUrdu,
    required this.sourceLanguage,
    required this.targetLanguage,
    this.fromCache = false,
    this.error,
  });
}

class TranslationService {
  static final TranslationService _instance = TranslationService._internal();
  factory TranslationService() => _instance;
  TranslationService._internal();

  String? _googleApiKey;
  String? _openAiApiKey;
  String? _geminiApiKey;

  void setApiKeys({String? googleApiKey, String? openAiApiKey, String? geminiApiKey}) {
    _googleApiKey = googleApiKey;
    _openAiApiKey = openAiApiKey;
    _geminiApiKey = geminiApiKey;
  }

  /// Detect whether text is primarily Urdu script, English, or Roman Urdu.
  Map<String, dynamic> detectLanguage(String text) {
    final urduRegex = RegExp(r'[\u0600-\u06FF]');
    final englishRegex = RegExp(r'[a-zA-Z]');
    final urduCount = urduRegex.allMatches(text).length;
    final englishCount = englishRegex.allMatches(text).length;

    if (urduCount > englishCount) {
      return {'language': 'ur', 'confidence': 0.95};
    } else if (englishCount > 0) {
      return {'language': 'en', 'confidence': 0.85};
    }
    return {'language': 'unknown', 'confidence': 0.0};
  }

  Future<TranslationResult> translate(String text, {String? sourceLang, String? targetLang}) async {
    if (text.trim().isEmpty) {
      return TranslationResult(
        sourceText: text,
        translatedText: '',
        romanUrdu: '',
        sourceLanguage: sourceLang ?? 'unknown',
        targetLanguage: targetLang ?? 'unknown',
        error: 'Empty input',
      );
    }

    final detected = detectLanguage(text);
    final source = sourceLang ?? detected['language'] as String;
    final target = targetLang ?? (source == 'ur' ? 'en' : 'ur');

    // 1. Try local cache first
    final cached = _getCachedTranslation(text, '$source-$target');
    if (cached != null) {
      return TranslationResult(
        sourceText: text,
        translatedText: cached,
        romanUrdu: _toRomanUrdu(cached, target),
        sourceLanguage: source,
        targetLanguage: target,
        fromCache: true,
      );
    }

    // 2. Try real API if key is configured
    if (_googleApiKey != null && _googleApiKey!.isNotEmpty) {
      try {
        return await _translateWithGoogle(text, source, target);
      } catch (e) {
        debugPrint('Google translate error: $e');
      }
    }

    if (_openAiApiKey != null && _openAiApiKey!.isNotEmpty) {
      try {
        return await _translateWithOpenAi(text, source, target);
      } catch (e) {
        debugPrint('OpenAI translate error: $e');
      }
    }

    if (_geminiApiKey != null && _geminiApiKey!.isNotEmpty) {
      try {
        return await _translateWithGemini(text, source, target);
      } catch (e) {
        debugPrint('Gemini translate error: $e');
      }
    }

    // Try free Google API first before mock dictionary
    try {
      return await _translateWithFreeGoogle(text, source, target);
    } catch (e) {
      debugPrint('Free Google translate error: $e');
    }

    // 3. Fallback: mock dictionary + heuristic translation
    return _mockTranslate(text, source, target);
  }

  String? _getCachedTranslation(String text, String direction) {
    final map = AppData.sampleTranslations[direction];
    if (map == null) return null;

    // Exact match
    final key = map.keys.firstWhere(
      (k) => k.toLowerCase() == text.toLowerCase().trim(),
      orElse: () => '',
    );
    if (key.isNotEmpty) return map[key];

    // Partial match
    for (final entry in map.entries) {
      if (text.toLowerCase().contains(entry.key.toLowerCase())) {
        return entry.value;
      }
    }
    return null;
  }

  Future<TranslationResult> _translateWithGoogle(String text, String source, String target) async {
    final url = Uri.parse(
      '${AppConstants.googleTranslateApiUrl}?key=$_googleApiKey',
    );
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'q': text,
        'source': source,
        'target': target,
        'format': 'text',
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final translations = data['data']['translations'] as List<dynamic>;
      final translated = translations.first['translatedText'] as String;
      return TranslationResult(
        sourceText: text,
        translatedText: translated,
        romanUrdu: _toRomanUrdu(translated, target),
        sourceLanguage: source,
        targetLanguage: target,
      );
    } else {
      throw Exception('Google API error: ${response.statusCode}');
    }
  }

  Future<TranslationResult> _translateWithOpenAi(String text, String source, String target) async {
    final url = Uri.parse('https://api.openai.com/v1/chat/completions');
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_openAiApiKey',
      },
      body: jsonEncode({
        'model': 'gpt-4o-mini',
        'messages': [
          {
            'role': 'system',
            'content':
                'You are a translator. Translate the given text between Urdu and English. Only return the translation, no extra text.',
          },
          {
            'role': 'user',
            'content': 'Translate from ${source == 'ur' ? 'Urdu' : 'English'} to ${target == 'ur' ? 'Urdu' : 'English'}: "$text"',
          },
        ],
        'temperature': 0.3,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final translated = data['choices'][0]['message']['content'] as String;
      return TranslationResult(
        sourceText: text,
        translatedText: translated.trim(),
        romanUrdu: _toRomanUrdu(translated.trim(), target),
        sourceLanguage: source,
        targetLanguage: target,
      );
    } else {
      throw Exception('OpenAI API error: ${response.statusCode}');
    }
  }

  Future<TranslationResult> _translateWithGemini(String text, String source, String target) async {
    final url = Uri.parse(
      '${AppConstants.geminiUrl}?key=$_geminiApiKey',
    );
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'text':
                    'Translate from ${source == 'ur' ? 'Urdu' : 'English'} to ${target == 'ur' ? 'Urdu' : 'English'}. Only return the translation: "$text"',
              }
            ]
          }
        ],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final translated = data['candidates'][0]['content']['parts'][0]['text'] as String;
      return TranslationResult(
        sourceText: text,
        translatedText: translated.trim(),
        romanUrdu: _toRomanUrdu(translated.trim(), target),
        sourceLanguage: source,
        targetLanguage: target,
      );
    } else {
      throw Exception('Gemini API error: ${response.statusCode}');
    }
  }

  TranslationResult _mockTranslate(String text, String source, String target) {
    String translated = text;

    if (source == 'ur' && target == 'en') {
      final lower = text.toLowerCase();
      if (lower.contains('سلام')) {
        translated = 'Hello / Peace be upon you';
      } else if (lower.contains('شکریہ')) {
        translated = 'Thank you';
      } else if (lower.contains('کیسے')) {
        translated = 'How are you?';
      } else if (lower.contains('ٹھیک')) {
        translated = 'I am fine.';
      } else if (lower.contains('کتنے')) {
        translated = 'How much is this?';
      } else if (lower.contains('دوا')) {
        translated = 'I need medicine.';
      } else if (lower.contains('بخار')) {
        translated = 'I have a fever.';
      } else {
        translated = '(Demo translation) $text';
      }
    } else if (source == 'en' && target == 'ur') {
      final lower = text.toLowerCase();
      if (lower.contains('hello')) {
        translated = 'السلام علیکم';
      } else if (lower.contains('thank')) {
        translated = 'شکریہ';
      } else if (lower.contains('how are you')) {
        translated = 'آپ کیسے ہیں؟';
      } else if (lower.contains('fine')) {
        translated = 'میں ٹھیک ہوں۔';
      } else if (lower.contains('how much')) {
        translated = 'یہ کتنے کا ہے؟';
      } else if (lower.contains('medicine')) {
        translated = 'مجھے دوا کی ضرورت ہے۔';
      } else if (lower.contains('fever')) {
        translated = 'مجھے بخار ہے۔';
      } else {
        translated = '(ڈیمو ترجمہ) $text';
      }
    }

    return TranslationResult(
      sourceText: text,
      translatedText: translated,
      romanUrdu: _toRomanUrdu(translated, target),
      sourceLanguage: source,
      targetLanguage: target,
      fromCache: true,
    );
  }

  String _toRomanUrdu(String text, String language) {
    if (language == 'en') {
      // For English output, provide a simple phonetic hint in Roman Urdu
      final lower = text.toLowerCase();
      if (lower.contains('hello')) return 'Haelo';
      if (lower.contains('thank you')) return 'Thank yu';
      if (lower.contains('how are you')) return 'Hau aar yu';
      if (lower.contains('i am fine')) return 'Aai aem fain';
      if (lower.contains('how much is this')) return 'Hau much iz dhis';
      if (lower.contains('medicine')) return 'Medisan';
      if (lower.contains('fever')) return 'Feevar';
      return text;
    }
    return '';
  }

  Future<TranslationResult> _translateWithFreeGoogle(String text, String source, String target) async {
    final url = Uri.parse(
      'https://translate.googleapis.com/translate_a/single?client=gtx&sl=$source&tl=$target&dt=t&q=${Uri.encodeComponent(text)}',
    );
    final response = await http.get(url).timeout(const Duration(seconds: 4));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as List<dynamic>;
      if (decoded.isNotEmpty && decoded[0] != null) {
        final parts = decoded[0] as List<dynamic>;
        var translated = '';
        for (final part in parts) {
          if (part is List && part.isNotEmpty) {
            translated += part[0] as String;
          }
        }
        if (translated.isNotEmpty) {
          return TranslationResult(
            sourceText: text,
            translatedText: translated,
            romanUrdu: _toRomanUrdu(translated, target),
            sourceLanguage: source,
            targetLanguage: target,
          );
        }
      }
    }
    throw Exception('Free Google API failed');
  }

  Future<String> transcribeAudio(String audioPath, {String language = 'ur'}) async {
    // Placeholder for Whisper / Google Speech integration.
    // In a real app, upload audio file to API and return text.
    await Future.delayed(const Duration(seconds: 1));
    final samples = [
      'السلام علیکم',
      'شکریہ',
      'مجھے بخار ہے',
      'یہ کتنے کا ہے',
    ];
    return samples[Random().nextInt(samples.length)];
  }
}
