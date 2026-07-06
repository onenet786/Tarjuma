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
                    : () => _completeTask(context, appState, task),
                child: Text(task.status == 'completed' ? 'Completed' : 'Start Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _completeTask(BuildContext context, AppState appState, Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Task Completed'),
        content: Text('You earned ${task.rewardCoins} coins for: ${task.title}'),
        actions: [
          TextButton(
            onPressed: () {
              appState.addCoins(task.rewardCoins);
              Navigator.pop(context);
            },
            child: const Text('Collect Reward'),
          ),
        ],
      ),
    );
  }
}
