import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_constants.dart';
import '../constants/data.dart';
import '../models/phrase.dart';
import '../widgets/audio_button.dart';
import '../services/storage_service.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final StorageService _storage = StorageService();
  String _selectedCategory = 'All';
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
    final filtered = _selectedCategory == 'All'
        ? AppData.dictionaryWords
        : AppData.dictionaryWords.where((p) => p.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Visual Dictionary')),
      body: SafeArea(
        child: Column(
          children: [
            _buildCategoryFilter(theme),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.9,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) => _WordCard(
                  phrase: filtered[index],
                  isSaved: _savedIds.contains(filtered[index].id),
                  onSave: () => _toggleSave(filtered[index]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter(ThemeData theme) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: AppData.categories.length,
        itemBuilder: (context, index) {
          final category = AppData.categories[index];
          final selected = _selectedCategory == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: selected,
              selectedColor: theme.colorScheme.primaryContainer,
              onSelected: (_) => setState(() => _selectedCategory = category),
            ),
          );
        },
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
}

class _WordCard extends StatelessWidget {
  final Phrase phrase;
  final bool isSaved;
  final VoidCallback onSave;

  const _WordCard({required this.phrase, required this.isSaved, required this.onSave});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () => _showWordDialog(context, phrase),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _iconFromImage(phrase.image),
                size: 56,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                phrase.english,
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                phrase.urdu,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: GoogleFonts.notoSans(fontSize: 16, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AudioButton(text: phrase.english, language: 'en-US', size: 32),
                  AudioButton(text: phrase.urdu, language: 'ur-PK', size: 32),
                  IconButton(
                    icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                    onPressed: onSave,
                    iconSize: 28,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showWordDialog(BuildContext context, Phrase phrase) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(phrase.english, textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_iconFromImage(phrase.image), size: 80, color: AppConstants.primaryColor),
            const SizedBox(height: 16),
            Text(phrase.urdu, textDirection: TextDirection.rtl, style: GoogleFonts.notoSans(fontSize: 24)),
            Text(phrase.romanUrdu, style: GoogleFonts.notoSans(fontSize: 16, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }

  IconData _iconFromImage(String? image) {
    switch (image) {
      case 'water':
        return Icons.water_drop;
      case 'bread':
        return Icons.bakery_dining;
      case 'home':
        return Icons.home;
      case 'clothes':
        return Icons.checkroom;
      case 'medicine':
        return Icons.medication;
      case 'money':
        return Icons.currency_rupee;
      case 'doctor':
        return Icons.local_hospital;
      case 'school':
        return Icons.school;
      case 'work':
        return Icons.work;
      case 'bus':
        return Icons.directions_bus;
      case 'right':
        return Icons.turn_right;
      case 'left':
        return Icons.turn_left;
      case 'thanks':
        return Icons.thumb_up;
      default:
        return Icons.circle;
    }
  }
}
