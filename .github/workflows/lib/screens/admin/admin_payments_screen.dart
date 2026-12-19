import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/npt_time.dart';
import '../../models/payment_models.dart';
import '../../providers/app_providers.dart';
import '../../widgets/empty_state_view.dart';

class AdminPaymentsScreen extends ConsumerWidget {
  const AdminPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deposits = ref.watch(allPaymentRequestsProvider).valueOrNull ?? [];
    final withdrawals = ref.watch(allWithdrawalsProvider).valueOrNull ?? [];
    final settings = ref.watch(adminSettingsProvider).valueOrNull;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Payment Verification'),
          bottom: const TabBar(
            indicatorColor: AppColors.gold,
            tabs: [
              Tab(text: 'Deposits'),
              Tab(text: 'Withdrawals'),
              Tab(text: 'QR / Config'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Deposits Tab
            deposits.isEmpty
                ? const EmptyStateView(
                    title: 'No Deposit Requests',
                    subtitle: 'Pending eSewa/Khalti verification requests appear here.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: deposits.length,
                    itemBuilder: (_, i) {
                      final d = deposits[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${d.username} • ${d.provider.label}',
                                      style: const TextStyle(fontWeight: FontWeight.w700)),
                                  Text(CurrencyFormatter.formatNpr(d.amount),
                                      style: const TextStyle(
                                          color: AppColors.gold, fontWeight: FontWeight.w800)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('Ref: ${d.referenceCode} • ${NptTime.formatShortDateTime(d.createdAt)}',
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                              Text('Status: ${d.status.label}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: d.status == RequestStatus.approved
                                        ? AppColors.success
                                        : d.status == RequestStatus.rejected
                                            ? AppColors.error
                                            : AppColors.warning,
                                  )),
                              if (d.status == RequestStatus.pending) ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => ref
                                            .read(appRepositoryProvider)
                                            .adminReviewPayment(requestId: d.id, approve: false),
                                        icon: const Icon(LucideIcons.x, size: 16, color: AppColors.error),
                                        label: const Text('Reject'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () => ref
                                            .read(appRepositoryProvider)
                                            .adminReviewPayment(requestId: d.id, approve: true),
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.success),
                                        icon: const Icon(LucideIcons.check, size: 16),
                                        label: const Text('Approve'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // Withdrawals Tab
            withdrawals.isEmpty
                ? const EmptyStateView(
                    title: 'No Withdrawal Requests',
                    subtitle: 'User payout requests appear here.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: withdrawals.length,
                    itemBuilder: (_, i) {
                      final w = withdrawals[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${w.username} • ${w.provider.label}',
                                      style: const TextStyle(fontWeight: FontWeight.w700)),
                                  Text(CurrencyFormatter.formatNpr(w.amount),
                                      style: const TextStyle(
                                          color: AppColors.gold, fontWeight: FontWeight.w800)),
                                ],
                              ),
                              Text('Account: ${w.accountNumber} (${w.accountHolderName})'),
                              Text('Status: ${w.status.label}'),
                              if (w.status == RequestStatus.pending) ...[
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => ref
                                            .read(appRepositoryProvider)
                                            .adminReviewWithdrawal(
                                                requestId: w.id, approve: false),
                                        child: const Text('Reject & Refund'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () => ref
                                            .read(appRepositoryProvider)
                                            .adminReviewWithdrawal(
                                                requestId: w.id, approve: true),
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.success),
                                        child: const Text('Mark Paid'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // QR / Config Tab
            _PaymentConfigTab(
              initialEsewa: settings?.esewaId ?? '',
              initialKhalti: settings?.khaltiId ?? '',
              initialInstructions: settings?.paymentInstructions ?? '',
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentConfigTab extends ConsumerStatefulWidget {
  final String initialEsewa;
  final String initialKhalti;
  final String initialInstructions;

  const _PaymentConfigTab({
    required this.initialEsewa,
    required this.initialKhalti,
    required this.initialInstructions,
  });

  @override
  ConsumerState<_PaymentConfigTab> createState() => _PaymentConfigTabState();
}

class _PaymentConfigTabState extends ConsumerState<_PaymentConfigTab> {
  late final TextEditingController _esewaCtrl;
  late final TextEditingController _khaltiCtrl;
  late final TextEditingController _instCtrl;

  @override
  void initState() {
    super.initState();
    _esewaCtrl = TextEditingController(text: widget.initialEsewa);
    _khaltiCtrl = TextEditingController(text: widget.initialKhalti);
    _instCtrl = TextEditingController(text: widget.initialInstructions);
  }

  @override
  void dispose() {
    _esewaCtrl.dispose();
    _khaltiCtrl.dispose();
    _instCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(adminSettingsProvider).valueOrNull;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _esewaCtrl,
          decoration: const InputDecoration(labelText: 'eSewa Merchant ID / Number'),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _khaltiCtrl,
          decoration: const InputDecoration(labelText: 'Khalti Merchant ID / Number'),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _instCtrl,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Manual Payment Instructions'),
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: () async {
            if (current == null) return;
            await ref.read(appRepositoryProvider).adminUpdateSettings(
                  current.copyWith(
                    esewaId: _esewaCtrl.text.trim(),
                    khaltiId: _khaltiCtrl.text.trim(),
                    paymentInstructions: _instCtrl.text.trim(),
                  ),
                );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Payment settings updated.'),
                  backgroundColor: AppColors.success,
                ),
              );
            }
          },
          child: const Text('SAVE PAYMENT CONFIG'),
        ),
      ],
    );
  }
}
