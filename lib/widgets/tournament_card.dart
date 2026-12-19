import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/npt_time.dart';
import '../models/tournament.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final bool pulse;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.pulse = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.6), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pulse) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class TournamentCard extends StatelessWidget {
  final Tournament tournament;
  final VoidCallback onTap;
  final VoidCallback? onRulesTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;

  const TournamentCard({
    super.key,
    required this.tournament,
    required this.onTap,
    this.onRulesTap,
    this.isFavorite = false,
    this.onFavoriteTap,
  });

  Color _statusColor(TournamentStatus status) {
    switch (status) {
      case TournamentStatus.liveSoon:
      case TournamentStatus.ongoing:
        return AppColors.neonRed;
      case TournamentStatus.upcoming:
        return AppColors.info;
      case TournamentStatus.completed:
        return AppColors.success;
      case TournamentStatus.cancelled:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(tournament.status);
    final isLive = tournament.status == TournamentStatus.liveSoon ||
        tournament.status == TournamentStatus.ongoing;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.cardGradient,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top visual banner strip
            Container(
              height: 110,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
                gradient: LinearGradient(
                  colors: tournament.mode == GameMode.loneWolf
                      ? [const Color(0xFF4C0D1A), const Color(0xFF171A2B)]
                      : tournament.mode == GameMode.clashSquad
                          ? [const Color(0xFF3E2408), const Color(0xFF171A2B)]
                          : [const Color(0xFF2D124A), const Color(0xFF171A2B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -12,
                    bottom: -14,
                    child: Icon(
                      LucideIcons.trophy,
                      size: 96,
                      color: AppColors.gold.withOpacity(0.08),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                StatusBadge(
                                  label: tournament.status.label,
                                  color: statusColor,
                                  pulse: isLive,
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.45),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${tournament.mode.shortLabel} • ${tournament.subMode.label}',
                                    style: const TextStyle(
                                      color: AppColors.goldLight,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (onFavoriteTap != null)
                              InkWell(
                                onTap: onFavoriteTap,
                                child: Icon(
                                  isFavorite ? Icons.favorite : Icons.favorite_border,
                                  color: isFavorite ? AppColors.neonRed : AppColors.textSecondary,
                                  size: 20,
                                ),
                              ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tournament.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                const Icon(LucideIcons.calendar,
                                    size: 13, color: AppColors.textSecondary),
                                const SizedBox(width: 5),
                                Text(
                                  NptTime.formatShortDateTime(tournament.startTime),
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Metrics & Actions
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      _MetricTile(
                        icon: LucideIcons.trophy,
                        iconColor: AppColors.gold,
                        value: CurrencyFormatter.formatNpr(tournament.prizePool),
                        label: 'Prize Pool',
                      ),
                      _MetricTile(
                        icon: LucideIcons.ticket,
                        iconColor: AppColors.textSecondary,
                        value: tournament.entryFee == 0
                            ? 'FREE'
                            : CurrencyFormatter.formatNpr(tournament.entryFee),
                        label: tournament.feePerTeam ? 'Per Team' : 'Entry Fee',
                      ),
                      _MetricTile(
                        icon: LucideIcons.users,
                        iconColor: tournament.availableSlots <= 10
                            ? AppColors.neonRed
                            : AppColors.success,
                        value: '${tournament.joinedCount}/${tournament.maxParticipants}',
                        label: '${tournament.availableSlots} left',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: OutlinedButton.icon(
                          onPressed: onRulesTap ?? onTap,
                          icon: const Icon(LucideIcons.fileText, size: 15),
                          label: const Text('Rules'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 3,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: tournament.isRegistrationOpen
                                ? AppColors.goldGradient
                                : null,
                            color: tournament.isRegistrationOpen
                                ? null
                                : AppColors.surfaceHighlight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: onTap,
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      tournament.isRegistrationOpen
                                          ? 'Enter Now'
                                          : 'View Details',
                                      style: TextStyle(
                                        color: tournament.isRegistrationOpen
                                            ? Colors.black
                                            : AppColors.textPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Icon(
                                      LucideIcons.arrowRight,
                                      size: 16,
                                      color: tournament.isRegistrationOpen
                                          ? Colors.black
                                          : AppColors.textPrimary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _MetricTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 17, color: iconColor),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
