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

class CreateLoneWolfScreen extends ConsumerStatefulWidget {
  const CreateLoneWolfScreen({super.key});

  @override
  ConsumerState<CreateLoneWolfScreen> createState() => _CreateLoneWolfScreenState();
}

class _CreateLoneWolfScreenState extends ConsumerState<CreateLoneWolfScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _maxPartCtrl = TextEditingController(text: '16');
  final _entryFeeCtrl = TextEditingController(text: '50');
  final _prizePoolCtrl = TextEditingController(text: '1500');
  final _rulesCtrl = TextEditingController(
    text: '1. No character skills.\n2. No rooftop camping.\n3. Mobile devices only.',
  );
  final _descCtrl = TextEditingController();

  SubMode _subMode = SubMode.oneVsOne;
  DateTime _startTime = DateTime.now().add(const Duration(days: 1));
  DateTime _closeTime = DateTime.now().add(const Duration(hours: 23));
  String? _bannerPath;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _maxPartCtrl.dispose();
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
        if (_closeTime.isAfter(_startTime)) {
          _closeTime = _startTime.subtract(const Duration(minutes: 30));
        }
      } else {
        _closeTime = combined;
      }
    });
  }

  Future<void> _pickBanner() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() => _bannerPath = file.path);
    }
  }

  void _previewContest() {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider).valueOrNull;
    final prize = double.parse(_prizePoolCtrl.text.trim());
    final draft = Tournament(
      id: 'draft',
      title: _nameCtrl.text.trim(),
      mode: GameMode.loneWolf,
      subMode: _subMode,
      matchFormat: 'Lone Wolf ${_subMode.label} • Best of 9',
      description: _descCtrl.text.trim(),
      rules: _rulesCtrl.text.trim(),
      startTime: _startTime,
      registrationCloseTime: _closeTime,
      prizePool: prize,
      entryFee: double.parse(_entryFeeCtrl.text.trim()),
      feePerTeam: _subMode == SubMode.twoVsTwo,
      maxParticipants: int.parse(_maxPartCtrl.text.trim()),
      teamSize: _subMode.defaultTeamSize,
      status: TournamentStatus.upcoming,
      approvalStatus: ApprovalStatus.pendingApproval,
      isUserContest: true,
      organizerId: user?.uid ?? '',
      organizerName: user?.username ?? 'You',
      bannerUrl: _bannerPath,
      prizeDistribution: [
        PrizeTier(rank: '1st Place', amount: prize * 0.7),
        PrizeTier(rank: '2nd Place', amount: prize * 0.3),
      ],
      createdAt: DateTime.now(),
    );
    context.push('/create/preview', extra: draft);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Lone Wolf Contest')),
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
                hintText: 'e.g. Kathmandu 1v1 Headshot Battle',
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<SubMode>(
              value: _subMode,
              decoration: const InputDecoration(labelText: 'Match Format'),
              items: const [
                DropdownMenuItem(value: SubMode.oneVsOne, child: Text('1v1 (Solo Duel)')),
                DropdownMenuItem(value: SubMode.twoVsTwo, child: Text('2v2 (Duo Team Duel)')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _subMode = v);
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _maxPartCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) => Validators.positiveNumber(v, label: 'Max slots', min: 2),
                    decoration: InputDecoration(
                      labelText: _subMode == SubMode.oneVsOne ? 'Max Players' : 'Max Teams',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _entryFeeCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) => Validators.positiveNumber(v, label: 'Entry Fee', min: 0),
                    decoration: const InputDecoration(labelText: 'Entry Fee (NPR)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _prizePoolCtrl,
              keyboardType: TextInputType.number,
              validator: (v) => Validators.positiveNumber(v, label: 'Prize Pool', min: 0),
              decoration: const InputDecoration(labelText: 'Prize Pool (NPR)'),
            ),
            const SizedBox(height: 14),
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
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Describe map, weapons, and format...',
              ),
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
              label: Text(_bannerPath == null
                  ? 'Upload Optional Banner'
                  : 'Banner Selected (${_bannerPath!.split(RegExp(r'[/\\]')).last})'),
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
