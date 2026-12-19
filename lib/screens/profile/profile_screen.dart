import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/app_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final wallet = ref.watch(walletBalanceProvider).valueOrNull;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: Center(
          child: ElevatedButton(
            onPressed: () => context.go('/login'),
            child: const Text('LOGIN TO VIEW PROFILE'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Player Profile'),
        actions: [
          IconButton(
            onPressed: () => context.push('/profile/edit'),
            icon: const Icon(LucideIcons.edit3, size: 20),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.heroBannerGradient,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.surfaceElevated,
                  child: Text(
                    user.username[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.gold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.username,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'ID: ${user.tnId}  •  FF UID: ${user.freeFireUid ?? "Not Set"}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 10),
                if (user.referralCode.isNotEmpty)
                  InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: user.referralCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Referral code copied!')),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.gold.withOpacity(0.5)),
                      ),
                      child: Text(
                        'Referral Code: ${user.referralCode} (Tap to copy)',
                        style: const TextStyle(color: AppColors.gold, fontSize: 11.5),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatBox('Joined', '${user.tournamentsJoined}'),
                    _StatBox('Wins', '${user.totalWins}'),
                    _StatBox('Earnings', CurrencyFormatter.formatCompactNpr(user.totalEarnings)),
                    _StatBox('Created', '${user.createdContestsCount}'),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          if (user.isAdmin) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                gradient: AppColors.primaryRedGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: const Icon(LucideIcons.shieldAlert, color: Colors.white),
                title: const Text(
                  'Administrator Dashboard',
                  style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
                ),
                subtitle: const Text(
                  'Manage tournaments, payments, contests & users',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                trailing: const Icon(LucideIcons.chevronRight, color: Colors.white),
                onTap: () => context.push('/admin'),
              ),
            ),
          ],

          _MenuTile(
            icon: LucideIcons.edit,
            title: 'Edit Profile',
            subtitle: 'Update username, Free Fire UID, avatar',
            onTap: () => context.push('/profile/edit'),
          ),
          _MenuTile(
            icon: LucideIcons.trophy,
            title: 'My Contests',
            subtitle: 'Joined & created tournaments',
            onTap: () => context.go('/contests'),
          ),
          _MenuTile(
            icon: LucideIcons.users,
            title: 'My Teams',
            subtitle: 'Manage squads & teammate UIDs',
            onTap: () => context.push('/profile/teams'),
          ),
          _MenuTile(
            icon: LucideIcons.wallet,
            title: 'Wallet & Transactions',
            subtitle: 'Balance: ${CurrencyFormatter.formatNpr(wallet?.available ?? 0)}',
            onTap: () => context.go('/wallet'),
          ),
          _MenuTile(
            icon: LucideIcons.settings,
            title: 'Settings & Policies',
            subtitle: 'Notifications, Terms, Privacy & Fair-Play',
            onTap: () => context.push('/profile/settings'),
          ),
          _MenuTile(
            icon: LucideIcons.helpCircle,
            title: 'Help & Support',
            subtitle: 'FAQ, contact support & report a problem',
            onTap: () => context.push('/profile/support'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(appRepositoryProvider).logout();
              if (context.mounted) context.go('/welcome');
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.neonRed,
              side: const BorderSide(color: AppColors.neonRed),
            ),
            icon: const Icon(LucideIcons.logOut, size: 18),
            label: const Text('LOGOUT'),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: AppColors.gold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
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
        leading: Icon(icon, color: AppColors.gold, size: 20),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.textMuted),
        onTap: onTap,
      ),
    );
  }
}
