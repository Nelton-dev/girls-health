import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../cycle/cycle_logic.dart';
import '../../../data/providers.dart';

/// Cartão "O teu ciclo" com dial radial — dados REAIS dos registos locais.
/// Sem registos → convite a registar (nunca inventa previsões).
/// PREVISÕES SÃO ESTIMATIVAS — ver ADR-008 (não é diagnóstico, não é contracepção).
class CycleCard extends ConsumerStatefulWidget {
  const CycleCard({super.key});

  @override
  ConsumerState<CycleCard> createState() => _CycleCardState();
}

class _CycleCardState extends ConsumerState<CycleCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cycleStateProvider);
    final flags = ref.watch(warningFlagsProvider);
    final irregular = flags.any((f) => f.contains('irregulares'));
    final day = state.dayOfCycle ?? 0;
    final total = state.cycleLength;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: GColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: whisperShadow,
      ),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFD9E1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.calendar_today_rounded,
                    size: 14, color: GColors.primaryStrong),
              ),
              const SizedBox(width: 8),
              const Text(
                'O teu ciclo',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: GColors.ink,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: GColors.primaryStrong,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  !state.hasData
                      ? 'Sem registos'
                      // Atraso nunca é escondido (ADR-008) — sinalizado.
                      : state.isOverdue
                          ? 'Prevista há ${state.daysLate} dias'
                          : 'Em ${state.daysUntilNextPeriod} dias',
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Dial radial animado
          SizedBox(
            width: 190,
            height: 190,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final progress =
                    state.hasData ? _c.value * (day / total) : 0.0;
                return CustomPaint(
                  painter: _CyclePainter(progress),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          !state.hasData
                              ? 'Ainda sem registos'
                              : irregular
                                  ? 'Ciclo com variação'
                                  : 'Ciclo regular',
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: GColors.inkMuted,
                          ),
                        ),
                        Text(
                          state.hasData ? 'Dia $day' : '—',
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: GColors.primaryStrong,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          state.hasData ? phaseLabel(state.phase) : 'Regista a menstruação',
                          style: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: GColors.secondaryStrong,
                          ),
                        ),
                        Text(
                          state.hasData ? 'de $total dias' : 'para começar',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12,
                            color: GColors.inkMuted.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Sub-métricas
          Row(
            children: [
              Expanded(
                child: _Metric(
                  label: 'Janela Fértil (estimada)',
                  icon: Icons.water_drop_rounded,
                  iconColor: GColors.secondaryStrong,
                  value: state.hasData && state.fertileStart != null
                      ? '${state.fertileStart!.day}–${state.fertileEnd!.day}/${state.fertileEnd!.month}'
                      : '—',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Metric(
                  label: 'Duração Média',
                  icon: Icons.timelapse_rounded,
                  iconColor: GColors.secondaryStrong,
                  value: '$total dias',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Avisos de orientação (sinais → profissional, nunca
          // diagnóstico — ADR-008).
          if (flags.isNotEmpty) ...[
            _WarningsBanner(flags: flags),
            const SizedBox(height: 12),
          ],

          // Disclaimer obrigatório (ADR-008)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded,
                  size: 15, color: GColors.inkMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'As previsões são estimativas baseadas nos teus registos. '
                  'Não são diagnóstico nem método contraceptivo.',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11,
                    height: 1.4,
                    color: GColors.inkMuted.withValues(alpha: 0.95),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Banda âmbar com o(s) aviso(s) de orientação dos registos.
class _WarningsBanner extends StatelessWidget {
  const _WarningsBanner({required this.flags});

  final List<String> flags;

  @override
  Widget build(BuildContext context) {
    final first = flags.first;
    final extra = flags.length - 1;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GColors.actionAmber,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GColors.accentStrong.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.health_and_safety_outlined,
                  size: 16, color: Color(0xFFB45309)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  first,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: GColors.ink,
                  ),
                ),
              ),
            ],
          ),
          if (extra > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 24),
              child: Text(
                '+$extra aviso(s) — falha com um profissional de saúde.',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11,
                  color: GColors.inkMuted.withValues(alpha: 0.95),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    this.icon,
    this.iconColor,
    this.value = 'Baixa',
  });

  final String label;
  final IconData? icon;
  final Color? iconColor;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF0FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11,
              color: GColors.inkMuted,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (icon != null)
                Icon(icon, size: 13, color: iconColor)
              else
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: GColors.tertiary,
                    shape: BoxShape.circle,
                  ),
                ),
              const SizedBox(width: 6),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: GColors.ink,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CyclePainter extends CustomPainter {
  const _CyclePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Fundo
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..color = const Color(0xFFF7E9FF),
    );

    // Progresso (rosa)
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..shader = const SweepGradient(
          colors: [GColors.primary, GColors.primaryStrong, GColors.secondary],
          transform: GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );

    // Marcador do dia
    final angle = -math.pi / 2 + math.pi * 2 * progress;
    final marker = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );
    canvas.drawCircle(marker, 7, Paint()..color = Colors.white);
    canvas.drawCircle(marker, 5, Paint()..color = GColors.primaryStrong);
  }

  @override
  bool shouldRepaint(_CyclePainter old) => old.progress != progress;
}
