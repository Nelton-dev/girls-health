import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../cycle/cycle_logic.dart';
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

/// Durações de ciclos anteriores (para a média).
final cycleLengthsProvider = FutureProvider<List<int>>((ref) {
  final db = ref.watch(dbProvider);
  return db.previousCycleLengths();
});

/// Estado do ciclo calculado a partir dos registos reais.
///
/// Sem registos → `CyclePhase.unknown` (a UI mostra convite a registar,
/// nunca inventa previsões — ADR-008).
final cycleStateProvider = Provider<CycleState>((ref) {
  final lastStart = ref.watch(lastPeriodStartProvider).valueOrNull;
  final lengths = ref.watch(cycleLengthsProvider).valueOrNull ?? const [];

  return computeCycleState(
    today: DateTime.now(),
    lastPeriodStart: lastStart,
    cycleLength: averageCycleLength(lengths),
  );
});

/// Registar primeiro dia de menstruação.
final recordPeriodProvider = Provider<void Function(DateTime day)>((ref) {
  final db = ref.watch(dbProvider);
  return (DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    db.insertPeriod(PeriodRecordsCompanion.insert(startDate: d));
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
