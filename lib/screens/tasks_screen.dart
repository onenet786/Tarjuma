import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../constants/data.dart';
import '../models/task.dart';
import '../providers/app_state.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final List<Task> _tasks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _tasks.addAll(AppData.sampleTasks);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Micro Tasks')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _tasks.length,
                itemBuilder: (context, index) => _TaskCard(task: _tasks[index]),
              ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final Task task;

  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = context.watch<AppState>();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(task.type.toUpperCase(), style: GoogleFonts.notoSans(fontSize: 10)),
                  backgroundColor: theme.colorScheme.primaryContainer,
                ),
                Text(
                  '${task.estimatedMinutes} min',
                  style: GoogleFonts.notoSans(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              task.title,
              style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              task.titleUrdu,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.notoSans(fontSize: 16, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 8),
            Text(
              task.description,
              style: GoogleFonts.notoSans(fontSize: 14, color: theme.colorScheme.onSurface.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.monetization_on, color: AppConstants.secondaryColor, size: 18),
                const SizedBox(width: 4),
                Text(
                  '${task.rewardCoins} coins',
                  style: GoogleFonts.notoSans(fontWeight: FontWeight.bold),
                ),
                if (task.rewardAmount > 0) ...[
                  const SizedBox(width: 12),
                  Icon(Icons.currency_rupee, color: AppConstants.successColor, size: 18),
                  Text(
                    '${task.rewardAmount} ${task.rewardCurrency}',
                    style: GoogleFonts.notoSans(fontWeight: FontWeight.bold),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: task.status == 'completed'
                    ? null
                    : () => _startTaskWork(context, appState, task),
                child: Text(task.status == 'completed' ? 'Completed' : 'Start Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startTaskWork(BuildContext context, AppState appState, Task task) {
    bool isSubmitting = false;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final theme = Theme.of(context);
        return StatefulBuilder(
          builder: (context, setModalState) {
            Widget workContent = const SizedBox();

            if (task.type == 'voice_record') {
              workContent = Column(
                children: [
                  Text(
                    'Read the following sentence aloud:',
                    style: GoogleFonts.notoSans(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'یہ کام بہت آسان اور فائدہ مند ہے۔',
                      style: GoogleFonts.notoSans(fontSize: 20, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: theme.colorScheme.primary,
                    child: const Icon(Icons.mic, size: 36, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text('Tap and read clearly', style: GoogleFonts.notoSans(fontSize: 12)),
                ],
              );
            } else if (task.type == 'validation') {
              workContent = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Check translation accuracy:', style: GoogleFonts.notoSans(fontSize: 14, color: Colors.grey)),
                  const SizedBox(height: 12),
                  Text('Original Sentence (English):', style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.bold)),
                  Text('I have a severe headache.', style: GoogleFonts.notoSans(fontSize: 16)),
                  const SizedBox(height: 12),
                  Text('Translation (Urdu/Sindhi):', style: GoogleFonts.notoSans(fontSize: 12, fontWeight: FontWeight.bold)),
                  Text('مجھے بہت شدید سر درد ہے۔', style: GoogleFonts.notoSans(fontSize: 16, color: theme.colorScheme.primary)),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.close, color: Colors.red),
                          label: const Text('Inaccurate', style: TextStyle(color: Colors.red)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.check),
                          label: const Text('Accurate'),
                        ),
                      ),
                    ],
                  )
                ],
              );
            } else if (task.type == 'image_label') {
              workContent = Column(
                children: [
                  Text('Select categories visible in this shop image:', style: GoogleFonts.notoSans(fontSize: 14, color: Colors.grey)),
                  const SizedBox(height: 16),
                  Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.storefront, size: 60, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['Grocery', 'Medicines', 'Fruits', 'Clothing', 'Vegetables']
                        .map((cat) => FilterChip(
                              label: Text(cat),
                              selected: cat == 'Grocery',
                              onSelected: (_) {},
                            ))
                        .toList(),
                  ),
                ],
              );
            } else {
              // Default/Transcription Task style
              workContent = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Listen to audio and type the text:', style: GoogleFonts.notoSans(fontSize: 14, color: Colors.grey)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: () {},
                        icon: const Icon(Icons.play_arrow),
                      ),
                      const SizedBox(width: 12),
                      Text('Audio Clip #1 (3.2 seconds)', style: GoogleFonts.notoSans(fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const TextField(
                    decoration: InputDecoration(
                      labelText: 'Type what you hear',
                      hintText: 'Enter words here',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              );
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              task.partnerName,
                              style: GoogleFonts.notoSans(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  workContent,
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            setModalState(() => isSubmitting = true);
                            await Future.delayed(const Duration(milliseconds: 800));
                            if (context.mounted) {
                              Navigator.pop(context); // Close work view
                              _showRewardDialog(context, appState, task);
                            }
                          },
                    child: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Submit Task'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showRewardDialog(BuildContext context, AppState appState, Task task) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.stars, color: Colors.amber, size: 30),
            const SizedBox(width: 8),
            Text('Congratulations!', style: GoogleFonts.notoSans(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You successfully completed the task: ${task.title}.',
              style: GoogleFonts.notoSans(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                children: [
                  const Icon(Icons.monetization_on, color: Colors.amber),
                  const SizedBox(width: 8),
                  Text(
                    '+${task.rewardCoins} Coins credited to wallet',
                    style: GoogleFonts.notoSans(
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              appState.addCoins(task.rewardCoins);
              Navigator.pop(context);
            },
            child: const Text('Claim Reward'),
          ),
        ],
      ),
    );
  }
}
