import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/calendar/calendar_page.dart';
import '../features/diary/diary_page.dart';
import '../features/home/home_page.dart';
import '../features/learn/article_detail_page.dart';
import '../features/learn/learn_page.dart';
import '../features/profile/profile_page.dart';
import '../shell/app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/inicio',
    routes: [
      // Página cheia (fora do shell) — detalhe de artigo com voltar.
      GoRoute(
        path: '/aprender/artigo/:id',
        builder: (context, state) =>
            ArticleDetailPage(articleId: state.pathParameters['id']!),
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
