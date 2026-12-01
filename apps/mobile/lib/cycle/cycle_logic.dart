import 'dart:math';

/// Fases do ciclo menstrual.
///
/// `fertile` = janela fértil ESTIMADA (não afirmamos o dia exato da
/// ovulação — ADR-008 e boas práticas para adolescentes).
enum CyclePhase { menstrual, follicular, fertile, luteal, unknown }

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
    this.projectedStarts = const [],
    this.isPrediction = true,
  });

  final DateTime today;

  /// Duração estimada do ciclo (média móvel dos registos, com fallback).
  final int cycleLength;

  /// Duração típica do sangramento (média dos registos, com fallback).
  final int periodLength;

  /// Primeiro dia da última menstruação REGISTADA (nunca rolado).
  final DateTime? lastPeriodStart;

  /// Dias desde o último início (1 = próprio dia do registo).
  final int? dayOfCycle;
  final CyclePhase phase;

  /// Próxima menstruação esperada = último início + ciclo.
  /// Pode estar no passado → `daysUntilNextPeriod` negativo = atraso.
  final DateTime? nextPeriodStart;
  final int? daysUntilNextPeriod;

  /// Janela fértil estimada do ciclo atual (ovulação−5 … ovulação+1).
  final DateTime? fertileStart;
  final DateTime? fertileEnd;

  /// Inícios projetados dos próximos ciclos (para o calendário).
  final List<DateTime> projectedStarts;

  /// `true` quando derivado de estimativa — nunca certeza (ADR-008).
  final bool isPrediction;

  bool get hasData => lastPeriodStart != null;

  /// A menstruação esperada já passou e não foi registada.
  bool get isOverdue => daysUntilNextPeriod != null && daysUntilNextPeriod! < 0;

  int get daysLate => isOverdue ? -daysUntilNextPeriod! : 0;
}

// ---------------------------------------------------------------------------
// Limites (referências para adolescentes; NÃO são diagnóstico)
// ---------------------------------------------------------------------------

/// Ciclos <15 ou >60 dias são tratados como outlier (esquecimento de registo)
/// e não entram na média.
const int kMinCycleForCalc = 15;
const int kMaxCycleForCalc = 60;

/// Faixa frequente na adolescência (AAP: 21–45 dias).
const int kAdolescentMinCycle = 21;
const int kAdolescentMaxCycle = 45;

/// 90 dias sem menstruação → recomendar avaliação profissional.
const int kAmenorrheaDays = 90;

/// Variação (curto vs longo) > 7 dias → ciclos irregulares; a janela
/// fértil é menos previsível.
const int kIrregularVariationDays = 7;

/// Atraso deste tamanho em relação à estimativa → encaminhamento (ADR-008).
const int kLateReferralDays = 14;

/// Sangramento > 7 dias → recomendar avaliação profissional.
const int kMaxBleedingDays = 7;

/// Fase lútea média (constante na maioria das pessoas) — usada para
/// estimar a ovulação: `ovulação = próxima menstruação − 14 dias`.
const int kLutealPhaseDays = 14;

// ---------------------------------------------------------------------------
// Motor de cálculo
// ---------------------------------------------------------------------------

/// Calcula o estado do ciclo para [today] a partir do último início de
/// menstruação registado [lastPeriodStart].
///
/// Regras (ADR-008):
/// - tudo é **estimativa** baseada nos registos, nunca certeza;
/// - janela fértil é estimada, não serve como contracepção;
/// - sem registos → `unknown` com previsões ausentes (não inventa);
/// - o âncora NUNCA rola silenciosamente: atraso é sinalizado.
CycleState computeCycleState({
  required DateTime today,
  DateTime? lastPeriodStart,
  int cycleLength = 28,
  int periodLength = 5,
}) {
  final today0 = DateTime(today.year, today.month, today.day);
  final clampedCycle = cycleLength.clamp(kMinCycleForCalc, kMaxCycleForCalc);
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
  final dayOfCycle = today0.difference(start).inDays + 1; // 1-based

  final nextPeriodStart = start.add(Duration(days: clampedCycle));
  final daysUntilNextPeriod = nextPeriodStart.difference(today0).inDays;

  // Ovulação estimada = próxima menstruação − fase lútea (14 dias).
  // Janela fértil = 5 dias antes (sobrevivência do espermatozoide) até
  // 1 dia depois (vida do óvulo). ESTIMATIVA — não é dia exato.
  final ovulation = nextPeriodStart.subtract(const Duration(days: kLutealPhaseDays));
  final fertileStart = ovulation.subtract(const Duration(days: 5));
  final fertileEnd = ovulation.add(const Duration(days: 1));

  return CycleState(
    today: today0,
    cycleLength: clampedCycle,
    periodLength: clampedPeriod,
    lastPeriodStart: start,
    dayOfCycle: dayOfCycle,
    phase: phaseForDay(dayOfCycle,
        periodLength: clampedPeriod, cycleLength: clampedCycle),
    nextPeriodStart: nextPeriodStart,
    daysUntilNextPeriod: daysUntilNextPeriod,
    fertileStart: fertileStart,
    fertileEnd: fertileEnd,
    projectedStarts: projectFutureStarts(
      start,
      clampedCycle,
      from: today0,
    ),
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

  final ovulationDay = cycleLength - kLutealPhaseDays;
  final fertileStartDay = ovulationDay - 5;
  final fertileEndDay = ovulationDay + 1;
  if (dayOfCycle < fertileStartDay) return CyclePhase.follicular;
  if (dayOfCycle <= fertileEndDay) return CyclePhase.fertile;
  return CyclePhase.luteal;
}

/// Rótulo PT-MZ da fase (para a UI).
String phaseLabel(CyclePhase phase) => switch (phase) {
      CyclePhase.menstrual => 'Menstruação',
      CyclePhase.follicular => 'Fase Folicular',
      CyclePhase.fertile => 'Janela Fértil',
      CyclePhase.luteal => 'Fase Lútea',
      CyclePhase.unknown => 'Sem registos',
    };

/// Projeção dos próximos [count] inícios de menstruação a partir do
/// ciclo atual, rolando a partir de [anchor] até primeira data >= [from].
/// Usado só para EXIBIÇÃO no calendário (as previsões continuam rotuladas
/// como estimativas).
List<DateTime> projectFutureStarts(
  DateTime anchor,
  int cycleLength, {
  required DateTime from,
  int count = 6,
}) {
  if (cycleLength <= 0) return const [];
  var next = anchor.add(Duration(days: cycleLength));
  var guard = 0;
  while (next.isBefore(from) && guard < 400) {
    next = next.add(Duration(days: cycleLength));
    guard++;
  }
  final out = <DateTime>[];
  var d = next;
  for (var i = 0; i < count; i++) {
    out.add(d);
    d = d.add(Duration(days: cycleLength));
  }
  return out;
}

/// Média móvel das durações de ciclos anteriores (últimos [window]
/// registos). Outliers fora de 15–60 dias são descartados (provável
/// esquecimento de registo). <2 valores válidos → [fallback].
int averageCycleLength(
  List<int> previousCycleLengths, {
  int fallback = 28,
  int window = 6,
}) {
  final valid = previousCycleLengths
      .where((d) => d >= kMinCycleForCalc && d <= kMaxCycleForCalc)
      .toList();
  if (valid.length < 2) return fallback;
  final recent = valid.sublist(max(0, valid.length - window));
  final mean = recent.reduce((a, b) => a + b) / recent.length;
  return mean.round().clamp(kMinCycleForCalc, kMaxCycleForCalc);
}

/// Média móvel da duração do sangramento (últimos [window] registos).
/// Valores fora de 2–8 dias são descartados (improváveis).
/// Sem dados → [fallback] (5 dias — média comum usada como padrão).
int averagePeriodLength(
  List<int> recordedDurations, {
  int fallback = 5,
  int window = 6,
}) {
  final valid = recordedDurations.where((d) => d >= 2 && d <= 8).toList();
  if (valid.isEmpty) return fallback;
  final recent = valid.sublist(max(0, valid.length - window));
  final mean = recent.reduce((a, b) => a + b) / recent.length;
  return mean.round().clamp(2, 8);
}

/// Variação entre o ciclo mais curto e o mais longo recentes.
/// > [kIrregularVariationDays] → irregular (janela fértil menos previsível).
int cycleVariation(List<int> previousCycleLengths) {
  final valid = previousCycleLengths
      .where((d) => d >= kMinCycleForCalc && d <= kMaxCycleForCalc)
      .toList();
  if (valid.length < 2) return 0;
  final recent = valid.sublist(max(0, valid.length - 6));
  return recent.reduce(max) - recent.reduce(min);
}

/// Regras de orientação (sinais, NUNCA diagnósticos — ADR-008 §1).
/// Devolve frases prontas para a UI encaminhar a profissional.
List<String> warningFlags({
  required CycleState state,
  List<int> recentCycleLengths = const [],
  int? heavyBleedingDays,
  bool severePain = false,
}) {
  final flags = <String>[];

  // Duração do ciclo conhecida/média fora da faixa adolescente.
  if (state.hasData) {
    if (state.cycleLength < kAdolescentMinCycle) {
      flags.add('Ciclos de ${state.cycleLength} dias (inferiores a 21) — '
          'sugere-se avaliação de saúde.');
    } else if (state.cycleLength > kAdolescentMaxCycle) {
      flags.add('Ciclos de ${state.cycleLength} dias (superiores a 45) — '
          'sugere-se avaliação, considerando o tempo desde a 1.ª menstruação.');
    }
  }

  // Dias desde o último início registado.
  final day = state.dayOfCycle;
  if (day != null) {
    if (day >= kAmenorrheaDays) {
      flags.add('$day dias sem menstruação registada — recomenda-se '
          'avaliação profissional.');
    } else if (day > kAdolescentMaxCycle) {
      flags.add('$day dias desde o último início — na adolescência são '
          'frequentes intervalos de 21 a 45 dias; acima disso, sugere-se '
          'avaliação.');
    } else if (state.isOverdue && state.daysLate >= kLateReferralDays) {
      flags.add('Atraso de ${state.daysLate} dias face à estimativa — o '
          'atraso pode ter várias causas; se não surgir, procura '
          'aconselhamento profissional.');
    }
  }

  // Irregularidade: variação > 7 dias entre ciclos.
  final variation = cycleVariation(recentCycleLengths);
  if (variation > kIrregularVariationDays) {
    flags.add('Os teus ciclos variaram $variation dias — podem ser irregulares '
        '(frequente na adolescência) e a janela fértil é menos previsível. '
        'Acompanhamento de saúde ajuda.');
  }

  // Sangramento prolongado.
  if (heavyBleedingDays != null && heavyBleedingDays > kMaxBleedingDays) {
    flags.add('Menstruação com mais de $kMaxBleedingDays dias — recomenda-se '
        'avaliação profissional.');
  }

  if (severePain) {
    flags.add('Dor intensa — procura aconselhamento profissional.');
  }

  return flags;
}
