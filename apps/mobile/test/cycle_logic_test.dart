import 'package:flutter_test/flutter_test.dart';
import 'package:girls_health_mobile/cycle/cycle_logic.dart';

void main() {
  group('computeCycleState', () {
    final today = DateTime(2026, 12, 1);

    test('sem registos → unknown, sem previsões (não inventa)', () {
      final s = computeCycleState(today: today);
      expect(s.hasData, isFalse);
      expect(s.phase, CyclePhase.unknown);
      expect(s.dayOfCycle, isNull);
      expect(s.nextPeriodStart, isNull);
      expect(s.isPrediction, isFalse);
    });

    test('dia 23 de 28 → lútea, próxima menstruação em 6 dias', () {
      // dia 1 = start; 22 dias decorridos → dia 23.
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today.subtract(const Duration(days: 22)),
      );
      expect(s.dayOfCycle, 23);
      expect(s.phase, CyclePhase.luteal);
      // Próximo ciclo começa em anchor+28 = today+6.
      expect(s.daysUntilNextPeriod, 6);
      expect(s.isPrediction, isTrue);
    });

    test('dia 1 → fase menstrual', () {
      final s = computeCycleState(today: today, lastPeriodStart: today);
      expect(s.dayOfCycle, 1);
      expect(s.phase, CyclePhase.menstrual);
    });

    test('janela fértil: ovulação = ciclo-14, fertileStart = ovul-4', () {
      final anchor = today.subtract(const Duration(days: 10)); // dia 11
      final s = computeCycleState(today: today, lastPeriodStart: anchor);
      expect(s.fertileStart, anchor.add(const Duration(days: 10))); // ovul dia 15 → -4
      expect(s.fertileEnd, anchor.add(const Duration(days: 14)));
      expect(s.dayOfCycle, 11);
      // dia 11 está na janela fértil (10-14) → rotulado ovulatório.
      expect(s.phase, CyclePhase.ovulatory);
    });

    test('ancoragem: registos antigos rolam para o ciclo atual', () {
      // Último registo há 50 dias (2 ciclos passaram) → ancora no +28.
      final start = today.subtract(const Duration(days: 50));
      final s = computeCycleState(today: today, lastPeriodStart: start);
      expect(s.dayOfCycle, 23); // 50 - 28 = 22 dias → dia 23
      expect(s.lastPeriodStart, start.add(const Duration(days: 28)));
    });

    test('clamping: ciclo 15 dias é limitado ao mínimo saudável (21)', () {
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today,
        cycleLength: 15,
      );
      expect(s.cycleLength, kMinHealthyCycle);
    });

    test('clamping: duração da menstruação 20 dias → 8', () {
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today,
        periodLength: 20,
      );
      expect(s.periodLength, 8);
    });
  });

  group('phaseForDay', () {
    test('dias 1-5 menstruação', () {
      for (var d = 1; d <= 5; d++) {
        expect(phaseForDay(d), CyclePhase.menstrual, reason: 'dia $d');
      }
    });

    test('dia 6-9 folicular (antes da janela fértil)', () {
      for (var d = 6; d <= 9; d++) {
        expect(phaseForDay(d), CyclePhase.follicular, reason: 'dia $d');
      }
    });

    test('dia 10-14 ovulatório (janela fértil; ovulação dia 14 em ciclo 28)', () {
      for (var d = 10; d <= 14; d++) {
        expect(phaseForDay(d), CyclePhase.ovulatory, reason: 'dia $d');
      }
    });

    test('dia 15+ lútea', () {
      for (var d = 15; d <= 28; d++) {
        expect(phaseForDay(d), CyclePhase.luteal, reason: 'dia $d');
      }
    });

    test('dia 0 ou negativo → unknown', () {
      expect(phaseForDay(0), CyclePhase.unknown);
      expect(phaseForDay(-3), CyclePhase.unknown);
    });
  });

  group('averageCycleLength', () {
    test('menos de 2 válidos → fallback', () {
      expect(averageCycleLength([]), 28);
      expect(averageCycleLength([40]), 28); // inválido
    });

    test('média dos últimos 6 válidos', () {
      expect(averageCycleLength([28, 30]), 29);
      expect(averageCycleLength([27, 28, 29]), 28);
    });

    test('ignora outliers fora de 21-35', () {
      expect(averageCycleLength([10, 28, 30, 90]), 29);
    });

    test('limitado a 6 ciclos recentes', () {
      // 10 registos antigos de 21 e 6 recentes de 35 → usa só os recentes.
      final data = [...List.filled(10, 21), ...List.filled(6, 35)];
      expect(averageCycleLength(data), 35);
    });
  });

  group('warningFlags (ADR-008)', () {
    final today = DateTime(2026, 12, 1);

    test('atraso > 35 dias → encaminhamento', () {
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today.subtract(const Duration(days: 40)),
      );
      // 40 dias → ancoragem rola; verificar flags com estado direto:
      final flags = warningFlags(
        state: CycleState(
          today: today,
          cycleLength: 28,
          periodLength: 5,
          dayOfCycle: 40,
          lastPeriodStart: today.subtract(const Duration(days: 39)),
        ),
      );
      expect(flags, isNotEmpty);
      expect(s.hasData, isTrue);
    });

    test('sangramento > 7 dias → encaminhamento', () {
      final s = computeCycleState(today: today, lastPeriodStart: today);
      final flags = warningFlags(state: s, heavyBleedingDays: 9);
      expect(flags.length, 1);
      expect(flags.first, contains('7 dias'));
    });

    test('dor intensa → encaminhamento', () {
      final s = computeCycleState(today: today, lastPeriodStart: today);
      expect(warningFlags(state: s, severePain: true), isNotEmpty);
    });

    test('estado normal → sem flags', () {
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today.subtract(const Duration(days: 10)),
      );
      expect(warningFlags(state: s), isEmpty);
    });
  });
}
