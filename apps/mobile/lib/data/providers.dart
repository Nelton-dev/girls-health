import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cycle/cycle_logic.dart';
import '../diary/diary_logic.dart';
import 'database.dart';

/// Instância única da base de dados local.
final dbProvider = Provider<GirlsHealthDb>((ref) {
  final db = GirlsHealthDb();
  ref.onDispose(db.close);
  return db;
});

/// Último início de menstruação registado (stream — reage a novos registos).
final lastPeriodStartProvider = StreamProvider<DateTime?>((ref) {
  final db = ref.watch(dbProvider);
  // Combina a tabela inteira num único valor: mais simples e reativo.
  return db.watchPeriods().map((rows) =>
      rows.isEmpty ? null : rows.map((r) => r.startDate).reduce((a, b) => a.isAfter(b) ? a : b));
});

/// Durações de ciclos anteriores (para a média móvel).
final cycleLengthsProvider = FutureProvider<List<int>>((ref) {
  final db = ref.watch(dbProvider);
  return db.previousCycleLengths();
});

/// Durações do sangramento registadas (para a média do fluxo).
final periodLengthsProvider = FutureProvider<List<int>>((ref) {
  final db = ref.watch(dbProvider);
  return db.recordedBleedingDurations();
});

/// Estado do ciclo calculado a partir dos registos reais.
///
/// Sem registos → `CyclePhase.unknown` (a UI mostra convite a registar,
/// nunca inventa previsões — ADR-008).
///
/// Prioridade da duração do ciclo: média real dos registos (≥2) →
/// valor opcional informado pela utilizadora → 28 (padrão comum).
final cycleStateProvider = Provider<CycleState>((ref) {
  final lastStart = ref.watch(lastPeriodStartProvider).valueOrNull;
  final lengths = ref.watch(cycleLengthsProvider).valueOrNull ?? const [];
  final bleeds = ref.watch(periodLengthsProvider).valueOrNull ?? const [];
  final customCycle = ref.watch(cycleLengthSettingProvider).valueOrNull;

  final cycleLength = lengths.length >= 2
      ? averageCycleLength(lengths)
      : (customCycle ?? averageCycleLength(lengths));

  return computeCycleState(
    today: DateTime.now(),
    lastPeriodStart: lastStart,
    cycleLength: cycleLength,
    periodLength: averagePeriodLength(bleeds),
  );
});

/// Duração habitual do ciclo informada opcionalmente (null = "não sei").
final cycleLengthSettingProvider = StreamProvider<int?>((ref) {
  final db = ref.watch(dbProvider);
  return db
      .watchSetting('cycle_length')
      .map((v) => v == null ? null : int.tryParse(v));
});

/// Define a duração habitual do ciclo (guardada localmente).
final setCycleLengthProvider = Provider<void Function(int days)>((ref) {
  final db = ref.watch(dbProvider);
  return (int days) => db.putSetting('cycle_length', '$days');
});

/// Avisos de ORIENTAÇÃO derivados dos registos — sinais para encaminhar
/// a um profissional, nunca diagnósticos (ADR-008).
final warningFlagsProvider = Provider<List<String>>((ref) {
  final state = ref.watch(cycleStateProvider);
  final lengths = ref.watch(cycleLengthsProvider).valueOrNull ?? const [];
  final bleeds = ref.watch(periodLengthsProvider).valueOrNull ?? const [];
  final heaviest = bleeds.isEmpty ? null : bleeds.reduce((a, b) => a > b ? a : b);
  return warningFlags(
    state: state,
    recentCycleLengths: lengths,
    heavyBleedingDays: heaviest,
  );
});

/// Registar uma menstruação: primeiro dia + duração do sangramento.
final recordPeriodProvider =
    Provider<void Function(DateTime day, int durationDays)>((ref) {
  final db = ref.watch(dbProvider);
  return (DateTime day, int durationDays) {
    db.recordPeriod(startDate: day, durationDays: durationDays);
  };
});

/// Humor/hidratação de hoje (stream).
final todayMoodProvider = StreamProvider<DailyMood?>((ref) {
  final db = ref.watch(dbProvider);
  return db.watchMoodFor(DateTime.now());
});

/// Guardar humor/hidratação de hoje.
final saveMoodProvider = Provider<void Function(int score, int glasses)>((ref) {
  final db = ref.watch(dbProvider);
  return (int score, int glasses) {
    db.upsertMood(day: DateTime.now(), score: score, glasses: glasses);
  };
});

// ----- Diário / sintomas (local, ADR-003/008) -----

/// Registo diário de um dia (stream — reage a gravações).
final dailyLogProvider =
    StreamProvider.family<DailyMood?, DateTime>((ref, day) {
  final db = ref.watch(dbProvider);
  return db.watchDailyLog(day);
});

/// Registos diários recentes para o histórico.
final recentDailyLogsProvider = StreamProvider<List<DailyMood>>((ref) {
  final db = ref.watch(dbProvider);
  return db.watchRecentDailyLogs(limit: 30);
});

/// Assinatura de gravação usada pela página do diário.
typedef SaveDiary = Future<void> Function({
  required DateTime day,
  required int moodScore,
  required FlowLevel flow,
  required Set<String> symptoms,
  required Set<String> alertSigns,
  int glasses,
  String? notes,
});

/// Guarda o registo diário completo (offline, só neste telemóvel).
final saveDiaryProvider = Provider<SaveDiary>((ref) {
  final db = ref.watch(dbProvider);
  return ({
    required DateTime day,
    required int moodScore,
    required FlowLevel flow,
    required Set<String> symptoms,
    required Set<String> alertSigns,
    int glasses = 0,
    String? notes,
  }) {
    return db.upsertDailyLog(
      day: day,
      moodScore: moodScore,
      flow: flow.value,
      symptomIds: symptoms,
      alertSignIds: alertSigns,
      glasses: glasses,
      notes: notes,
    );
  };
});
