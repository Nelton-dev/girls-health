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
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today.subtract(const Duration(days: 22)),
      );
      expect(s.dayOfCycle, 23);
      expect(s.phase, CyclePhase.luteal);
      expect(s.daysUntilNextPeriod, 6);
      expect(s.isPrediction, isTrue);
    });

    test('dia 1 → fase menstrual', () {
      final s = computeCycleState(today: today, lastPeriodStart: today);
      expect(s.dayOfCycle, 1);
      expect(s.phase, CyclePhase.menstrual);
    });

    test('fórmulas: próxima = DUM+ciclo; ovulação = próxima−14', () {
      final dum = DateTime(2026, 11, 26);
      final s = computeCycleState(today: today, lastPeriodStart: dum);
      expect(s.nextPeriodStart, DateTime(2026, 12, 24));
      // Ovulação = 24−14 = 10 dez; janela = ovul−5 … ovul+1 = 5–11 dez.
      expect(s.fertileStart, DateTime(2026, 12, 5));
      expect(s.fertileEnd, DateTime(2026, 12, 11));
    });

    test('atraso NÃO é escondido: âncora não rola', () {
      // Último registo há 40 dias (ciclo 28) → atraso real de 12 dias.
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today.subtract(const Duration(days: 40)),
      );
      expect(s.dayOfCycle, 41);
      expect(s.isOverdue, isTrue);
      expect(s.daysLate, 12);
      expect(s.lastPeriodStart, today.subtract(const Duration(days: 40)));
    });

    test('clamping: ciclo 10 dias é limitado ao mínimo de cálculo (15)', () {
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today,
        cycleLength: 10,
      );
      expect(s.cycleLength, kMinCycleForCalc);
    });

    test('clamping: duração da menstruação 20 dias → 8', () {
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today,
        periodLength: 20,
      );
      expect(s.periodLength, 8);
    });

    test('janela fértil nunca ultrapassa o ciclo (ciclos curtos)', () {
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today.subtract(const Duration(days: 5)),
        cycleLength: 21,
      );
      expect(s.fertileStart!.isBefore(s.fertileEnd!), isTrue);
      expect(s.fertileEnd!.difference(s.fertileStart!).inDays, 6);
    });
  });

  group('projectFutureStarts', () {
    test('primeira projeção é o próximo ciclo a partir de hoje ou depois', () {
      final anchor = DateTime(2026, 12, 1);
      final out = projectFutureStarts(
        anchor,
        28,
        from: DateTime(2026, 12, 1),
        count: 3,
      );
      expect(out, [
        DateTime(2026, 12, 29),
        DateTime(2027, 1, 26),
        DateTime(2027, 2, 23),
      ]);
    });

    test('rola ciclos antigos até a partir de hoje', () {
      final anchor = DateTime(2026, 10, 1); // bem antigo
      final out = projectFutureStarts(
        anchor,
        28,
        from: DateTime(2026, 12, 1),
        count: 2,
      );
      expect(out.first.isBefore(DateTime(2026, 12, 1)), isFalse);
      expect(out[1].difference(out.first).inDays, 28);
    });

    test('ciclo inválido → vazio', () {
      expect(
        projectFutureStarts(DateTime(2026, 12, 1), 0, from: DateTime(2026, 12, 1)),
        isEmpty,
      );
    });
  });

  group('phaseForDay (ciclo 28: ovulação dia 14, fértil 9–15)', () {
    test('dias 1-5 menstruação', () {
      for (var d = 1; d <= 5; d++) {
        expect(phaseForDay(d), CyclePhase.menstrual, reason: 'dia $d');
      }
    });

    test('dia 6-8 folicular', () {
      for (var d = 6; d <= 8; d++) {
        expect(phaseForDay(d), CyclePhase.follicular, reason: 'dia $d');
      }
    });

    test('dia 9-15 janela fértil estimada (não é dia exato de ovulação)', () {
      for (var d = 9; d <= 15; d++) {
        expect(phaseForDay(d), CyclePhase.fertile, reason: 'dia $d');
      }
    });

    test('dia 16+ lútea', () {
      for (var d = 16; d <= 28; d++) {
        expect(phaseForDay(d), CyclePhase.luteal, reason: 'dia $d');
      }
    });

    test('dia 0 ou negativo → unknown', () {
      expect(phaseForDay(0), CyclePhase.unknown);
      expect(phaseForDay(-3), CyclePhase.unknown);
    });
  });

  group('averageCycleLength (média móvel 6, outliers 15-60)', () {
    test('menos de 2 válidos → fallback', () {
      expect(averageCycleLength([]), 28);
      expect(averageCycleLength([70]), 28); // outlier descartado
      expect(averageCycleLength([10]), 28); // outlier descartado
    });

    test('média dos últimos 6 válidos', () {
      expect(averageCycleLength([28, 30]), 29);
      expect(averageCycleLength([27, 28, 29]), 28);
    });

    test('descarta outliers (<15 ou >60 = esquecimento de registo)', () {
      expect(averageCycleLength([90, 28, 30]), 29);
      expect(averageCycleLength([12, 27, 29]), 28);
    });

    test('usa apenas os 6 mais recentes', () {
      final data = [...List.filled(10, 21), ...List.filled(6, 35)];
      expect(averageCycleLength(data), 35);
    });

    test('fallback personalizado (p.ex. conhecimento da utilizadora)', () {
      expect(averageCycleLength([], fallback: 32), 32);
    });
  });

  group('cycleVariation (irregularidade)', () {
    test('<2 ciclos válidos → 0', () {
      expect(cycleVariation([]), 0);
      expect(cycleVariation([28]), 0);
    });

    test('variação entre curto e longo', () {
      expect(cycleVariation([26, 30]), 4);
      expect(cycleVariation([24, 35]), 11); // > 7 → irregular
    });

    test('ignora outliers', () {
      expect(cycleVariation([28, 29, 100]), 1);
    });
  });

  group('averagePeriodLength (duração do sangramento)', () {
    test('sem dados → fallback 5', () {
      expect(averagePeriodLength([]), 5);
    });

    test('média dos registos válidos (2-8)', () {
      expect(averagePeriodLength([5, 5]), 5);
      expect(averagePeriodLength([4, 6]), 5);
      expect(averagePeriodLength([3, 4, 5]), 4);
    });

    test('descarta durações impossíveis (fora de 2-8)', () {
      expect(averagePeriodLength([0, 30, 5]), 5);
    });

    test('fallback personalizado', () {
      expect(averagePeriodLength([], fallback: 4), 4);
    });
  });

  group('warningFlags — orientação, nunca diagnóstico (ADR-008)', () {
    final today = DateTime(2026, 12, 1);

    test('ciclo < 21 dias → sugere avaliação', () {
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today,
        cycleLength: 18,
      );
      final flags = warningFlags(state: s);
      expect(flags.length, 1);
      expect(flags.first, contains('21'));
    });

    test('ciclo > 45 dias → sugere avaliação', () {
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today,
        cycleLength: 50,
      );
      final flags = warningFlags(state: s);
      expect(flags.first, contains('45'));
    });

    test('≥90 dias sem menstruação → avaliação profissional', () {
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today.subtract(const Duration(days: 95)),
      );
      final flags = warningFlags(state: s);
      // dayOfCycle é 1-based: 95 dias de diferença → dia 96.
      expect(flags.single, contains('96 dias sem menstruação'));
      expect(flags.single, contains('avaliação profissional'));
    });

    test('atraso ≥14 dias face à estimativa → encaminhamento (ADR-008)', () {
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today.subtract(const Duration(days: 42)), // 28+14
      );
      final flags = warningFlags(state: s);
      expect(flags.any((f) => f.contains('Atraso')), isTrue);
      expect(flags.any((f) => f.contains('várias causas')), isTrue);
      // Nunca menciona gravidez/diagnóstico.
      expect(flags.any((f) => f.toLowerCase().contains('grávida')), isFalse);
    });

    test('atraso pequeno (<14) não gera alarme', () {
      final s = computeCycleState(
        today: today,
        lastPeriodStart: today.subtract(const Duration(days: 33)), // 28+5
      );
      expect(warningFlags(state: s), isEmpty);
    });

    test('variação >7 dias → irregularidade + janela menos previsível', () {
      final s = computeCycleState(today: today, lastPeriodStart: today);
      final flags = warningFlags(
        state: s,
        recentCycleLengths: [24, 35, 26],
      );
      expect(flags.length, 1);
      expect(flags.first, contains('irregulares'));
      expect(flags.first, contains('menos previsível'));
    });

    test('sangramento > 7 dias → avaliação profissional', () {
      final s = computeCycleState(today: today, lastPeriodStart: today);
      final flags = warningFlags(state: s, heavyBleedingDays: 9);
      expect(flags.single, contains('7 dias'));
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
      expect(warningFlags(state: s, recentCycleLengths: [27, 28]), isEmpty);
    });

    test('sem registos → sem flags', () {
      final s = computeCycleState(today: today);
      expect(warningFlags(state: s), isEmpty);
    });
  });
}
