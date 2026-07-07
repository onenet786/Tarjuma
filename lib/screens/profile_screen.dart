import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../providers/app_state.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/loading_overlay.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _auth = AuthService();
  final StorageService _storage = StorageService();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _nameController = TextEditingController();
  bool _showOtp = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final phone = await _storage.getUserPhone();
    final name = await _storage.getUserName();
    if (phone != null) _phoneController.text = phone;
    if (name != null) _nameController.text = name;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(Icons.person, size: 60, color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 16),
                Text(
                  appState.userName?.isNotEmpty == true ? appState.userName! : 'Guest',
                  style: GoogleFonts.notoSans(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                if (appState.userPhone != null && appState.userPhone!.isNotEmpty)
                  Text(
                    appState.userPhone!,
                    style: GoogleFonts.notoSans(fontSize: 16, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                  ),
                const SizedBox(height: 24),
                _buildStatsRow(appState),
                const SizedBox(height: 24),
                _buildLoginForm(theme, appState),
                const SizedBox(height: 24),
                if (appState.isLoggedIn)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _logout,
                      style: ElevatedButton.styleFrom(backgroundColor: AppConstants.errorColor),
                      child: const Text('Logout'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(AppState appState) {
    return Row(
      children: [
        _StatBox(label: 'Coins', value: '${appState.coins}'),
        _StatBox(label: 'Streak', value: '${appState.streak}'),
        _StatBox(label: 'Level', value: 'Beginner'),
      ],
    );
  }

  Widget _buildLoginForm(ThemeData theme, AppState appState) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              appState.isLoggedIn ? 'Update Profile' : 'Login with Phone',
              style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Your Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone),
                hintText: '+92 300 0000000',
              ),
            ),
            if (_showOtp) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'OTP Code',
                  prefixIcon: Icon(Icons.lock_outline),
                  hintText: '123456',
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: appState.isLoggedIn ? _updateProfile : _handleAuth,
                child: Text(appState.isLoggedIn ? 'Update Profile' : (_showOtp ? 'Verify OTP' : 'Send OTP')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAuth() async {
    setState(() => _isLoading = true);
    try {
      if (!_showOtp) {
        await _auth.sendOtp(_phoneController.text.trim());
        setState(() {
          _showOtp = true;
          _isLoading = false;
        });
      } else {
        await _auth.verifyOtp(_phoneController.text.trim(), _otpController.text.trim());
        if (_nameController.text.isNotEmpty) {
          await _auth.updateProfile(name: _nameController.text.trim());
        }
        if (!mounted) return;
        await context.read<AppState>().refresh();
        if (!mounted) return;
        setState(() => _isLoading = false);
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError(e.toString());
    }
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);
    await _auth.updateProfile(name: _nameController.text.trim());
    if (!mounted) return;
    await context.read<AppState>().refresh();
    setState(() => _isLoading = false);
  }

  Future<void> _logout() async {
    await context.read<AppState>().logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/');
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _nameController.dispose();
    super.dispose();
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(
                value,
                style: GoogleFonts.notoSans(fontSize: 22, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 4),
              Text(label, style: GoogleFonts.notoSans(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}
