import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../providers/app_state.dart';
import '../services/translation_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _googleKeyController = TextEditingController();
  final _openAiKeyController = TextEditingController();
  final _geminiKeyController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Language',
              style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: AppConstants.langUrdu,
                      label: Text('Urdu'),
                    ),
                    ButtonSegment(
                      value: AppConstants.langRomanUrdu,
                      label: Text('Roman'),
                    ),
                    ButtonSegment(
                      value: AppConstants.langEnglish,
                      label: Text('English'),
                    ),
                  ],
                  selected: {appState.language},
                  onSelectionChanged: (selected) {
                    if (selected.isNotEmpty) {
                      appState.setLanguage(selected.first);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Appearance',
              style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.brightness_auto),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.brightness_5),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.brightness_2),
                    ),
                  ],
                  selected: {appState.themeMode},
                  onSelectionChanged: (selected) {
                    if (selected.isNotEmpty) {
                      appState.setThemeMode(selected.first);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'API Keys (Optional)',
              style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your keys to enable real translation instead of demo mode.',
              style: GoogleFonts.notoSans(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _googleKeyController,
                      decoration: const InputDecoration(labelText: 'Google API Key'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _openAiKeyController,
                      decoration: const InputDecoration(labelText: 'OpenAI API Key'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _geminiKeyController,
                      decoration: const InputDecoration(labelText: 'Gemini API Key'),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveApiKeys,
                        child: const Text('Save API Keys'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'About',
              style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${AppConstants.appName} v${AppConstants.appVersion}'),
                    const SizedBox(height: 4),
                    Text(
                      'Built to help Urdu speakers translate, learn, and earn.',
                      style: GoogleFonts.notoSans(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveApiKeys() {
    TranslationService().setApiKeys(
      googleApiKey: _googleKeyController.text.trim(),
      openAiApiKey: _openAiKeyController.text.trim(),
      geminiApiKey: _geminiKeyController.text.trim(),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('API keys saved. Demo mode will be used if keys are empty.')),
    );
  }

  @override
  void dispose() {
    _googleKeyController.dispose();
    _openAiKeyController.dispose();
    _geminiKeyController.dispose();
    super.dispose();
  }
}
