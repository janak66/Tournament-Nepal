import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_providers.dart';
import '../../widgets/tn_logo.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  Future<void> _demoLogin(
    BuildContext context,
    WidgetRef ref,
    String email,
    String password,
  ) async {
    final res = await ref.read(appRepositoryProvider).login(
          email: email,
          password: password,
        );
    if (!context.mounted) return;
    if (res.success) {
      context.go('/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF200A2E), AppColors.background, Color(0xFF1E0812)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                const Center(child: TnLogo(size: 56)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.heroBannerGradient,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.neonRed.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.neonRed.withOpacity(0.6)),
                        ),
                        child: const Text(
                          'NEPAL FREE FIRE ESPORTS',
                          style: TextStyle(
                            color: AppColors.neonRed,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Compete in Daily Free Fire, Lone Wolf & Clash Squad Tournaments',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              height: 1.15,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Win NPR prizes via eSewa & Khalti, host your own custom contests, and climb the Nepal leaderboard.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 18),
                      const Row(
                        children: [
                          _FeaturePill(icon: LucideIcons.shieldCheck, label: 'Fair Play'),
                          SizedBox(width: 8),
                          _FeaturePill(icon: LucideIcons.clock, label: 'NPT Schedule'),
                          SizedBox(width: 8),
                          _FeaturePill(icon: LucideIcons.trophy, label: 'NPR Prizes'),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => context.push('/login'),
                  child: const Text('LOGIN TO ACCOUNT'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.push('/register'),
                  child: const Text('CREATE NEW ACCOUNT'),
                ),
                if (AppConfig.isDemoMode) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 10),
                  const Text(
                    'Quick Demo Access (No Firebase Needed)',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _demoLogin(
                            context,
                            ref,
                            'shadow@tournamentnepal.com',
                            'Demo@123',
                          ),
                          icon: const Icon(LucideIcons.gamepad2, size: 16, color: AppColors.gold),
                          label: const Text('Demo Player'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _demoLogin(
                            context,
                            ref,
                            'admin@tournamentnepal.com',
                            'Admin@123',
                          ),
                          icon: const Icon(LucideIcons.shield, size: 16, color: AppColors.neonRed),
                          label: const Text('Demo Admin'),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeaturePill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background.withOpacity(0.55),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.gold),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}
