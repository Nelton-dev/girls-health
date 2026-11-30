import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../home_page.dart';

class MoodChips extends ConsumerWidget {
  const MoodChips({super.key});

  static const _moods = [
    ('😊', 'Radiante'),
    ('😌', 'Tranquila'),
    ('🥺', 'Sensível'),
    ('😴', 'Cansada'),
    ('😣', 'Com cólicas'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(moodProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Text(
              'Como te sentes hoje?',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: GColors.ink,
              ),
            ),
            Spacer(),
            Text(
              'Hoje',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: GColors.inkMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _moods.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final (emoji, label) = _moods[i];
              final isSelected = selected == label;
              return GestureDetector(
                onTap: () =>
                    ref.read(moodProvider.notifier).state =
                        isSelected ? null : label,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? GColors.secondary
                        : GColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: isSelected ? null : whisperShadow,
                  ),
                  child: Text(
                    '$emoji $label',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color:
                          isSelected ? Colors.white : GColors.ink,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
