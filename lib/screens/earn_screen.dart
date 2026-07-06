import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../providers/app_state.dart';
import 'tasks_screen.dart';
import 'services_screen.dart';
import 'products_screen.dart';

class EarnScreen extends StatelessWidget {
  const EarnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Earn')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildEarningsHeader(theme, appState),
              const SizedBox(height: 20),
              Text(
                'Choose how to earn',
                style: GoogleFonts.notoSans(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  childAspectRatio: 1.0,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    _EarnCard(
                      title: 'Micro Tasks',
                      titleUrdu: 'چھوٹے کام',
                      icon: Icons.task_alt,
                      color: AppConstants.primaryColor,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TasksScreen())),
                    ),
                    _EarnCard(
                      title: 'My Services',
                      titleUrdu: 'میری خدمات',
                      icon: Icons.handshake,
                      color: AppConstants.secondaryColor,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ServicesScreen())),
                    ),
                    _EarnCard(
                      title: 'My Products',
                      titleUrdu: 'میری مصنوعات',
                      icon: Icons.shopping_bag,
                      color: AppConstants.accentColor,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductsScreen())),
                    ),
                    _EarnCard(
                      title: 'Invite Friend',
                      titleUrdu: 'دوست کو مدعو کریں',
                      icon: Icons.people,
                      color: Colors.purple,
                      onTap: () => _showInviteDialog(context, appState),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'All tasks are verified by partners. Minimum payout is 100 PKR via JazzCash/Easypaisa.',
                        style: GoogleFonts.notoSans(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEarningsHeader(ThemeData theme, AppState appState) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppConstants.successColor, AppConstants.successColor.withValues(alpha: 0.8)],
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
                  'Your Coins',
                  style: GoogleFonts.notoSans(fontSize: 16, color: Colors.white.withValues(alpha: 0.9)),
                ),
                const SizedBox(height: 4),
                Text(
                  '${appState.coins}',
                  style: GoogleFonts.notoSans(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  '100 coins = 1 PKR (approx)',
                  style: GoogleFonts.notoSans(fontSize: 12, color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: const Icon(Icons.account_balance_wallet, size: 40, color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _showInviteDialog(BuildContext context, AppState appState) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Invite a Friend'),
        content: const Text('Share the app with a friend and earn 50 coins when they complete their first lesson.'),
        actions: [
          TextButton(
            onPressed: () {
              appState.addCoins(50);
              Navigator.pop(context);
            },
            child: const Text('Claim Demo Reward'),
          ),
        ],
      ),
    );
  }
}

class _EarnCard extends StatelessWidget {
  final String title;
  final String titleUrdu;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _EarnCard({
    required this.title,
    required this.titleUrdu,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
              Icon(icon, size: 48, color: Colors.white),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSans(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                titleUrdu,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: GoogleFonts.notoSans(fontSize: 14, color: Colors.white.withValues(alpha: 0.9)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
