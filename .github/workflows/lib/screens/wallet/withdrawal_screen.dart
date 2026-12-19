import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/validators.dart';
import '../../models/payment_models.dart';
import '../../providers/app_providers.dart';

class WithdrawalScreen extends ConsumerStatefulWidget {
  const WithdrawalScreen({super.key});

  @override
  ConsumerState<WithdrawalScreen> createState() => _WithdrawalScreenState();
}

class _WithdrawalScreenState extends ConsumerState<WithdrawalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _accountCtrl = TextEditingController();
  final _holderCtrl = TextEditingController();
  PaymentProvider _provider = PaymentProvider.esewa;
  bool _submitting = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _accountCtrl.dispose();
    _holderCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final res = await ref.read(appRepositoryProvider).submitWithdrawalRequest(
          amount: double.parse(_amountCtrl.text.trim()),
          provider: _provider,
          accountNumber: _accountCtrl.text.trim(),
          accountHolderName: _holderCtrl.text.trim(),
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(res.message),
        backgroundColor: res.success ? AppColors.success : AppColors.error,
      ),
    );
    if (res.success) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(walletBalanceProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Withdraw Winnings')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(LucideIcons.wallet, color: AppColors.gold),
                title: const Text('Available to Withdraw'),
                trailing: Text(
                  CurrencyFormatter.formatNpr(balance?.available ?? 0),
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<PaymentProvider>(
              value: _provider,
              decoration: const InputDecoration(labelText: 'Payout Method'),
              items: const [
                DropdownMenuItem(value: PaymentProvider.esewa, child: Text('eSewa')),
                DropdownMenuItem(value: PaymentProvider.khalti, child: Text('Khalti')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _provider = v);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              validator: (v) => Validators.positiveNumber(
                v,
                label: 'Amount',
                min: AppConfig.minWithdrawalNpr,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount (Min Rs. 100)',
                prefixIcon: Icon(LucideIcons.banknote, size: 18),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _accountCtrl,
              keyboardType: TextInputType.phone,
              validator: Validators.nepalPhone,
              decoration: const InputDecoration(
                labelText: 'eSewa / Khalti Mobile Number',
                prefixIcon: Icon(LucideIcons.phone, size: 18),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _holderCtrl,
              validator: (v) => Validators.requiredField(v, 'Account Holder Name'),
              decoration: const InputDecoration(
                labelText: 'Account Holder Full Name',
                prefixIcon: Icon(LucideIcons.user, size: 18),
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('REQUEST WITHDRAWAL'),
            ),
          ],
        ),
      ),
    );
  }
}
