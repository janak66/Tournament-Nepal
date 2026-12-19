import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../models/tournament.dart';
import '../../providers/app_providers.dart';

class ModesScreen extends ConsumerWidget {
  const ModesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(adminSettingsProvider).valueOrNull;
    final tournaments = ref.watch(approvedTournamentsProvider);

    int countFor(GameMode mode, [SubMode? sub]) {
      return tournaments
          .where((t) =>
              t.mode == mode &&
              (sub == null || t.subMode == sub) &&
              t.status != TournamentStatus.cancelled)
          .length;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Tournament Modes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ModeGroupCard(
            title: 'Free Fire (Battle Royale)',
            subtitle: 'Classic survival lobbies across Bermuda, Purgatory & Kalahari',
            icon: LucideIcons.crosshair,
            accent: AppColors.royalPurple,
            onViewAll: () => context.push('/tournaments?mode=${GameMode.freeFire.name}'),
            subModes: [
              _SubModeItem(
                label: 'Solo',
                count: countFor(GameMode.freeFire, SubMode.solo),
                onTap: () => context.push(
                  '/tournaments?mode=${GameMode.freeFire.name}&sub=${SubMode.solo.name}',
                ),
              ),
              _SubModeItem(
                label: 'Duo',
                count: countFor(GameMode.freeFire, SubMode.duo),
                onTap: () => context.push(
                  '/tournaments?mode=${GameMode.freeFire.name}&sub=${SubMode.duo.name}',
                ),
              ),
              _SubModeItem(
                label: 'Squad',
                count: countFor(GameMode.freeFire, SubMode.squad),
                onTap: () => context.push(
                  '/tournaments?mode=${GameMode.freeFire.name}&sub=${SubMode.squad.name}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ModeGroupCard(
            title: 'Lone Wolf',
            subtitle: 'High-intensity Iron Cage duels & fast knockout brackets',
            icon: LucideIcons.swords,
            accent: AppColors.neonRed,
            onViewAll: () => context.push('/tournaments?mode=${GameMode.loneWolf.name}'),
            subModes: [
              _SubModeItem(
                label: '1v1',
                count: countFor(GameMode.loneWolf, SubMode.oneVsOne),
                onTap: () => context.push(
                  '/tournaments?mode=${GameMode.loneWolf.name}&sub=${SubMode.oneVsOne.name}',
                ),
              ),
              _SubModeItem(
                label: '2v2',
                count: countFor(GameMode.loneWolf, SubMode.twoVsTwo),
                onTap: () => context.push(
                  '/tournaments?mode=${GameMode.loneWolf.name}&sub=${SubMode.twoVsTwo.name}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ModeGroupCard(
            title: 'Clash Squad (CS)',
            subtitle: 'Tactical 4v4 round-based squad battles & custom rooms',
            icon: LucideIcons.shield,
            accent: AppColors.gold,
            onViewAll: () => context.push('/tournaments?mode=${GameMode.clashSquad.name}'),
            subModes: [
              _SubModeItem(
                label: '4v4',
                count: countFor(GameMode.clashSquad, SubMode.fourVsFour),
                onTap: () => context.push(
                  '/tournaments?mode=${GameMode.clashSquad.name}&sub=${SubMode.fourVsFour.name}',
                ),
              ),
              if (settings?.customCsFormatsEnabled ?? true)
                _SubModeItem(
                  label: 'Custom Formats',
                  count: countFor(GameMode.clashSquad, SubMode.custom),
                  onTap: () => context.push(
                    '/tournaments?mode=${GameMode.clashSquad.name}&sub=${SubMode.custom.name}',
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeGroupCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onViewAll;
  final List<_SubModeItem> subModes;

  const _ModeGroupCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onViewAll,
    required this.subModes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accent, size: 24),
              ),
              const SizedBox(width: 12),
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
              TextButton(onPressed: onViewAll, child: const Text('View All')),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: subModes.map((s) {
              return InkWell(
                onTap: s.onTap,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        s.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${s.count}',
                          style: TextStyle(
                            color: accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _SubModeItem {
  final String label;
  final int count;
  final VoidCallback onTap;

  const _SubModeItem({
    required this.label,
    required this.count,
    required this.onTap,
  });
}
