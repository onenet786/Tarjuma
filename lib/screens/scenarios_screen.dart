import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_constants.dart';
import '../constants/data.dart';
import '../models/scenario.dart';
import 'scenario_detail_screen.dart';

class ScenariosScreen extends StatelessWidget {
  const ScenariosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Scenarios')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Choose a situation',
                style: GoogleFonts.notoSans(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'اپنی صورتحال منتخب کریں',
                textDirection: TextDirection.rtl,
                style: GoogleFonts.notoSans(fontSize: 18, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.0,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: AppData.scenarios.length,
                  itemBuilder: (context, index) {
                    final scenario = AppData.scenarios[index];
                    return _ScenarioCard(scenario: scenario);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScenarioCard extends StatelessWidget {
  final Scenario scenario;

  const _ScenarioCard({required this.scenario});

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(scenario.color);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ScenarioDetailScreen(scenario: scenario)),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _iconFromName(scenario.icon),
                size: 48,
                color: Colors.white,
              ),
              const SizedBox(height: 12),
              Text(
                scenario.title,
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                scenario.titleUrdu,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.notoSans(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppConstants.primaryColor;
    }
  }

  IconData _iconFromName(String name) {
    switch (name) {
      case 'local_hospital':
        return Icons.local_hospital;
      case 'shopping_basket':
        return Icons.shopping_basket;
      case 'work':
        return Icons.work;
      case 'directions_bus':
        return Icons.directions_bus;
      case 'school':
        return Icons.school;
      case 'account_balance':
        return Icons.account_balance;
      default:
        return Icons.chat;
    }
  }
}
