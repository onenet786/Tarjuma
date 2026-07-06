import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/phrase.dart';
import 'audio_button.dart';

class PhraseCard extends StatelessWidget {
  final Phrase phrase;
  final VoidCallback? onTap;
  final bool showSave;
  final bool isSaved;
  final VoidCallback? onSave;

  const PhraseCard({
    super.key,
    required this.phrase,
    this.onTap,
    this.showSave = true,
    this.isSaved = false,
    this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          phrase.urdu,
                          style: GoogleFonts.notoSans(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          phrase.english,
                          style: GoogleFonts.notoSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          phrase.romanUrdu,
                          style: GoogleFonts.notoSans(
                            fontSize: 14,
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      AudioButton(text: phrase.urdu, language: 'ur-PK'),
                      AudioButton(text: phrase.english, language: 'en-US'),
                      if (showSave && onSave != null)
                        IconButton(
                          icon: Icon(
                            isSaved ? Icons.bookmark : Icons.bookmark_border,
                            color: isSaved ? theme.colorScheme.secondary : null,
                          ),
                          onPressed: onSave,
                        ),
                    ],
                  ),
                ],
              ),
              if (phrase.category.isNotEmpty) ...[
                const SizedBox(height: 8),
                Chip(
                  label: Text(
                    phrase.category,
                    style: GoogleFonts.notoSans(fontSize: 12),
                  ),
                  backgroundColor: theme.colorScheme.primaryContainer,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
