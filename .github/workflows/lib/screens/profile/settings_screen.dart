import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _matchReminders = true;
  bool _roomAlerts = true;

  void _showPolicy(String title, String content) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(title),
        content: SingleChildScrollView(child: Text(content)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Policies')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Match Start Reminders'),
            subtitle: const Text('Get notified 15 minutes before NPT match time'),
            value: _matchReminders,
            onChanged: (v) => setState(() => _matchReminders = v),
          ),
          SwitchListTile(
            title: const Text('Room ID & Password Alerts'),
            subtitle: const Text('Push alerts when custom room opens'),
            value: _roomAlerts,
            onChanged: (v) => setState(() => _roomAlerts = v),
          ),
          const Divider(height: 24),
          ListTile(
            leading: const Icon(LucideIcons.shieldCheck, color: AppColors.gold),
            title: const Text('Fair-Play Policy'),
            onTap: () => _showPolicy(
              'Fair-Play Policy',
              '1. Emulators, scripts, auto-aim, wall-hacks, and modified APKs are strictly banned.\n'
                  '2. Teaming in Solo or Lone Wolf results in permanent suspension and prize forfeiture.\n'
                  '3. Players must use the exact Free Fire UID registered on Tournament Nepal.',
            ),
          ),
          ListTile(
            leading: const Icon(LucideIcons.fileText, color: AppColors.gold),
            title: const Text('Terms & Conditions'),
            onTap: () => _showPolicy(
              'Terms & Conditions',
              'Tournament Nepal is a community esports platform for Nepal. Entry fees and prize pools are denominated in NPR. All contest creations require administrator approval.',
            ),
          ),
          ListTile(
            leading: const Icon(LucideIcons.lock, color: AppColors.gold),
            title: const Text('Privacy Policy'),
            onTap: () => _showPolicy(
              'Privacy Policy',
              'We store only your profile, Free Fire UID, tournament registrations, and payment verification records securely in Firebase.',
            ),
          ),
          ListTile(
            leading: const Icon(LucideIcons.info, color: AppColors.gold),
            title: const Text('About Tournament Nepal'),
            subtitle: const Text('Version ${AppConfig.appVersion} (Build ${AppConfig.buildNumber})'),
          ),
        ],
      ),
    );
  }
}
