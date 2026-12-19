import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../models/payment_models.dart';
import '../../models/tournament.dart';
import '../../providers/app_providers.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    if (user == null || !user.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Restricted')),
        body: const Center(
          child: Text('Access Denied: Administrator role required.'),
        ),
      );
    }

    final users = ref.watch(allUsersProvider).valueOrNull ?? [];
    final tournaments = ref.watch(tournamentsProvider).valueOrNull ?? [];
    final payments = ref.watch(allPaymentRequestsProvider).valueOrNull ?? [];
    final withdrawals = ref.watch(allWithdrawalsProvider).valueOrNull ?? [];

    final activeCount = tournaments
        .where((t) =>
            t.approvalStatus == ApprovalStatus.approved &&
            (t.status == TournamentStatus.upcoming ||
                t.status == TournamentStatus.liveSoon ||
                t.status == TournamentStatus.ongoing))
        .length;
    final pendingContests = tournaments
        .where((t) => t.approvalStatus == ApprovalStatus.pendingApproval)
        .length;
    final pendingPayments =
        payments.where((p) => p.status == RequestStatus.pending).length;
    final pendingWithdrawals =
        withdrawals.where((w) => w.status == RequestStatus.pending).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.65,
            children: [
              _StatCard('Total Users', '${users.length}', LucideIcons.users, AppColors.info),
              _StatCard('Total Tournaments', '${tournaments.length}', LucideIcons.trophy, AppColors.gold),
              _StatCard('Active Lobbies', '$activeCount', LucideIcons.flame, AppColors.success),
              _StatCard('Pending Contests', '$pendingContests', LucideIcons.clock, AppColors.warning),
              _StatCard('Pending Deposits', '$pendingPayments', LucideIcons.wallet, AppColors.neonRed),
              _StatCard('Pending Withdrawals', '$pendingWithdrawals', LucideIcons.arrowUpRight, AppColors.royalPurple),
            ],
          ),
          const SizedBox(height: 20),
          Text('Management Modules', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          _AdminTile(
            icon: LucideIcons.trophy,
            title: 'Tournament & Room Management',
            subtitle: 'Create, edit, delete tournaments & release Room ID/Pass',
            onTap: () => context.push('/admin/tournaments'),
          ),
          _AdminTile(
            icon: LucideIcons.checkSquare,
            title: 'Contest Approvals ($pendingContests)',
            subtitle: 'Review user-submitted Lone Wolf & Clash Squad contests',
            onTap: () => context.push('/admin/contests'),
          ),
          _AdminTile(
            icon: LucideIcons.creditCard,
            title: 'Payment & Withdrawal Verification',
            subtitle: 'Verify eSewa/Khalti proofs, payouts & payment settings',
            onTap: () => context.push('/admin/payments'),
          ),
          _AdminTile(
            icon: LucideIcons.award,
            title: 'Match Results & Prize Distribution',
            subtitle: 'Update live scores, winners & credit NPR prizes',
            onTap: () => context.push('/admin/results'),
          ),
          _AdminTile(
            icon: LucideIcons.userCog,
            title: 'Users, Announcements & Broadcasts',
            subtitle: 'Ban/suspend accounts, publish news & push alerts',
            onTap: () => context.push('/admin/users-announcements'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AdminTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: AppColors.gold),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(LucideIcons.chevronRight, size: 18),
        onTap: onTap,
      ),
    );
  }
}
