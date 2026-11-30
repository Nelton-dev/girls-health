import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';

class TipCard extends StatelessWidget {
  const TipCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF0FF),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFFFFD9E1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.spa_rounded,
                size: 17, color: GColors.primaryStrong),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dica de Bem-Estar',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: GColors.primaryStrong,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Chá de camomila morno e compressas térmicas relaxam as fibras '
                  'musculares do útero e atenuam as tensões pélvicas.',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    height: 1.45,
                    color: GColors.ink.withValues(alpha: 0.92),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
