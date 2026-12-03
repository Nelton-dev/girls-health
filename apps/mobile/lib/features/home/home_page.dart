import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/brand_mark.dart';
import '../../app/theme.dart';
import '../../cycle/cycle_logic.dart';
import '../../data/providers.dart';
import '../../onboarding/onboarding_logic.dart';
import '../../onboarding/profile_provider.dart';
import '../../shell/app_shell.dart';
import 'widgets/cycle_card.dart';
import 'widgets/quick_actions.dart';
import 'widgets/mood_chips.dart';
import 'widgets/hydration_card.dart';
import 'widgets/tip_card.dart';
import 'widgets/article_list.dart';

/// Estado de UI do ecrã Início (humor/hidratação rápidos).
/// Ciclo/datas vêm de `data/providers.dart` (SQLite local).
final moodProvider = StateProvider<String?>((ref) => 'Radiante');
final glassesProvider = StateProvider<int>((ref) => 5);

/// `true` quando o estado de humor/hidratação de hoje já foi restaurado
/// da BD (evita que o stream reescreva escolhas do utilizador).
final moodRestoredProvider = StateProvider<bool>((ref) => false);

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Restaura humor/hidratação de hoje a partir da BD local (apenas 1x).
    ref.listen(todayMoodProvider, (prev, next) {
      final mood = next.valueOrNull;
      if (mood == null || ref.read(moodRestoredProvider)) return;
      ref.read(moodRestoredProvider.notifier).state = true;
      const labels = ['Com cólicas', 'Cansada', 'Sensível', 'Tranquila', 'Radiante'];
      ref.read(moodProvider.notifier).state = labels[mood.score];
      ref.read(glassesProvider.notifier).state = mood.glassesOfWater;
    });

    return Column(
      children: [
        const HomeHeader(title: 'Início'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              _Greeting(),
              const SizedBox(height: 20),
              const _WelcomeCard(),
              const SizedBox(height: 20),
              const CycleCard(),
              const SizedBox(height: 20),
              const QuickActions(),
              const SizedBox(height: 20),
              const MoodChips(),
              const SizedBox(height: 12),
              const HydrationCard(),
              const SizedBox(height: 12),
              const TipCard(),
              const SizedBox(height: 20),
              const ArticleList(),
              const SizedBox(height: 16),
              const _FooterBanner(),
            ],
          ),
        ),
      ],
    );
  }
}

class _Greeting extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cycleStateProvider);
    final phaseText =
        state.hasData ? phaseLabel(state.phase) : 'A tua saúde em dia';
    final name = ref.watch(displayNameProvider).valueOrNull ?? '';
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    greetingFor(name),
                    style: const TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: GColors.ink,
                    ),
                  ),
                  const BrandMark(size: 20),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Que bom ter-te por aqui.',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14,
                  color: GColors.inkMuted.withValues(alpha: 0.95),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFFFD9E1),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _PulsingDot(),
              const SizedBox(width: 6),
              Text(
                phaseText,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF3F001B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PulsingDot extends StatefulWidget {
  const _PulsingDot();

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
    lowerBound: 0.4,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _c,
      child: Container(
        width: 6,
        height: 6,
        decoration: const BoxDecoration(
          color: GColors.primaryStrong,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFFFBF0FF), Color(0xFFF7E9FF), Color(0xFFF3E2FE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: whisperShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: GColors.surface,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Momento de Carinho',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: GColors.primaryStrong,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Cuida de ti, todos os dias.',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: GColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Conhecer o teu corpo é o primeiro passo para cuidar da tua saúde e liberdade.',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    height: 1.5,
                    color: GColors.inkMuted.withValues(alpha: 0.95),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: GColors.surface.withValues(alpha: 0.85),
              shape: BoxShape.circle,
              boxShadow: whisperShadow,
            ),
            child: const Icon(Icons.water_drop_rounded,
                color: GColors.primary, size: 34),
          ),
        ],
      ),
    );
  }
}

class _FooterBanner extends StatelessWidget {
  const _FooterBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7E9FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(Icons.volunteer_activism_rounded,
              size: 16, color: GColors.primaryStrong),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Girls Health Moçambique • Versão de demonstração para impacto social',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: GColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
