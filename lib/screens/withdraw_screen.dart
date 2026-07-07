import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../providers/app_state.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final _formKey = GlobalKey<FormState>();
  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  
  String _selectedMethod = 'JazzCash';
  int _selectedAmountPkr = 50; // default 50 PKR (5000 coins)
  bool _isSubmitting = false;
  List<Map<String, dynamic>> _withdrawalHistory = [];

  final List<String> _methods = ['JazzCash', 'EasyPaisa', 'Bank Transfer'];
  final List<int> _amounts = [50, 100, 200, 500];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('withdrawal_history');
    if (jsonStr != null) {
      try {
        final decoded = json.decode(jsonStr) as List;
        setState(() {
          _withdrawalHistory = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
        });
      } catch (e) {
        debugPrint('Error loading withdrawal history: $e');
      }
    }
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = json.encode(_withdrawalHistory);
    await prefs.setString('withdrawal_history', jsonStr);
  }

  Future<void> _submitRequest(AppState appState) async {
    if (!_formKey.currentState!.validate()) return;

    final coinsNeeded = _selectedAmountPkr * 100;
    if (appState.coins < coinsNeeded) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Insufficient balance! You need $coinsNeeded coins for $_selectedAmountPkr PKR.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(milliseconds: 1200)); // simulate server processing

    // Deduct coins
    await appState.deductCoins(coinsNeeded);

    // Save transaction
    final newTx = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'method': _selectedMethod,
      'accountNumber': _accountNumberController.text,
      'accountName': _accountNameController.text,
      'amountPkr': _selectedAmountPkr,
      'coins': coinsNeeded,
      'status': 'Pending',
      'date': DateTime.now().toIso8601String(),
    };

    setState(() {
      _withdrawalHistory.insert(0, newTx);
      _isSubmitting = false;
      _accountNumberController.clear();
      _accountNameController.clear();
    });

    await _saveHistory();

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green),
              const SizedBox(width: 8),
              const Text('Request Received'),
            ],
          ),
          content: Text(
            'Your request to withdraw $_selectedAmountPkr PKR via $_selectedMethod has been submitted successfully.\n\nStatus: Pending (usually processed in 24 hours).',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    _accountNumberController.dispose();
    _accountNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(title: const Text('Withdraw Earnings')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildBalanceCard(theme, appState),
              const SizedBox(height: 20),
              Text(
                'Redeem Details',
                style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildWithdrawalForm(theme, appState),
              const SizedBox(height: 24),
              Text(
                'Transaction History',
                style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildTransactionHistory(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(ThemeData theme, AppState appState) {
    final pkrEquivalent = appState.coins / 100.0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, AppConstants.accentColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            'Available Coin Balance',
            style: GoogleFonts.notoSans(color: Colors.white.withValues(alpha: 0.8), fontSize: 14),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.monetization_on, color: Colors.amber, size: 28),
              const SizedBox(width: 8),
              Text(
                '${appState.coins}',
                style: GoogleFonts.notoSans(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Est. Value: ${pkrEquivalent.toStringAsFixed(2)} PKR',
              style: GoogleFonts.notoSans(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildWithdrawalForm(ThemeData theme, AppState appState) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedMethod,
                decoration: const InputDecoration(
                  labelText: 'Payment Method',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                ),
                items: _methods.map((method) {
                  return DropdownMenuItem(
                    value: method,
                    child: Text(method),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedMethod = val);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _accountNumberController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Account / Wallet Number',
                  hintText: 'e.g. 03001234567',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone_android),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter account or wallet number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _accountNameController,
                decoration: const InputDecoration(
                  labelText: 'Account Title / Name',
                  hintText: 'e.g. Muhammad Ali',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter account title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Text(
                'Select Withdrawal Amount (PKR)',
                style: GoogleFonts.notoSans(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _amounts.map((amount) {
                  final isSelected = _selectedAmountPkr == amount;
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text('$amount PKR'),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => _selectedAmountPkr = amount);
                          }
                        },
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              Text(
                'Cost: ${_selectedAmountPkr * 100} Coins',
                style: GoogleFonts.notoSans(fontSize: 12, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isSubmitting ? null : () => _submitRequest(appState),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 50),
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : const Text('Submit Withdrawal'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionHistory(ThemeData theme) {
    if (_withdrawalHistory.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.history, size: 48, color: Colors.grey[400]),
              const SizedBox(height: 8),
              Text(
                'No transactions yet.',
                style: GoogleFonts.notoSans(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _withdrawalHistory.length,
      itemBuilder: (context, index) {
        final tx = _withdrawalHistory[index];
        final pkrAmount = tx['amountPkr'] ?? 0;
        final dateStr = tx['date'] ?? '';
        final method = tx['method'] ?? '';
        final status = tx['status'] ?? 'Pending';
        
        DateTime? parsedDate;
        if (dateStr.isNotEmpty) {
          parsedDate = DateTime.tryParse(dateStr);
        }
        
        String formattedDate = '';
        if (parsedDate != null) {
          formattedDate = '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.amber,
              child: Icon(Icons.monetization_on, color: Colors.white),
            ),
            title: Text('$pkrAmount PKR via $method'),
            subtitle: Text('Date: $formattedDate | Wallet: ${tx['accountNumber']}'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: status == 'Pending' ? Colors.orange[50] : Colors.green[50],
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: status == 'Pending' ? Colors.orange[200]! : Colors.green[200]!),
              ),
              child: Text(
                status,
                style: TextStyle(
                  color: status == 'Pending' ? Colors.orange[800] : Colors.green[800],
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
