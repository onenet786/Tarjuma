import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../models/lesson.dart';
import '../providers/app_state.dart';
import '../services/speech_service.dart';
import '../services/storage_service.dart';
import '../widgets/audio_button.dart';

class LessonScreen extends StatefulWidget {
  final Lesson lesson;

  const LessonScreen({super.key, required this.lesson});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final SpeechService _speech = SpeechService();
  final StorageService _storage = StorageService();
  int _currentIndex = 0;
  int _score = 0;
  String _spokenText = '';
  bool _showResult = false;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _speech.initialize();
  }

  LessonItem get _currentItem => widget.lesson.items[_currentIndex];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = _currentItem;

    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: (_currentIndex + 1) / widget.lesson.items.length,
                backgroundColor: theme.colorScheme.primaryContainer,
              ),
              const SizedBox(height: 16),
              Text(
                'Item ${_currentIndex + 1} of ${widget.lesson.items.length}',
                style: GoogleFonts.notoSans(fontSize: 14, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.english,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.notoSans(fontSize: 28, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.urdu,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.notoSans(fontSize: 22, color: theme.colorScheme.primary),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.romanUrdu,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.notoSans(fontSize: 16, fontStyle: FontStyle.italic),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AudioButton(text: item.english, language: 'en-US', size: 48),
                            const SizedBox(width: 16),
                            AudioButton(text: item.urdu, language: 'ur-PK', size: 48),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          item.hint,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.notoSans(fontSize: 14, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                        ),
                        const SizedBox(height: 24),
                        MicButton(
                          localeId: 'en_US',
                          onResult: (text) {
                            setState(() => _spokenText = text);
                            _checkAnswer(text);
                          },
                        ),
                        if (_spokenText.isNotEmpty)
                          Text(
                            'You said: $_spokenText',
                            style: GoogleFonts.notoSans(fontSize: 16),
                          ),
                        if (_showResult) ...[
                          const SizedBox(height: 16),
                          Icon(
                            _isCorrect ? Icons.check_circle : Icons.cancel,
                            color: _isCorrect ? AppConstants.successColor : AppConstants.errorColor,
                            size: 48,
                          ),
                          Text(
                            _isCorrect ? 'Great job!' : 'Try again',
                            style: GoogleFonts.notoSans(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _isCorrect ? AppConstants.successColor : AppConstants.errorColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _nextItem,
                child: Text(
                  _currentIndex < widget.lesson.items.length - 1 ? 'Next' : 'Finish',
                  style: GoogleFonts.notoSans(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _checkAnswer(String spoken) {
    final expected = _currentItem.english.toLowerCase().trim();
    final input = spoken.toLowerCase().trim();
    final correct = input.isNotEmpty && expected.contains(input) || input.contains(expected);
    setState(() {
      _isCorrect = correct;
      _showResult = true;
      if (correct) _score += (100 ~/ widget.lesson.items.length);
    });
  }

  Future<void> _nextItem() async {
    if (_currentIndex < widget.lesson.items.length - 1) {
      setState(() {
        _currentIndex++;
        _spokenText = '';
        _showResult = false;
      });
    } else {
      await _finishLesson();
    }
  }

  Future<void> _finishLesson() async {
    final appState = context.read<AppState>();
    await appState.updateStreak();
    await appState.addCoins(widget.lesson.rewardCoins);
    await _storage.saveLessonProgress(
      UserProgress(
        lessonId: widget.lesson.id,
        score: _score.clamp(0, 100),
        completed: true,
        completedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Lesson Complete!'),
        content: Text(
          'Score: ${_score.clamp(0, 100)}/100\nCoins earned: ${widget.lesson.rewardCoins}',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _speech.stopSpeaking();
    _speech.stopListening();
    super.dispose();
  }
}
