import 'dart:math';

/// Fases do ciclo menstrual.
enum CyclePhase { menstrual, follicular, ovulatory, luteal, unknown }

/// Resultado do cálculo do ciclo para um dado dia.
class CycleState {
  const CycleState({
    required this.today,
    required this.cycleLength,
    required this.periodLength,
    this.lastPeriodStart,
    this.dayOfCycle,
    this.phase = CyclePhase.unknown,
    this.nextPeriodStart,
    this.daysUntilNextPeriod,
    this.fertileStart,
    this.fertileEnd,
    this.isPrediction = true,
  });

  final DateTime today;

  /// Duração média do ciclo (21–35 dias; 28 por omissão).
  final int cycleLength;

  /// Duração típica da menstruação (2–8 dias; 5 por omissão).
  final int periodLength;

  /// Primeiro dia da última menstruação registada, se existir.
  final DateTime? lastPeriodStart;

  /// Dia do ciclo (1 = primeiro dia da menstruação). `null` se sem registos.
  final int? dayOfCycle;
  final CyclePhase phase;

  /// Previsão da próxima menstruação.
  final DateTime? nextPeriodStart;
  final int? daysUntilNextPeriod;

  /// Janela fértil estimada (5 dias antes + dia da ovulação).
  final DateTime? fertileStart;
  final DateTime? fertileEnd;

  /// `true` quando derivado de estimativa (nunca de certeza) — ADR-008.
  final bool isPrediction;

  bool get hasData => lastPeriodStart != null;
}

/// Limites de segurança (OMS): ciclos <21 ou >35 dias merecem aconselhamento.
const int kMinHealthyCycle = 21;
const int kMaxHealthyCycle = 35;

/// Calcula o estado do ciclo para [today] a partir do último início de
/// menstruação [lastPeriodStart].
///
/// Regras (ADR-008):
/// - tudo é **estimativa** baseada nos registos, nunca certeza;
/// - janela fértil é estimada, não confiável como contracepção;
/// - sem registos → estado `unknown` com previsões ausentes (não inventa).
CycleState computeCycleState({
  required DateTime today,
  DateTime? lastPeriodStart,
  int cycleLength = 28,
  int periodLength = 5,
}) {
  final today0 = DateTime(today.year, today.month, today.day);
  final clampedCycle = cycleLength.clamp(kMinHealthyCycle, kMaxHealthyCycle);
  final clampedPeriod = periodLength.clamp(2, 8);

  if (lastPeriodStart == null) {
    return CycleState(
      today: today0,
      cycleLength: clampedCycle,
      periodLength: clampedPeriod,
      phase: CyclePhase.unknown,
      isPrediction: false,
    );
  }

  final start = DateTime(
    lastPeriodStart.year,
    lastPeriodStart.month,
    lastPeriodStart.day,
  );
  final elapsed = today0.difference(start).inDays;

  // Se o último registo é de um ciclo anterior completo (passou o ciclo
  // estimado), ancoramos na menstruação prevista mais recente — mantém o
  // dia do ciclo coerente sem inventar registos.
  DateTime anchor = start;
  if (elapsed >= clampedCycle) {
    final cyclesPassed = elapsed ~/ clampedCycle;
    anchor = start.add(Duration(days: cyclesPassed * clampedCycle));
  }

  final dayOfCycle = today0.difference(anchor).inDays + 1; // 1-based
  final nextPeriodStart = anchor.add(Duration(days: clampedCycle));
  final daysUntilNextPeriod = nextPeriodStart.difference(today0).inDays;

  // Janela fértil: 5 dias antes da ovulação + dia da ovulação.
  // Ovulação estimada = 14 dias antes do fim do ciclo (fase lútea estável).
  final ovulationDay = anchor.add(Duration(days: clampedCycle - 14));
  final fertileStart = ovulationDay.subtract(const Duration(days: 4));

  return CycleState(
    today: today0,
    cycleLength: clampedCycle,
    periodLength: clampedPeriod,
    lastPeriodStart: anchor,
    dayOfCycle: dayOfCycle,
    phase: phaseForDay(dayOfCycle, periodLength: clampedPeriod, cycleLength: clampedCycle),
    nextPeriodStart: nextPeriodStart,
    daysUntilNextPeriod: daysUntilNextPeriod,
    fertileStart: fertileStart,
    fertileEnd: ovulationDay,
    isPrediction: true,
  );
}

/// Fase do ciclo para o dia [dayOfCycle] (1-based).
CyclePhase phaseForDay(
  int dayOfCycle, {
  int periodLength = 5,
  int cycleLength = 28,
}) {
  if (dayOfCycle <= 0) return CyclePhase.unknown;
  if (dayOfCycle <= periodLength) return CyclePhase.menstrual;

  final ovulationDay = cycleLength - 14;
  if (dayOfCycle < ovulationDay - 4) return CyclePhase.follicular;
  if (dayOfCycle <= ovulationDay) return CyclePhase.ovulatory;
  return CyclePhase.luteal;
}

/// Rótulo PT-MZ da fase (para a UI).
String phaseLabel(CyclePhase phase) => switch (phase) {
      CyclePhase.menstrual => 'Menstruação',
      CyclePhase.follicular => 'Fase Folicular',
      CyclePhase.ovulatory => 'Ovulação',
      CyclePhase.luteal => 'Fase Lútea',
      CyclePhase.unknown => 'Sem registos',
    };

/// Média das durações de ciclos anteriores (limitada aos últimos 6).
/// Devolve [fallback] quando não há dados suficientes.
int averageCycleLength(List<int> previousCycleLengths, {int fallback = 28}) {
  final valid = previousCycleLengths
      .where((d) => d >= kMinHealthyCycle && d <= kMaxHealthyCycle)
      .toList();
  if (valid.length < 2) return fallback;
  final recent = valid.sublist(max(0, valid.length - 6));
  final mean = recent.reduce((a, b) => a + b) / recent.length;
  return mean.round().clamp(kMinHealthyCycle, kMaxHealthyCycle);
}

/// Sinais de alerta que exigem encaminhamento (ADR-008 §1) — a app
/// nunca interpreta, apenas sugere procurar profissional.
List<String> warningFlags({
  required CycleState state,
  int? heavyBleedingDays,
  bool severePain = false,
}) {
  final flags = <String>[];
  if (state.dayOfCycle != null &&
      state.dayOfCycle! > kMaxHealthyCycle &&
      state.lastPeriodStart != null) {
    flags.add('Atraso superior a $kMaxHealthyCycle dias — procura aconselhamento.');
  }
  if (heavyBleedingDays != null && heavyBleedingDays > 7) {
    flags.add('Menstruação com mais de 7 dias — procura aconselhamento.');
  }
  if (severePain) {
    flags.add('Dor intensa — procura aconselhamento profissional.');
  }
  return flags;
}
