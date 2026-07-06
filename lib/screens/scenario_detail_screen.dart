import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/phrase.dart';
import '../models/scenario.dart';
import '../widgets/phrase_card.dart';
import '../services/storage_service.dart';
import '../services/speech_service.dart';

class ScenarioDetailScreen extends StatefulWidget {
  final Scenario scenario;

  const ScenarioDetailScreen({super.key, required this.scenario});

  @override
  State<ScenarioDetailScreen> createState() => _ScenarioDetailScreenState();
}

class _ScenarioDetailScreenState extends State<ScenarioDetailScreen> {
  final StorageService _storage = StorageService();
  final SpeechService _speech = SpeechService();
  List<String> _savedIds = [];

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final saved = await _storage.getSavedPhrases();
    setState(() => _savedIds = saved.map((p) => p.id).toList());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.scenario.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: widget.scenario.phrases.length,
                  itemBuilder: (context, index) {
                    final phrase = widget.scenario.phrases[index];
                    return PhraseCard(
                      phrase: phrase,
                      isSaved: _savedIds.contains(phrase.id),
                      onSave: () => _toggleSave(phrase),
                      onTap: () => _showPhraseDialog(phrase),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.scenario.description,
            style: GoogleFonts.notoSans(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            widget.scenario.descriptionUrdu,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.notoSans(fontSize: 16, color: theme.colorScheme.primary),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleSave(Phrase phrase) async {
    if (_savedIds.contains(phrase.id)) {
      await _storage.removePhrase(phrase.id);
    } else {
      await _storage.savePhrase(phrase);
    }
    await _loadSaved();
  }

  void _showPhraseDialog(Phrase phrase) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(phrase.english, style: GoogleFonts.notoSans(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(phrase.urdu, textDirection: TextDirection.rtl, style: GoogleFonts.notoSans(fontSize: 20)),
            const SizedBox(height: 8),
            Text(phrase.romanUrdu, style: GoogleFonts.notoSans(fontStyle: FontStyle.italic)),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _speech.speak(phrase.urdu, language: 'ur-PK'),
            icon: const Icon(Icons.volume_up),
            label: const Text('Urdu'),
          ),
          TextButton.icon(
            onPressed: () => _speech.speak(phrase.english, language: 'en-US'),
            icon: const Icon(Icons.volume_up),
            label: const Text('English'),
          ),
        ],
      ),
    );
  }
}
