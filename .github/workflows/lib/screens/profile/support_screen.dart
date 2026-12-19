import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final _issueCtrl = TextEditingController();

  @override
  void dispose() {
    _issueCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(LucideIcons.mail, color: AppColors.gold),
              title: const Text('Customer Support Email'),
              subtitle: const Text(AppConfig.supportEmail),
            ),
          ),
          const SizedBox(height: 16),
          Text('Frequently Asked Questions', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          const ExpansionTile(
            title: Text('When do I receive the Room ID and Password?'),
            children: [
              Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Admins release Room ID & Password 10–15 minutes before the NPT start time. It appears in Tournament Details and My Contests for registered players.',
                ),
              ),
            ],
          ),
          const ExpansionTile(
            title: Text('How long does eSewa / Khalti verification take?'),
            children: [
              Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Manual payment proofs are reviewed by administrators within 5–30 minutes. Your wallet ledger updates immediately upon approval.',
                ),
              ),
            ],
          ),
          const ExpansionTile(
            title: Text('How do user-created contests work?'),
            children: [
              Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'Create a Lone Wolf or Clash Squad contest from the + Create tab. It enters PENDING_APPROVAL status until an admin approves it.',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Report a Problem', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          TextField(
            controller: _issueCtrl,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Describe your issue (e.g. match dispute, hacker UID, payment ref)...',
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              if (_issueCtrl.text.trim().isEmpty) return;
              _issueCtrl.clear();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Support ticket submitted! Our team will review it.'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            icon: const Icon(LucideIcons.send, size: 16),
            label: const Text('SUBMIT REPORT'),
          ),
        ],
      ),
    );
  }
}
