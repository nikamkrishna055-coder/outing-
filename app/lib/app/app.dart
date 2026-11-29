import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/localization/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../features/home/presentation/app_shell.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/onboarding/presentation/onboarding_screens.dart';
import '../features/auth/presentation/auth_screens.dart';
import '../features/groups/presentation/group_screens.dart';
import '../features/events/presentation/event_creation.dart';
import '../features/events/presentation/event_hub.dart';
import '../features/availability/presentation/availability_screen.dart';
import '../features/constraints/presentation/constraints_screen.dart';
import '../features/budget/presentation/budget_screen.dart';
import '../features/ideas/presentation/idea_screens.dart';
import '../features/voting/presentation/voting_screen.dart';
import '../features/recommendation/presentation/recommendation_screens.dart';
import '../features/whatif/presentation/what_if_screen.dart';
import '../features/chat_import/presentation/import_screens.dart';
import '../features/plan/presentation/plan_screens.dart';
import '../features/payments/presentation/payments_screen.dart';
import '../features/notifications/presentation/activity_screen.dart';
import '../features/profile/presentation/profile_screens.dart';
import '../shared/providers/app_providers.dart';

class AgreeGoApp extends ConsumerStatefulWidget {
  const AgreeGoApp({super.key});

  @override
  ConsumerState<AgreeGoApp> createState() => _AgreeGoAppState();
}

class _AgreeGoAppState extends ConsumerState<AgreeGoApp> {
  late final GoRouter _router = GoRouter(
    initialLocation: ref.read(authRepositoryProvider).authenticated
        ? '/home'
        : '/onboarding',
    redirect: (_, state) {
      final path = state.uri.path;
      final publicRoute =
          path == '/splash' || path == '/onboarding' || path == '/auth/email';
      if (!ref.read(authRepositoryProvider).authenticated && !publicRoute) {
        ref.read(sessionProvider).pendingDestination = state.uri.toString();
        return '/auth/email';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/auth/email', builder: (_, _) => const EmailAuthScreen()),
      GoRoute(
        path: '/auth/profile-setup',
        builder: (_, _) => const ProfileSetupScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/groups', builder: (_, _) => const GroupsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notifications',
                builder: (_, _) => const ActivityScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/account',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/account/edit',
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(path: '/events', builder: (_, _) => const EventsListScreen()),
      GoRoute(
        path: '/groups/create',
        builder: (_, _) => const CreateGroupScreen(),
      ),
      GoRoute(path: '/groups/scan', builder: (_, _) => const ScannerScreen()),
      GoRoute(
        path: '/groups/join/:code',
        builder: (_, state) =>
            JoinGroupScreen(code: state.pathParameters['code']!),
      ),
      GoRoute(
        path: '/groups/:id/invite',
        builder: (_, state) =>
            InviteScreen(groupId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/groups/:id/members',
        builder: (_, state) =>
            MembersScreen(groupId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/groups/:id',
        builder: (_, state) =>
            GroupDetailScreen(groupId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/create',
        builder: (_, state) =>
            CreateEventScreen(groupId: state.uri.queryParameters['groupId']),
      ),
      GoRoute(
        path: '/events/quick-plan',
        builder: (_, _) => const QuickPlanScreen(),
      ),
      GoRoute(
        path: '/events/:id',
        builder: (_, state) =>
            EventHubScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/availability',
        builder: (_, state) =>
            AvailabilityScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/constraints',
        builder: (_, state) =>
            ConstraintsScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/budget',
        builder: (_, state) =>
            BudgetScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/ideas',
        builder: (_, state) =>
            IdeasScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/ideas/add',
        builder: (_, state) =>
            AddIdeaScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/vote',
        builder: (_, state) =>
            VotingScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/recommendation',
        builder: (_, state) =>
            RecommendationScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/recommendation/why',
        builder: (_, state) =>
            WhyPlanScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/compromise',
        builder: (_, state) =>
            CompromiseScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/what-if',
        builder: (_, state) =>
            WhatIfScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/import',
        builder: (_, state) =>
            ImportScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/import/:jobId',
        builder: (_, state) => ImportReviewScreen(
          eventId: state.pathParameters['id']!,
          jobId: state.pathParameters['jobId']!,
        ),
      ),
      GoRoute(
        path: '/events/:id/lock',
        builder: (_, state) =>
            LockPlanScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/plan',
        builder: (_, state) =>
            FinalPlanScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/payments',
        builder: (_, state) =>
            PaymentsScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/share',
        builder: (_, state) =>
            SharePlanScreen(eventId: state.pathParameters['id']!),
      ),
    ],
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text(context.l10n.t('noRoute')))),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'AgreeGo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      darkTheme: AppTheme.build(dark: true),
      themeMode: ref.watch(themeModeProvider),
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }
}
