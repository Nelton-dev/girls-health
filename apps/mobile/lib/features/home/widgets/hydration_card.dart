import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../data/providers.dart';
import '../home_page.dart';
import 'mood_chips.dart';

class HydrationCard extends ConsumerWidget {
  const HydrationCard({super.key});

  static const _max = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glasses = ref.watch(glassesProvider);
    final pct = glasses / _max;
    final done = glasses >= _max;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: GColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: whisperShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: Color(0xFFD9F7F1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.local_drink_rounded,
                    size: 16, color: GColors.tertiaryStrong),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hidratação',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: GColors.ink,
                      ),
                    ),
                    Text(
                      '$glasses de $_max copos consumidos (${(glasses * 0.25).toStringAsFixed(1)}L)',
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11,
                        color: GColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: done
                    ? null
                    : () {
                        final next = ref.read(glassesProvider) + 1;
                        ref.read(glassesProvider.notifier).state = next;
                        // O utilizador passa a deter o estado local.
                        ref.read(moodRestoredProvider.notifier).state = true;
                        // Persiste na BD local.
                        ref.read(saveMoodProvider)(
                          MoodChips.scoreOf(ref.read(moodProvider)),
                          next,
                        );
                      },
                style: FilledButton.styleFrom(
                  backgroundColor:
                      done ? GColors.tertiary : GColors.tertiaryStrong,
                  foregroundColor: done ? GColors.ink : Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  textStyle: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(done ? 'Concluído ✨' : '+ Copo'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: pct),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 10,
                backgroundColor: const Color(0xFFEDDDF8),
                valueColor:
                    const AlwaysStoppedAnimation(GColors.tertiaryStrong),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
