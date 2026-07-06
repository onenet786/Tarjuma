import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/storage_service.dart';
import '../widgets/big_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentPage = 0;
  String _selectedGoal = 'translate';
  final PageController _pageController = PageController();

  final List<Map<String, dynamic>> _pages = [
    {
      'icon': Icons.record_voice_over,
      'title': 'Speak to Translate',
      'titleUrdu': 'ترجمہ کے لیے بولیں',
      'desc': 'Hold the mic and speak in Urdu or English. The app translates and speaks it back.',
      'descUrdu': 'مائک کو دبائیں اور اردو یا انگریزی میں بولیں۔ ایپ ترجمہ کرے گی اور واپس بولے گی۔',
    },
    {
      'icon': Icons.menu_book,
      'title': 'Learn Daily English',
      'titleUrdu': 'روزانہ انگریزی سیکھیں',
      'desc': '5-minute lessons for work, health, market, and travel.',
      'descUrdu': 'کام، صحت، بازار، اور سفر کے لیے 5 منٹ کے سبق۔',
    },
    {
      'icon': Icons.wallet_giftcard,
      'title': 'Earn Simple Income',
      'titleUrdu': 'آسان آمدنی کمائیں',
      'desc': 'Complete small tasks, list your services, or sell products.',
      'descUrdu': 'چھوٹے کام مکمل کریں، اپنی خدمات درج کریں، یا مصنوعات بیچیں۔',
    },
  ];

  final List<Map<String, dynamic>> _goals = [
    {'id': 'translate', 'label': 'Translate', 'labelUrdu': 'ترجمہ', 'icon': Icons.translate},
    {'id': 'learn', 'label': 'Learn English', 'labelUrdu': 'انگریزی سیکھیں', 'icon': Icons.school},
    {'id': 'earn', 'label': 'Earn Money', 'labelUrdu': 'پیسہ کمائیں', 'icon': Icons.attach_money},
    {'id': 'help', 'label': 'Help Family', 'labelUrdu': 'خاندان کی مدد', 'icon': Icons.family_restroom},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _pages.length + 1,
                itemBuilder: (context, index) {
                  if (index < _pages.length) {
                    return _buildPage(_pages[index]);
                  }
                  return _buildGoalPage();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length + 1,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: _currentPage == index
                              ? theme.colorScheme.primary
                              : theme.colorScheme.primary.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _finishOnboarding,
                      child: Text(
                        _currentPage == _pages.length ? 'Start Now' : 'Next',
                        style: GoogleFonts.notoSans(fontSize: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(Map<String, dynamic> page) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(page['icon'] as IconData, size: 120, color: theme.colorScheme.primary),
          const SizedBox(height: 32),
          Text(
            page['title'] as String,
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSans(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            page['titleUrdu'] as String,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.notoSans(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            page['desc'] as String,
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSans(fontSize: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.8)),
          ),
          const SizedBox(height: 12),
          Text(
            page['descUrdu'] as String,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.notoSans(fontSize: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalPage() {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'What do you want to do?',
            textAlign: TextAlign.center,
            style: GoogleFonts.notoSans(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'آپ کیا کرنا چاہتے ہیں؟',
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.notoSans(fontSize: 20, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _goals.length,
              itemBuilder: (context, index) {
                final goal = _goals[index];
                final selected = _selectedGoal == goal['id'];
                return BigButton(
                  label: goal['label'] as String,
                  subtitle: goal['labelUrdu'] as String,
                  icon: goal['icon'] as IconData,
                  color: selected ? theme.colorScheme.primary : theme.colorScheme.outline,
                  isPrimary: selected,
                  onTap: () => setState(() => _selectedGoal = goal['id'] as String),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _finishOnboarding() async {
    if (_currentPage < _pages.length) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      return;
    }
    await StorageService().setOnboardingComplete(true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/home');
  }
}
