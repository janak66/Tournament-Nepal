import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/validators.dart';
import '../../models/tournament.dart';
import '../../providers/app_providers.dart';

class TournamentRegisterScreen extends ConsumerStatefulWidget {
  final String tournamentId;

  const TournamentRegisterScreen({super.key, required this.tournamentId});

  @override
  ConsumerState<TournamentRegisterScreen> createState() =>
      _TournamentRegisterScreenState();
}

class _TournamentRegisterScreenState
    extends ConsumerState<TournamentRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _playerNameCtrl = TextEditingController();
  final _uidCtrl = TextEditingController();
  final _teamNameCtrl = TextEditingController();
  final _teamLeaderCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final List<TextEditingController> _teammateCtrls = [];
  bool _submitting = false;
  bool _initialized = false;

  @override
  void dispose() {
    _playerNameCtrl.dispose();
    _uidCtrl.dispose();
    _teamNameCtrl.dispose();
    _teamLeaderCtrl.dispose();
    _phoneCtrl.dispose();
    for (final c in _teammateCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _initFields(Tournament t) {
    if (_initialized) return;
    _initialized = true;
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user != null) {
      _playerNameCtrl.text = user.username;
      _uidCtrl.text = user.freeFireUid ?? '';
      _teamLeaderCtrl.text = user.username;
      _phoneCtrl.text = user.phone ?? '';
    }
    final extraMembers = (t.teamSize - 1).clamp(0, 5);
    for (var i = 0; i < extraMembers; i++) {
      _teammateCtrls.add(TextEditingController());
    }
  }

  Future<void> _submit(Tournament t) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final res = await ref.read(appRepositoryProvider).registerForTournament(
          tournamentId: t.id,
          playerName: _playerNameCtrl.text,
          freeFireUid: _uidCtrl.text,
          teamName: t.teamSize > 1 ? _teamNameCtrl.text : null,
          teamLeader: t.teamSize > 1 ? _teamLeaderCtrl.text : null,
          teammateUids: _teammateCtrls
              .map((c) => c.text.trim())
              .where((s) => s.isNotEmpty)
              .toList(),
          contactPhone: _phoneCtrl.text,
        );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (res.success) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Row(
            children: [
              Icon(LucideIcons.checkCircle2, color: AppColors.success),
              SizedBox(width: 8),
              Text('Registration Confirmed!'),
            ],
          ),
          content: Text(
            'You are registered for "${t.title}". You can view match updates and Room ID/Password in My Contests.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.go('/contests');
              },
              child: const Text('Go to My Contests'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tournaments = ref.watch(tournamentsProvider).valueOrNull ?? [];
    final tournament =
        tournaments.where((t) => t.id == widget.tournamentId).firstOrNull;
    final wallet = ref.watch(walletBalanceProvider).valueOrNull;
    final teams = ref.watch(userTeamsProvider).valueOrNull ?? [];

    if (tournament == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Register')),
        body: const Center(child: Text('Tournament not found.')),
      );
    }
    _initFields(tournament);

    final isTeamMode = tournament.teamSize > 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Tournament Registration')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Summary Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tournament.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${tournament.mode.label} • ${tournament.subMode.label}',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Entry Fee',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 11)),
                      Text(
                        tournament.entryFee == 0
                            ? 'FREE'
                            : CurrencyFormatter.formatNpr(tournament.entryFee),
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Wallet Check Box
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (wallet?.available ?? 0) >= tournament.entryFee
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (wallet?.available ?? 0) >= tournament.entryFee
                      ? AppColors.success.withOpacity(0.5)
                      : AppColors.error.withOpacity(0.5),
                ),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.wallet, size: 18, color: AppColors.gold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Wallet Balance: ${CurrencyFormatter.formatNpr(wallet?.available ?? 0)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if ((wallet?.available ?? 0) < tournament.entryFee)
                    TextButton(
                      onPressed: () => context.push('/wallet/deposit'),
                      child: const Text('Deposit Now'),
                    ),
                ],
              ),
            ),

            // Quick Auto-Fill from Saved Teams
            if (isTeamMode && teams.isNotEmpty) ...[
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Quick Fill from My Teams (Optional)',
                  prefixIcon: Icon(LucideIcons.users, size: 18),
                ),
                items: teams
                    .map((tm) => DropdownMenuItem(
                          value: tm.id,
                          child: Text('${tm.name} [${tm.tag}]'),
                        ))
                    .toList(),
                onChanged: (teamId) {
                  final tm = teams.where((x) => x.id == teamId).firstOrNull;
                  if (tm == null) return;
                  setState(() {
                    _teamNameCtrl.text = tm.name;
                    if (tm.members.isNotEmpty) {
                      _teamLeaderCtrl.text = tm.members.first.name;
                      _uidCtrl.text = tm.members.first.freeFireUid;
                    }
                    for (var i = 0; i < _teammateCtrls.length; i++) {
                      if (i + 1 < tm.members.length) {
                        _teammateCtrls[i].text = tm.members[i + 1].freeFireUid;
                      }
                    }
                  });
                },
              ),
            ],

            const SizedBox(height: 16),

            if (isTeamMode) ...[
              TextFormField(
                controller: _teamNameCtrl,
                validator: (v) => Validators.requiredField(v, 'Team Name'),
                decoration: const InputDecoration(
                  labelText: 'Team Name',
                  prefixIcon: Icon(LucideIcons.shield, size: 18),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _teamLeaderCtrl,
                validator: (v) => Validators.requiredField(v, 'Team Leader'),
                decoration: const InputDecoration(
                  labelText: 'Team Leader Name',
                  prefixIcon: Icon(LucideIcons.crown, size: 18),
                ),
              ),
              const SizedBox(height: 14),
            ],

            TextFormField(
              controller: _playerNameCtrl,
              validator: (v) => Validators.requiredField(v, 'Player Name'),
              decoration: InputDecoration(
                labelText: isTeamMode ? 'Leader In-Game Name' : 'Player In-Game Name',
                prefixIcon: const Icon(LucideIcons.user, size: 18),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _uidCtrl,
              keyboardType: TextInputType.number,
              validator: Validators.freeFireUid,
              decoration: InputDecoration(
                labelText: isTeamMode ? 'Leader Free Fire UID' : 'Free Fire UID',
                prefixIcon: const Icon(LucideIcons.gamepad2, size: 18),
              ),
            ),

            for (var i = 0; i < _teammateCtrls.length; i++) ...[
              const SizedBox(height: 14),
              TextFormField(
                controller: _teammateCtrls[i],
                keyboardType: TextInputType.number,
                validator: Validators.freeFireUid,
                decoration: InputDecoration(
                  labelText: 'Teammate ${i + 2} Free Fire UID',
                  prefixIcon: const Icon(LucideIcons.userPlus, size: 18),
                ),
              ),
            ],

            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              validator: Validators.nepalPhone,
              decoration: const InputDecoration(
                labelText: 'Contact Phone (Nepal 98/97...)',
                prefixIcon: Icon(LucideIcons.phone, size: 18),
              ),
            ),

            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submitting ? null : () => _submit(tournament),
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : Text(
                      tournament.entryFee == 0
                          ? 'CONFIRM FREE ENTRY'
                          : 'PAY ${CurrencyFormatter.formatNpr(tournament.entryFee)} & ENTER',
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
