import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/npt_time.dart';
import '../../core/utils/validators.dart';
import '../../models/tournament.dart';
import '../../providers/app_providers.dart';

class CreateCsScreen extends ConsumerStatefulWidget {
  const CreateCsScreen({super.key});

  @override
  ConsumerState<CreateCsScreen> createState() => _CreateCsScreenState();
}

class _CreateCsScreenState extends ConsumerState<CreateCsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _formatCtrl = TextEditingController(text: 'CS Custom • 13 Rounds • Limited Ammo');
  final _maxTeamsCtrl = TextEditingController(text: '8');
  final _entryFeeCtrl = TextEditingController(text: '200');
  final _prizePoolCtrl = TextEditingController(text: '1400');
  final _rulesCtrl = TextEditingController(
    text: '1. No Double Vector / M1887 spam.\n2. Unlimited Gloo Wall OFF.\n3. Mobile only.',
  );
  final _descCtrl = TextEditingController();

  SubMode _subMode = SubMode.fourVsFour;
  int _teamSize = 4;
  bool _feePerTeam = true;
  DateTime _startTime = DateTime.now().add(const Duration(days: 1, hours: 2));
  DateTime _closeTime = DateTime.now().add(const Duration(days: 1, hours: 1));
  String? _bannerPath;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _formatCtrl.dispose();
    _maxTeamsCtrl.dispose();
    _entryFeeCtrl.dispose();
    _prizePoolCtrl.dispose();
    _rulesCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final initial = isStart ? _startTime : _closeTime;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final combined = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      if (isStart) {
        _startTime = combined;
      } else {
        _closeTime = combined;
      }
    });
  }

  Future<void> _pickBanner() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file != null) setState(() => _bannerPath = file.path);
  }

  void _previewContest() {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider).valueOrNull;
    final prize = double.parse(_prizePoolCtrl.text.trim());
    final draft = Tournament(
      id: 'draft',
      title: _nameCtrl.text.trim(),
      mode: GameMode.clashSquad,
      subMode: _subMode,
      matchFormat: _formatCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      rules: _rulesCtrl.text.trim(),
      startTime: _startTime,
      registrationCloseTime: _closeTime,
      prizePool: prize,
      entryFee: double.parse(_entryFeeCtrl.text.trim()),
      feePerTeam: _feePerTeam,
      maxParticipants: int.parse(_maxTeamsCtrl.text.trim()),
      teamSize: _teamSize,
      status: TournamentStatus.upcoming,
      approvalStatus: ApprovalStatus.pendingApproval,
      isUserContest: true,
      organizerId: user?.uid ?? '',
      organizerName: user?.username ?? 'You',
      bannerUrl: _bannerPath,
      prizeDistribution: [
        PrizeTier(rank: '1st Squad', amount: prize * 0.75),
        PrizeTier(rank: '2nd Squad', amount: prize * 0.25),
      ],
      createdAt: DateTime.now(),
    );
    context.push('/create/preview', extra: draft);
  }

  @override
  Widget build(BuildContext context) {
    final customEnabled =
        ref.watch(adminSettingsProvider).valueOrNull?.customCsFormatsEnabled ?? true;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Clash Squad Contest')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              validator: (v) => Validators.requiredField(v, 'Contest Name'),
              decoration: const InputDecoration(
                labelText: 'Contest Name',
                hintText: 'e.g. Pokhara Friday CS 4v4',
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<SubMode>(
              value: _subMode,
              decoration: const InputDecoration(labelText: 'CS Subcategory'),
              items: [
                const DropdownMenuItem(value: SubMode.fourVsFour, child: Text('4v4 Standard')),
                if (customEnabled)
                  const DropdownMenuItem(value: SubMode.custom, child: Text('Custom Team Format')),
              ],
              onChanged: (v) {
                if (v != null) {
                  setState(() {
                    _subMode = v;
                    if (v == SubMode.fourVsFour) _teamSize = 4;
                  });
                }
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _formatCtrl,
              validator: (v) => Validators.requiredField(v, 'Match Format'),
              decoration: const InputDecoration(labelText: 'Match Format'),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _teamSize,
                    decoration: const InputDecoration(labelText: 'Team Size'),
                    items: (_subMode == SubMode.fourVsFour ? [4] : [2, 3, 4, 5, 6])
                        .map((s) => DropdownMenuItem(value: s, child: Text('$s Players')))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _teamSize = v);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _maxTeamsCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) => Validators.positiveNumber(v, label: 'Max Teams', min: 2),
                    decoration: const InputDecoration(labelText: 'Max Teams'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _entryFeeCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) => Validators.positiveNumber(v, label: 'Entry Fee', min: 0),
                    decoration: const InputDecoration(labelText: 'Entry Fee (NPR)'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _prizePoolCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) => Validators.positiveNumber(v, label: 'Prize Pool', min: 0),
                    decoration: const InputDecoration(labelText: 'Prize Pool (NPR)'),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Entry fee is per team (instead of per player)'),
              value: _feePerTeam,
              onChanged: (v) => setState(() => _feePerTeam = v),
            ),
            ListTile(
              tileColor: AppColors.surfaceElevated,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.border),
              ),
              leading: const Icon(LucideIcons.calendar, color: AppColors.gold),
              title: const Text('Match Date & Time (NPT)'),
              subtitle: Text(NptTime.formatDateTime(_startTime)),
              onTap: () => _pickDateTime(isStart: true),
            ),
            const SizedBox(height: 10),
            ListTile(
              tileColor: AppColors.surfaceElevated,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.border),
              ),
              leading: const Icon(LucideIcons.clock, color: AppColors.neonRed),
              title: const Text('Registration Closing Time (NPT)'),
              subtitle: Text(NptTime.formatDateTime(_closeTime)),
              onTap: () => _pickDateTime(isStart: false),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              validator: (v) => Validators.requiredField(v, 'Description'),
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _rulesCtrl,
              maxLines: 4,
              validator: (v) => Validators.requiredField(v, 'Rules'),
              decoration: const InputDecoration(labelText: 'Rules & Regulations'),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _pickBanner,
              icon: const Icon(LucideIcons.image),
              label: Text(_bannerPath == null ? 'Upload Optional Banner' : 'Banner Selected'),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _previewContest,
              icon: const Icon(LucideIcons.eye),
              label: const Text('LIVE PREVIEW & SUBMIT'),
            ),
          ],
        ),
      ),
    );
  }
}
