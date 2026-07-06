import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../constants/data.dart';
import '../models/lesson.dart';
import '../providers/app_state.dart';
import '../services/storage_service.dart';
import 'lesson_screen.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final StorageService _storage = StorageService();
  List<UserProgress> _progress = [];

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final p = await _storage.getLessonProgress();
    setState(() => _progress = p);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Learn English')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProgressHeader(theme, appState),
              const SizedBox(height: 20),
              Text(
                'Daily Lessons',
                style: GoogleFonts.notoSans(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: AppData.lessons.length,
                  itemBuilder: (context, index) {
                    final lesson = AppData.lessons[index];
                    final p = _progress.firstWhere(
                      (p) => p.lessonId == lesson.id,
                      orElse: () => UserProgress(
                        lessonId: lesson.id,
                        score: 0,
                        completed: false,
                        completedAt: DateTime.now(),
                      ),
                    );
                    return _LessonTile(
                      lesson: lesson,
                      progress: p,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson)),
                        );
                        await _loadProgress();
                      },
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

  Widget _buildProgressHeader(ThemeData theme, AppState appState) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppConstants.accentColor, AppConstants.accentColor.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Learning Streak',
                  style: GoogleFonts.notoSans(fontSize: 16, color: Colors.white.withValues(alpha: 0.9)),
                ),
                const SizedBox(height: 4),
                Text(
                  '${appState.streak} days',
                  style: GoogleFonts.notoSans(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Complete a lesson today to keep it going!',
                  style: GoogleFonts.notoSans(fontSize: 12, color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: const Icon(Icons.local_fire_department, size: 40, color: Colors.orange),
          ),
        ],
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  final Lesson lesson;
  final UserProgress progress;
  final VoidCallback onTap;

  const _LessonTile({required this.lesson, required this.progress, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(_iconFromName(lesson.icon), color: theme.colorScheme.primary),
        ),
        title: Text(
          lesson.title,
          style: GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lesson.titleUrdu,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.notoSans(fontSize: 14, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 4),
            Text('${lesson.durationMinutes} min • ${lesson.items.length} items'),
            if (progress.completed)
              Chip(
                label: Text('Score: ${progress.score}/100'),
                backgroundColor: AppConstants.successColor.withValues(alpha: 0.2),
              ),
          ],
        ),
        trailing: ElevatedButton(
          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
          onPressed: onTap,
          child: Text(progress.completed ? 'Redo' : 'Start'),
        ),
      ),
    );
  }

  IconData _iconFromName(String name) {
    switch (name) {
      case 'waving_hand':
        return Icons.waving_hand;
      case 'attach_money':
        return Icons.attach_money;
      case 'work':
        return Icons.work;
      default:
        return Icons.school;
    }
  }
}
