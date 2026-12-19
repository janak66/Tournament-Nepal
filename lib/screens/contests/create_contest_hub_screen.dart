import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/app_providers.dart';

class CreateContestHubScreen extends ConsumerWidget {
  const CreateContestHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Your Contest')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.heroBannerGradient,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(LucideIcons.sparkles, color: AppColors.gold, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'HOST COMMUNITY TOURNAMENTS',
                      style: TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Launch a Lone Wolf or Clash Squad Contest',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Submit your contest with custom rules, entry fee, and prize pool. Once approved by an administrator, players across Nepal can join!',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _ContestTypeCard(
            title: 'Create Lone Wolf Contest',
            subtitle: '1v1 & 2v2 Iron Cage duels with fast brackets',
            bullets: const [
              'Supports 1v1 Solo & 2v2 Duo formats',
              'Custom entry fee & prize distribution',
              'Live preview before admin submission',
            ],
            icon: LucideIcons.swords,
            accent: AppColors.neonRed,
            onTap: () => context.push('/create/lone-wolf'),
          ),
          const SizedBox(height: 14),
          _ContestTypeCard(
            title: 'Create Clash Squad Contest',
            subtitle: '4v4 or Custom CS team battles',
            bullets: const [
              'Supports 4v4 & Custom team sizes',
              'Per-player or per-team entry fee options',
              'Team names, leaders & teammate UIDs',
            ],
            icon: LucideIcons.shield,
            accent: AppColors.gold,
            onTap: () => context.push('/create/clash-squad'),
          ),
          const SizedBox(height: 20),
          if (user != null)
            OutlinedButton.icon(
              onPressed: () => context.go('/contests'),
              icon: const Icon(LucideIcons.layoutList, size: 18),
              label: const Text('View & Manage My Created Contests'),
            ),
        ],
      ),
    );
  }
}

class _ContestTypeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<String> bullets;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  const _ContestTypeCard({
    required this.title,
    required this.subtitle,
    required this.bullets,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accent.withOpacity(0.55)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accent, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 2),
                      Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Icon(LucideIcons.chevronRight, color: accent),
              ],
            ),
            const SizedBox(height: 14),
            ...bullets.map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  children: [
                    Icon(LucideIcons.check, size: 14, color: accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(b, style: const TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
