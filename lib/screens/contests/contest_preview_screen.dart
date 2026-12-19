import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/npt_time.dart';
import '../../models/tournament.dart';
import '../../providers/app_providers.dart';
import '../../widgets/tournament_card.dart';

class ContestPreviewScreen extends ConsumerStatefulWidget {
  final Tournament draft;

  const ContestPreviewScreen({super.key, required this.draft});

  @override
  ConsumerState<ContestPreviewScreen> createState() => _ContestPreviewScreenState();
}

class _ContestPreviewScreenState extends ConsumerState<ContestPreviewScreen> {
  bool _submitting = false;

  Future<void> _submitForApproval() async {
    setState(() => _submitting = true);
    final res = await ref.read(appRepositoryProvider).createUserContest(widget.draft);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message), backgroundColor: AppColors.success),
      );
      context.go('/contests');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.draft;
    return Scaffold(
      appBar: AppBar(title: const Text('Contest Live Preview')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.info.withOpacity(0.45)),
            ),
            child: const Row(
              children: [
                Icon(LucideIcons.info, color: AppColors.info, size: 18),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'This is how your contest will appear once approved by an administrator (status: PENDING_APPROVAL).',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TournamentCard(tournament: t, onTap: () {}),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Contest Summary', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  Text('Format: ${t.matchFormat}'),
                  Text('Team Size: ${t.teamSize}'),
                  Text('Max Entries: ${t.maxParticipants}'),
                  Text('Entry Fee: ${CurrencyFormatter.formatNpr(t.entryFee)}'),
                  Text('Prize Pool: ${CurrencyFormatter.formatNpr(t.prizePool)}'),
                  Text('Start: ${NptTime.formatDateTime(t.startTime)}'),
                  const Divider(height: 20),
                  const Text('Description', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text(t.description),
                  const SizedBox(height: 10),
                  const Text('Rules', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text(t.rules),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _submitting ? null : _submitForApproval,
            child: _submitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('SUBMIT FOR ADMIN APPROVAL'),
          ),
        ],
      ),
    );
  }
}
