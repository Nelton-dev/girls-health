import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';

import '../features/calendar/calendar_page.dart';
import '../features/diary/diary_page.dart';
import '../features/home/home_page.dart';
import '../features/learn/article_detail_page.dart';
import '../features/learn/learn_page.dart';
import '../features/profile/profile_page.dart';
import '../onboarding/onboarding_logic.dart';
import '../onboarding/onboarding_screen.dart';
import '../shell/app_shell.dart';
import 'navigator.dart';

Future<bool> _onboardingCompleted() async {
  final prefs = await SharedPreferences.getInstance();
  final completed = prefs.getBool(ProfileKeys.onboardingCompleted) ?? false;
  final hasName = prefs.getString(ProfileKeys.displayName)?.isNotEmpty ?? false;
  final hasYear = prefs.getInt(ProfileKeys.birthYear) != null;
  final result = completed && hasName && hasYear;
  return result;
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) async {
      final completed = await _onboardingCompleted();
      final onOnboarding = state.matchedLocation == '/onboarding';
      final onSplash = state.matchedLocation == '/splash';

      if (!completed && !onOnboarding) {
        return '/onboarding';
      }
      if (completed && (onOnboarding || onSplash)) {
        return '/inicio';
      }
      return null;
    },
    routes: [
      // Splash — rota inicial para permitir redirect de onboarding antes do shell.
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SizedBox.shrink()),
      ),
      // Página cheia (fora do shell) — detalhe de artigo com voltar.
      GoRoute(
        path: '/aprender/artigo/:id',
        builder: (context, state) =>
            ArticleDetailPage(articleId: state.pathParameters['id']!),
      ),
      // Onboarding — primeira utilização (nome + idade).
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: OnboardingScreen()),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/inicio',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomePage()),
          ),
          GoRoute(
            path: '/calendario',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CalendarPage()),
          ),
          GoRoute(
            path: '/diario',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DiaryPage()),
          ),
          GoRoute(
            path: '/aprender',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: LearnPage()),
          ),
          GoRoute(
            path: '/perfil',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfilePage()),
          ),
        ],
      ),
    ],
  );
});
