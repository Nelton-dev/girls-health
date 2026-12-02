import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import 'record_period_sheet.dart';

class QuickActions extends ConsumerWidget {
  const QuickActions({super.key});

  static const _actions = [
    (
      key: 'record',
      title: 'Registar fluxo',
      subtitle: 'Primeiro dia',
      icon: Icons.water_drop_rounded,
      bg: GColors.actionPink,
      fg: GColors.primaryStrong,
    ),
    (
      key: 'symptoms',
      title: 'Sintomas',
      subtitle: 'Cólicas & energia',
      icon: Icons.favorite_outline_rounded,
      bg: GColors.actionLavender,
      fg: GColors.secondaryStrong,
    ),
    (
      key: 'calendar',
      title: 'Meu calendário',
      subtitle: 'Ver fases',
      icon: Icons.event_note_rounded,
      bg: GColors.actionMint,
      fg: GColors.tertiaryStrong,
    ),
    (
      key: 'diary',
      title: 'Diário íntimo',
      subtitle: 'Notas do dia',
      icon: Icons.auto_stories_rounded,
      bg: GColors.actionAmber,
      fg: Color(0xFFB45309),
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                onTap: switch (a.key) {
                  'record' => () => _recordFlow(context, ref),
                  'calendar' => () => context.go('/calendario'),
                  _ => () => context.go('/diario'),
                },
              ),
          ],
        ),
      ],
    );
  }

  /// Abre o fluxo de registo (data + duração) — local, ADR-003.
  Future<void> _recordFlow(BuildContext context, WidgetRef ref) async {
    final saved = await showRecordPeriodSheet(context);
    if (!saved || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(
            'Registado! As previsões são estimativas — vê o calendário.',
            style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 13),
          ),
          backgroundColor: GColors.secondaryStrong,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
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
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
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
