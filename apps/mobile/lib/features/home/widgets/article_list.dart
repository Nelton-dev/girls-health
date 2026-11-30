import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';

class ArticleList extends StatelessWidget {
  const ArticleList({super.key});

  static const _articles = [
    (
      title: 'Conhece o teu ciclo menstrual',
      category: 'Biologia & Corpo',
      minutes: 3,
      icon: Icons.biotech_rounded,
      color: GColors.secondary,
    ),
    (
      title: 'Alimentação e saúde no período',
      category: 'Nutrição',
      minutes: 4,
      icon: Icons.restaurant_rounded,
      color: GColors.tertiary,
    ),
    (
      title: 'Higiene menstrual segura',
      category: 'Cuidado Pessoal',
      minutes: 5,
      icon: Icons.clean_hands_rounded,
      color: GColors.primary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aprende sobre ti',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: GColors.ink,
                    ),
                  ),
                  Text(
                    'Informações educativas revistas por especialistas',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11,
                      color: GColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'Ver todas →',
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
        for (final a in _articles) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: GColors.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: whisperShadow,
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: a.color.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(a.icon, color: GColors.ink, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: GColors.surfaceSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              a.category,
                              style: const TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: GColors.secondaryStrong,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${a.minutes} min',
                            style: const TextStyle(
                              fontFamily: 'PlusJakartaSans',
                              fontSize: 10,
                              color: GColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        a.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: GColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
