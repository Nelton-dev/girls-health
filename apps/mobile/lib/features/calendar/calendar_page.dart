import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../shell/app_shell.dart';

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    _month = DateTime(DateTime.now().year, DateTime.now().month);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = (first.weekday - 1) % 7; // Seg=0 ... Dom=6

    // Dados REAIS dos registos locais — sem registos não há destaques
    // (nunca inventa previsões, ADR-008).
    final state = ref.watch(cycleStateProvider);
    final periodStart = state.lastPeriodStart;
    final fertileStart = state.fertileStart;
    final fertileEnd = state.fertileEnd;

    return Column(
      children: [
        const HomeHeader(title: 'Calendário'),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => setState(() => _month = DateTime(
                        _month.year, _month.month - 1)),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Text(
                      DateFormat('MMMM yyyy', 'pt_BR').format(_month),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: GColors.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _month = DateTime(
                        _month.year, _month.month + 1)),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: GColors.surface,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: whisperShadow,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        for (final d in const [
                          'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'
                        ])
                          Expanded(
                            child: Center(
                              child: Text(
                                d,
                                style: const TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: GColors.inkMuted,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (var week = 0; week < 6; week++)
                      Row(
                        children: [
                          for (var day = 0; day < 7; day++)
                            Expanded(
                              child: Builder(builder: (context) {
                                final n = week * 7 + day - leading + 1;
                                if (n < 1 || n > daysInMonth) {
                                  return const SizedBox(height: 44);
                                }
                                final date =
                                    DateTime(_month.year, _month.month, n);
                                // Menstruação registada + próxima prevista
                                // (estimada) + janela fértil estimada.
                                final isPeriod = periodStart != null &&
                                    ((!date.isBefore(periodStart) &&
                                            date.isBefore(periodStart.add(
                                                Duration(days: state.periodLength)))) ||
                                        (!date.isBefore(
                                                periodStart.add(Duration(
                                                    days: state.cycleLength))) &&
                                            date.isBefore(periodStart.add(Duration(
                                                days: state.cycleLength +
                                                    state.periodLength)))));
                                final isFertile = fertileStart != null &&
                                    fertileEnd != null &&
                                    !date.isBefore(fertileStart) &&
                                    !date.isAfter(fertileEnd);
                                final isToday = date.year == now.year &&
                                    date.month == now.month &&
                                    date.day == now.day;

                                Color? bg;
                                if (isPeriod) {
                                  bg = GColors.primary;
                                } else if (isFertile) {
                                  bg = GColors.secondary.withValues(alpha: 0.35);
                                }

                                return Container(
                                  height: 44,
                                  margin: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    shape: BoxShape.circle,
                                    border: isToday
                                        ? Border.all(
                                            color: GColors.primaryStrong,
                                            width: 2)
                                        : null,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$n',
                                    style: TextStyle(
                                      fontFamily: 'PlusJakartaSans',
                                      fontSize: 13,
                                      fontWeight: isToday || isPeriod
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isPeriod
                                          ? Colors.white
                                          : GColors.ink,
                                    ),
                                  ),
                                );
                              }),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Legenda + disclaimer (ADR-008)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: GColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        _Legend(color: GColors.primary, label: 'Menstruação (prevista)'),
                        SizedBox(width: 12),
                        _Legend(
                            color: GColors.secondary, label: 'Janela fértil estimada'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Estimativas baseadas nos teus registos — não são diagnóstico '
                      'nem método contraceptivo. Consulta um profissional de saúde '
                      'para aconselhamento.',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11,
                        height: 1.4,
                        color: GColors.inkMuted.withValues(alpha: 0.95),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: GColors.ink,
          ),
        ),
      ],
    );
  }
}
