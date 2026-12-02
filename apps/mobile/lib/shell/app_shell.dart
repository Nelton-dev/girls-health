import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../app/theme.dart';

/// Shell com bottom nav de 5 tabs (Início, Diário, Calendário, Aprender, Perfil).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  static const _tabs = [
    (path: '/inicio', label: 'Início', icon: Icons.home_rounded),
    (path: '/diario', label: 'Diário', icon: Icons.auto_stories_rounded),
    (path: '/calendario', label: 'Calendário', icon: Icons.calendar_month_rounded),
    (path: '/aprender', label: 'Aprender', icon: Icons.school_rounded),
    (path: '/perfil', label: 'Perfil', icon: Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final index = _tabs.indexWhere((t) => location.startsWith(t.path));

    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index < 0 ? 0 : index,
        onTap: (i) => context.go(_tabs[i].path),
        items: [
          for (final t in _tabs)
            BottomNavigationBarItem(
              icon: Icon(t.icon),
              label: t.label,
            ),
        ],
        selectedLabelStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
        unselectedLabelStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w500,
          fontSize: 11,
        ),
      ),
    );
  }
}

/// Header fixo do dashboard (logo + notificações + perfil).
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: GColors.canvas.withValues(alpha: 0.92),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 20,
        right: 20,
        bottom: 12,
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: GColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Text('💗', style: TextStyle(fontSize: 16)),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Girls Health',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: GColors.primaryStrong,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: GColors.ink,
                ),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded,
                color: GColors.ink, size: 24),
            tooltip: 'Notificações',
          ),
          CircleAvatar(
            radius: 15,
            backgroundColor: GColors.secondary,
            child: const Icon(Icons.person_rounded, size: 16, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
