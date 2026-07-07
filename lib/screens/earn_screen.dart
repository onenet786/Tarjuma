import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../providers/app_state.dart';
import 'tasks_screen.dart';
import 'services_screen.dart';
import 'products_screen.dart';
import 'withdraw_screen.dart';

class EarnScreen extends StatefulWidget {
  const EarnScreen({super.key});

  @override
  State<EarnScreen> createState() => _EarnScreenState();
}

class _EarnScreenState extends State<EarnScreen> {
  bool _canCheckIn = true;
  bool _loadingCheckIn = true;

  @override
  void initState() {
    super.initState();
    _checkCheckInStatus();
  }

  Future<void> _checkCheckInStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCheckInStr = prefs.getString('last_daily_check_in');
    if (lastCheckInStr != null) {
      final lastCheckIn = DateTime.tryParse(lastCheckInStr);
      if (lastCheckIn != null) {
        final difference = DateTime.now().difference(lastCheckIn);
        if (difference.inHours < 24) {
          setState(() {
            _canCheckIn = false;
            _loadingCheckIn = false;
          });
          return;
        }
      }
    }
    setState(() {
      _canCheckIn = true;
      _loadingCheckIn = false;
    });
  }

  Future<void> _performCheckIn(AppState appState) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_daily_check_in', DateTime.now().toIso8601String());
    await appState.addCoins(10);
    setState(() {
      _canCheckIn = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Daily reward claimed! +10 Coins added.'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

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
              _buildEarningsHeader(context, theme, appState),
              const SizedBox(height: 12),
              _buildDailyCheckInCard(theme, appState),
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
                        'All tasks are verified by partners. Minimum payout is 50 PKR via JazzCash/Easypaisa.',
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

  Widget _buildEarningsHeader(BuildContext context, ThemeData theme, AppState appState) {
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
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WithdrawScreen())),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppConstants.successColor,
                    elevation: 0,
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  icon: const Icon(Icons.wallet, size: 16),
                  label: const Text('Withdraw Money'),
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

  Widget _buildDailyCheckInCard(ThemeData theme, AppState appState) {
    if (_loadingCheckIn) {
      return const SizedBox(
        height: 60,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.calendar_today, color: Colors.amber, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Check-In',
                    style: GoogleFonts.notoSans(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  Text(
                    _canCheckIn ? 'Claim your daily 10 coins reward!' : 'Already claimed today! Return tomorrow.',
                    style: GoogleFonts.notoSans(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: _canCheckIn ? () => _performCheckIn(appState) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text(_canCheckIn ? 'Claim' : 'Claimed'),
            ),
          ],
        ),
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
