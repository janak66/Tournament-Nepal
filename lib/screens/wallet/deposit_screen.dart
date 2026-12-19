import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../models/payment_models.dart';
import '../../providers/app_providers.dart';

class DepositScreen extends ConsumerStatefulWidget {
  const DepositScreen({super.key});

  @override
  ConsumerState<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends ConsumerState<DepositScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController(text: '250');
  final _refCtrl = TextEditingController();
  PaymentProvider _provider = PaymentProvider.esewa;
  String? _proofPath;
  bool _submitting = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickProof() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file != null) setState(() => _proofPath = file.path);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final res = await ref.read(appRepositoryProvider).submitDepositRequest(
          amount: double.parse(_amountCtrl.text.trim()),
          provider: _provider,
          referenceCode: _refCtrl.text.trim(),
          proofImagePath: _proofPath,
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
    final settings = ref.watch(adminSettingsProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Deposit NPR')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.gold.withOpacity(0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(LucideIcons.qrCode, color: AppColors.gold, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Manual Payment Verification',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(settings?.paymentInstructions ?? ''),
                  const SizedBox(height: 10),
                  Text('eSewa ID: ${settings?.esewaId ?? "-"}',
                      style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.w700)),
                  Text('Khalti ID: ${settings?.khaltiId ?? "-"}',
                      style: const TextStyle(color: AppColors.royalPurple, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            DropdownButtonFormField<PaymentProvider>(
              value: _provider,
              decoration: const InputDecoration(labelText: 'Payment Provider'),
              items: PaymentProvider.values
                  .map((p) => DropdownMenuItem(value: p, child: Text(p.label)))
                  .toList(),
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
                min: AppConfig.minDepositNpr,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount (NPR)',
                prefixIcon: Icon(LucideIcons.banknote, size: 18),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _refCtrl,
              validator: (v) => Validators.requiredField(v, 'Transaction Reference Code'),
              decoration: const InputDecoration(
                labelText: 'Transaction ID / Reference Code',
                hintText: 'e.g. ESW-99281 or Khalti Ref',
                prefixIcon: Icon(LucideIcons.hash, size: 18),
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _pickProof,
              icon: const Icon(LucideIcons.upload),
              label: Text(_proofPath == null
                  ? 'Upload Payment Screenshot (Proof)'
                  : 'Proof Attached (${_proofPath!.split(RegExp(r'[/\\]')).last})'),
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
                  : const Text('SUBMIT FOR ADMIN VERIFICATION'),
            ),
          ],
        ),
      ),
    );
  }
}
