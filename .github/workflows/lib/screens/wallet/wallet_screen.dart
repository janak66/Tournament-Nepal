import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/npt_time.dart';
import '../../models/wallet_models.dart';
import '../../providers/app_providers.dart';
import '../../widgets/empty_state_view.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  TransactionType? _filter;

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(walletBalanceProvider).valueOrNull;
    final txs = ref.watch(transactionsProvider).valueOrNull ?? [];
    final filtered = _filter == null ? txs : txs.where((t) => t.type == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Wallet & Ledger')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Balance Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.heroBannerGradient,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.gold.withOpacity(0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Available Balance',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  CurrencyFormatter.formatNpr(balance?.available ?? 0),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: AppColors.gold,
                        fontWeight: FontWeight.w900,
                      ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(LucideIcons.clock, size: 15, color: AppColors.warning),
                    const SizedBox(width: 6),
                    Text(
                      'Pending Verification: ${CurrencyFormatter.formatNpr(balance?.pending ?? 0)}',
                      style: const TextStyle(color: AppColors.warning, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.push('/wallet/deposit'),
                        icon: const Icon(LucideIcons.arrowDownLeft, size: 18),
                        label: const Text('DEPOSIT'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.push('/wallet/withdraw'),
                        icon: const Icon(LucideIcons.arrowUpRight, size: 18),
                        label: const Text('WITHDRAW'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Text('Transaction History', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
                const SizedBox(width: 8),
                ...TransactionType.values.map((type) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(type.label),
                        selected: _filter == type,
                        onSelected: (_) => setState(
                          () => _filter = _filter == type ? null : type,
                        ),
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (filtered.isEmpty)
            const EmptyStateView(
              icon: LucideIcons.receipt,
              title: 'No Transactions Yet',
              subtitle: 'Deposits, tournament entry fees, and prize winnings appear here.',
            )
          else
            ...filtered.map((tx) {
              final isCredit = tx.type.isCredit;
              final statusColor = tx.status == TransactionStatus.completed
                  ? AppColors.success
                  : tx.status == TransactionStatus.pending
                      ? AppColors.warning
                      : AppColors.error;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        (isCredit ? AppColors.success : AppColors.neonRed).withOpacity(0.15),
                    child: Icon(
                      isCredit ? LucideIcons.arrowDownLeft : LucideIcons.arrowUpRight,
                      color: isCredit ? AppColors.success : AppColors.neonRed,
                      size: 18,
                    ),
                  ),
                  title: Text(tx.description,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                  subtitle: Text(
                    '${NptTime.formatShortDateTime(tx.createdAt)} • ${tx.status.label}',
                    style: TextStyle(color: statusColor, fontSize: 11.5),
                  ),
                  trailing: Text(
                    '${isCredit ? "+" : "-"}${CurrencyFormatter.formatNpr(tx.amount)}',
                    style: TextStyle(
                      color: isCredit ? AppColors.success : AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
