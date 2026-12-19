import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/tournament.dart';
import '../screens/admin/admin_contests_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_payments_screen.dart';
import '../screens/admin/admin_results_screen.dart';
import '../screens/admin/admin_tournaments_screen.dart';
import '../screens/admin/admin_users_announcements_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/auth/welcome_screen.dart';
import '../screens/contests/contest_management_screen.dart';
import '../screens/contests/contest_preview_screen.dart';
import '../screens/contests/create_contest_hub_screen.dart';
import '../screens/contests/create_cs_screen.dart';
import '../screens/contests/create_lone_wolf_screen.dart';
import '../screens/contests/my_contests_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/matches/live_matches_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/settings_screen.dart';
import '../screens/profile/support_screen.dart';
import '../screens/profile/team_management_screen.dart';
import '../screens/tournaments/modes_screen.dart';
import '../screens/tournaments/tournament_detail_screen.dart';
import '../screens/tournaments/tournament_list_screen.dart';
import '../screens/tournaments/tournament_register_screen.dart';
import '../screens/wallet/deposit_screen.dart';
import '../screens/wallet/wallet_screen.dart';
import '../screens/wallet/withdrawal_screen.dart';
import '../widgets/main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordScreen(),
      ),

      // 5-tab Bottom Navigation Shell
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          final loc = state.uri.path;
          var idx = 0;
          if (loc.startsWith('/contests')) {
            idx = 1;
          } else if (loc.startsWith('/create')) {
            idx = 2;
          } else if (loc.startsWith('/wallet')) {
            idx = 3;
          } else if (loc.startsWith('/profile')) {
            idx = 4;
          }
          return MainShell(currentIndex: idx, child: child);
        },
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/contests', builder: (_, __) => const MyContestsScreen()),
          GoRoute(path: '/create', builder: (_, __) => const CreateContestHubScreen()),
          GoRoute(path: '/wallet', builder: (_, __) => const WalletScreen()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        ],
      ),

      // Tournaments & Modes
      GoRoute(path: '/modes', builder: (_, __) => const ModesScreen()),
      GoRoute(
        path: '/tournaments',
        builder: (_, state) => TournamentListScreen(
          initialMode: state.uri.queryParameters['mode'],
          initialSubMode: state.uri.queryParameters['sub'],
        ),
      ),
      GoRoute(
        path: '/tournament/:id',
        builder: (_, state) =>
            TournamentDetailScreen(tournamentId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/tournament/:id/register',
        builder: (_, state) =>
            TournamentRegisterScreen(tournamentId: state.pathParameters['id']!),
      ),

      // Contest Creation & Management
      GoRoute(
        path: '/create/lone-wolf',
        builder: (_, __) => const CreateLoneWolfScreen(),
      ),
      GoRoute(
        path: '/create/clash-squad',
        builder: (_, __) => const CreateCsScreen(),
      ),
      GoRoute(
        path: '/create/preview',
        builder: (_, state) =>
            ContestPreviewScreen(draft: state.extra! as Tournament),
      ),
      GoRoute(
        path: '/contest-manage/:id',
        builder: (_, state) =>
            ContestManagementScreen(tournamentId: state.pathParameters['id']!),
      ),

      // Matches, Notifications, Wallet Subpages, Profile Subpages
      GoRoute(path: '/live-matches', builder: (_, __) => const LiveMatchesScreen()),
      GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
      GoRoute(path: '/wallet/deposit', builder: (_, __) => const DepositScreen()),
      GoRoute(path: '/wallet/withdraw', builder: (_, __) => const WithdrawalScreen()),
      GoRoute(path: '/profile/edit', builder: (_, __) => const EditProfileScreen()),
      GoRoute(path: '/profile/teams', builder: (_, __) => const TeamManagementScreen()),
      GoRoute(path: '/profile/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(path: '/profile/support', builder: (_, __) => const SupportScreen()),

      // Admin Dashboard & Subpages
      GoRoute(path: '/admin', builder: (_, __) => const AdminDashboardScreen()),
      GoRoute(
        path: '/admin/tournaments',
        builder: (_, __) => const AdminTournamentsScreen(),
      ),
      GoRoute(
        path: '/admin/payments',
        builder: (_, __) => const AdminPaymentsScreen(),
      ),
      GoRoute(
        path: '/admin/contests',
        builder: (_, __) => const AdminContestsScreen(),
      ),
      GoRoute(
        path: '/admin/results',
        builder: (_, __) => const AdminResultsScreen(),
      ),
      GoRoute(
        path: '/admin/users-announcements',
        builder: (_, __) => const AdminUsersAnnouncementsScreen(),
      ),
    ],
  );
});
