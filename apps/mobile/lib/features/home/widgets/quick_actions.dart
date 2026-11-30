import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  static const _actions = [
    (
      title: 'Registar fluxo',
      subtitle: 'Primeiro dia',
      icon: Icons.water_drop_rounded,
      bg: GColors.actionPink,
      fg: GColors.primaryStrong,
    ),
    (
      title: 'Sintomas',
      subtitle: 'Cólicas & energia',
      icon: Icons.favorite_outline_rounded,
      bg: GColors.actionLavender,
      fg: GColors.secondaryStrong,
    ),
    (
      title: 'Meu calendário',
      subtitle: 'Ver fases',
      icon: Icons.event_note_rounded,
      bg: GColors.actionMint,
      fg: GColors.tertiaryStrong,
    ),
    (
      title: 'Diário íntimo',
      subtitle: 'Notas do dia',
      icon: Icons.auto_stories_rounded,
      bg: GColors.actionAmber,
      fg: Color(0xFFB45309),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Text(
              'Ações Rápidas',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: GColors.ink,
              ),
            ),
            Spacer(),
            Text(
              'Facilidades',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: GColors.primaryStrong,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            for (final a in _actions)
              _ActionCard(
                title: a.title,
                subtitle: a.subtitle,
                icon: a.icon,
                bg: a.bg,
                fg: a.fg,
              ),
          ],
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.bg,
    required this.fg,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: GColors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 19, color: fg),
              ),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: GColors.ink,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11,
                  color: GColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
