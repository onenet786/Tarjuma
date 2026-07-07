import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../constants/app_constants.dart';
import '../services/speech_service.dart';
import '../services/translation_service.dart';
import '../services/storage_service.dart';
import '../models/phrase.dart';
import '../widgets/audio_button.dart';
import '../widgets/loading_overlay.dart';

class TranslateScreen extends StatefulWidget {
  const TranslateScreen({super.key});

  @override
  State<TranslateScreen> createState() => _TranslateScreenState();
}

class _TranslateScreenState extends State<TranslateScreen> {
  final TranslationService _translation = TranslationService();
  final SpeechService _speech = SpeechService();
  final StorageService _storage = StorageService();
  final TextEditingController _inputController = TextEditingController();

  bool _isLoading = false;
  String _sourceText = '';
  String _translatedText = '';
  String _romanUrdu = '';
  String _sourceLang = 'ur';
  String _targetLang = 'en';
  bool _isSaved = false;
  bool _isLiveTranslate = true;
  bool _isAutoSpeak = true;
  bool _playTtsOnNextTranslation = false;
  Timer? _debounceTimer;

  final Map<String, String> _supportedLanguages = {
    'ur': 'Urdu',
    'en': 'English',
    'pa': 'Punjabi',
    'ps': 'Pashto',
    'sd': 'Sindhi',
    'ar': 'Arabic',
    'tr': 'Turkish',
  };

  @override
  void initState() {
    super.initState();
    _speech.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Translate'),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            onPressed: _swapLanguages,
          ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        message: 'Translating...',
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildLanguageBar(theme),
                        const SizedBox(height: 8),
                        _buildTogglesRow(theme),
                        const SizedBox(height: 12),
                        _buildInputCard(theme),
                        const SizedBox(height: 16),
                        if (_translatedText.isNotEmpty) _buildOutputCard(theme),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildMicArea(theme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageBar(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          GestureDetector(
            onTap: () => _showLanguageSelector(true),
            child: _langChip(label: _supportedLanguages[_sourceLang] ?? _sourceLang, active: true),
          ),
          IconButton(
            icon: Icon(Icons.swap_horiz, color: theme.colorScheme.primary),
            onPressed: _swapLanguages,
          ),
          GestureDetector(
            onTap: () => _showLanguageSelector(false),
            child: _langChip(label: _supportedLanguages[_targetLang] ?? _targetLang, active: false),
          ),
        ],
      ),
    );
  }

  Widget _langChip({required String label, required bool active}) {
    return Chip(
      backgroundColor: active ? AppConstants.primaryColor : Colors.transparent,
      side: BorderSide(color: active ? AppConstants.primaryColor : Colors.grey),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: GoogleFonts.notoSans(
              color: active ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.arrow_drop_down,
            color: active ? Colors.white : Colors.black,
            size: 18,
          ),
        ],
      ),
    );
  }

  void _showLanguageSelector(bool isSource) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final theme = Theme.of(context);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  isSource ? 'Select Source Language' : 'Select Target Language',
                  style: GoogleFonts.notoSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  children: _supportedLanguages.entries.map((entry) {
                    final isSelected = isSource
                        ? _sourceLang == entry.key
                        : _targetLang == entry.key;
                    return ListTile(
                      title: Text(
                        entry.value,
                        style: GoogleFonts.notoSans(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? theme.colorScheme.primary : null,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(Icons.check, color: theme.colorScheme.primary)
                          : null,
                      onTap: () {
                        setState(() {
                          if (isSource) {
                            _sourceLang = entry.key;
                            if (_sourceLang == _targetLang) {
                              _targetLang = _supportedLanguages.keys.firstWhere((k) => k != _sourceLang);
                            }
                          } else {
                            _targetLang = entry.key;
                            if (_targetLang == _sourceLang) {
                              _sourceLang = _supportedLanguages.keys.firstWhere((k) => k != _targetLang);
                            }
                          }
                          _inputController.clear();
                          _translatedText = '';
                          _romanUrdu = '';
                        });
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInputCard(ThemeData theme) {
    final isRtl = _sourceLang == 'ur' || _sourceLang == 'ar' || _sourceLang == 'ps' || _sourceLang == 'sd';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Speak or type',
              style: GoogleFonts.notoSans(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _inputController,
              maxLines: 3,
              textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
              decoration: InputDecoration(
                hintText: 'Type or speak in ${_supportedLanguages[_sourceLang] ?? _sourceLang}',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (value) => _sourceText = value,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: _inputController.clear,
                  icon: const Icon(Icons.clear),
                  label: const Text('Clear'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: _translateText,
                  icon: const Icon(Icons.translate),
                  label: const Text('Translate'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutputCard(ThemeData theme) {
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Translation',
                  style: GoogleFonts.notoSans(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(_isSaved ? Icons.bookmark : Icons.bookmark_border),
                      onPressed: _toggleSave,
                    ),
                    IconButton(
                      icon: const Icon(Icons.share),
                      onPressed: _shareTranslation,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _translatedText,
              textDirection: _targetLang == 'ur' ? TextDirection.rtl : TextDirection.ltr,
              style: GoogleFonts.notoSans(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            if (_romanUrdu.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _romanUrdu,
                style: GoogleFonts.notoSans(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                AudioButton(
                  text: _translatedText,
                  language: _targetLang == 'ur' ? 'ur-PK' : 'en-US',
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: () => _speech.speak(_translatedText,
                      language: _getTtsLanguageCode(_targetLang)),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('Speak'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTogglesRow(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  Icons.bolt,
                  color: _isLiveTranslate ? Colors.amber : Colors.grey,
                  size: 18,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      'Live',
                      style: GoogleFonts.notoSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: theme.colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Switch(
                  value: _isLiveTranslate,
                  onChanged: (value) {
                    setState(() {
                      _isLiveTranslate = value;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  Icons.volume_up,
                  color: _isAutoSpeak ? theme.colorScheme.primary : Colors.grey,
                  size: 18,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      'Auto Reply',
                      style: GoogleFonts.notoSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: theme.colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Switch(
                  value: _isAutoSpeak,
                  onChanged: (value) {
                    setState(() {
                      _isAutoSpeak = value;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMicArea(ThemeData theme) {
    return Column(
      children: [
        Text(
          'Tap and hold mic to speak',
          style: GoogleFonts.notoSans(fontSize: 14, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
        ),
        const SizedBox(height: 12),
        MicButton(
          localeId: _getSpeechLanguageCode(_sourceLang),
          onResult: (text) {
            setState(() {
              _inputController.text = text;
              _sourceText = text;
            });
            if (text.isNotEmpty) {
              if (_isLiveTranslate) {
                _translateLive(text);
              } else {
                _translateText();
              }
            }
          },
          onReleased: () {
            if (_isAutoSpeak) {
              _playTtsOnNextTranslation = true;
            }
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  void _swapLanguages() {
    setState(() {
      final temp = _sourceLang;
      _sourceLang = _targetLang;
      _targetLang = temp;
      _inputController.text = _translatedText;
      _sourceText = _translatedText;
      _translatedText = '';
      _romanUrdu = '';
    });
  }

  Future<void> _translateText() async {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final result = await _translation.translate(text, sourceLang: _sourceLang, targetLang: _targetLang);
      setState(() {
        _translatedText = result.translatedText;
        _romanUrdu = result.romanUrdu;
        _sourceText = result.sourceText;
        _isSaved = false;
      });
      if (_isAutoSpeak) {
        _speech.speak(_translatedText, language: _getTtsLanguageCode(_targetLang));
      }
    } catch (e) {
      _showError('Translation failed: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleSave() async {
    if (_translatedText.isEmpty) return;
    final phrase = Phrase(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      urdu: _sourceLang == 'ur' ? _sourceText : _translatedText,
      english: _sourceLang == 'en' ? _sourceText : _translatedText,
      romanUrdu: _romanUrdu,
      category: 'Saved',
    );
    if (_isSaved) {
      await _storage.removePhrase(phrase.id);
    } else {
      await _storage.savePhrase(phrase);
    }
    setState(() => _isSaved = !_isSaved);
  }

  void _shareTranslation() {
    if (_translatedText.isEmpty) return;
    SharePlus.instance.share(
      ShareParams(text: '$_sourceText\n\n$_translatedText\n\n$_romanUrdu'),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _translateLive(String text) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();

    _debounceTimer = Timer(const Duration(milliseconds: 400), () async {
      final queryText = text.trim();
      if (queryText.isEmpty) return;

      try {
        final result = await _translation.translate(
          queryText,
          sourceLang: _sourceLang,
          targetLang: _targetLang,
        );
        if (mounted) {
          setState(() {
            _translatedText = result.translatedText;
            _romanUrdu = result.romanUrdu;
            _sourceText = result.sourceText;
            _isSaved = false;
          });
          if (_playTtsOnNextTranslation) {
            _playTtsOnNextTranslation = false;
            _speech.speak(_translatedText, language: _getTtsLanguageCode(_targetLang));
          }
        }
      } catch (e) {
        debugPrint('Live translate error: $e');
      }
    });
  }

  String _getTtsLanguageCode(String lang) {
    switch (lang) {
      case 'ur': return 'ur-PK';
      case 'en': return 'en-US';
      case 'pa': return 'pa-IN';
      case 'ps': return 'ps-AF';
      case 'sd': return 'sd-IN';
      case 'ar': return 'ar-AE';
      case 'tr': return 'tr-TR';
      default: return 'en-US';
    }
  }

  String _getSpeechLanguageCode(String lang) {
    switch (lang) {
      case 'ur': return 'ur_PK';
      case 'en': return 'en_US';
      case 'pa': return 'pa_IN';
      case 'ps': return 'ps_AF';
      case 'sd': return 'sd_IN';
      case 'ar': return 'ar_AE';
      case 'tr': return 'tr_TR';
      default: return 'en_US';
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _speech.stopSpeaking();
    _speech.stopListening();
    _debounceTimer?.cancel();
    super.dispose();
  }
}
