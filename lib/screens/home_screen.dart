import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../providers/app_state.dart';
import '../widgets/big_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppConstants.appName),
        actions: [
          _CoinBadge(coins: appState.coins),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.pushNamed(context, '/profile'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _GreetingHeader(
                name: appState.userName ?? appState.userPhone,
                streak: appState.streak,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  childAspectRatio: 1.0,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    BigButton(
                      label: 'Translate',
                      subtitle: 'ترجمہ',
                      icon: Icons.translate,
                      color: AppConstants.primaryColor,
                      isPrimary: true,
                      onTap: () => Navigator.pushNamed(context, '/translate'),
                    ),
                    BigButton(
                      label: 'Scenarios',
                      subtitle: 'موقعات',
                      icon: Icons.chat_bubble_outline,
                      color: AppConstants.secondaryColor,
                      onTap: () => Navigator.pushNamed(context, '/scenarios'),
                    ),
                    BigButton(
                      label: 'Dictionary',
                      subtitle: 'لغت',
                      icon: Icons.book_outlined,
                      color: AppConstants.accentColor,
                      onTap: () => Navigator.pushNamed(context, '/dictionary'),
                    ),
                    BigButton(
                      label: 'Learn',
                      subtitle: 'سیکھیں',
                      icon: Icons.school_outlined,
                      color: Colors.purple,
                      onTap: () => Navigator.pushNamed(context, '/learn'),
                    ),
                    BigButton(
                      label: 'Earn',
                      subtitle: 'کمائیں',
                      icon: Icons.wallet_outlined,
                      color: AppConstants.successColor,
                      onTap: () => Navigator.pushNamed(context, '/earn'),
                    ),
                    BigButton(
                      label: 'Saved',
                      subtitle: 'محفوظ',
                      icon: Icons.bookmark_outline,
                      color: Colors.orange,
                      onTap: () => Navigator.pushNamed(context, '/scenarios'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Tap and hold the mic button in any screen to speak.',
                textAlign: TextAlign.center,
                style: GoogleFonts.notoSans(
                  fontSize: 12,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  final String? name;
  final int streak;

  const _GreetingHeader({this.name, required this.streak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.primary.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome',
                      style: GoogleFonts.notoSans(fontSize: 16, color: Colors.white.withValues(alpha: 0.9)),
                    ),
                    Text(
                      name?.isNotEmpty == true ? name! : 'Guest',
                      style: GoogleFonts.notoSans(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (streak > 0)
                Chip(
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department, color: Colors.orange, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '$streak day streak',
                        style: GoogleFonts.notoSans(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Bolna seekho, kamaana seekho',
            style: GoogleFonts.notoSans(fontSize: 14, color: Colors.white.withValues(alpha: 0.9)),
          ),
        ],
      ),
    );
  }
}

class _CoinBadge extends StatelessWidget {
  final int coins;

  const _CoinBadge({required this.coins});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Chip(
        backgroundColor: AppConstants.secondaryColor.withValues(alpha: 0.2),
        avatar: const Icon(Icons.monetization_on, color: AppConstants.secondaryColor, size: 18),
        label: Text(
          '$coins',
          style: GoogleFonts.notoSans(
            fontWeight: FontWeight.bold,
            color: AppConstants.secondaryColor,
          ),
        ),
      ),
    );
  }
}
