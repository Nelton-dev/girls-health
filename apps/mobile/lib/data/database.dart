import 'package:drift/drift.dart';

import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// Registo de menstruação (primeiro dia; fim opcional).
///
/// Dados SÓ locais no dispositivo (offline-first, ADR-003/004) — nunca
/// saem daqui na fase de demo. A escola nunca acede a estes registos
/// individuais (ADR-006).
@DataClassName('PeriodRecord')
class PeriodRecords extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Primeiro dia da menstruação (normalizado à meia-noite).
  DateTimeColumn get startDate => dateTime()();

  /// Último dia, se a utilizadora o registou.
  DateTimeColumn get endDate => dateTime().nullable()();

  /// Quando o registo foi criado (audit local).
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Registo diário de humor (0-4) — dado agregável, nunca exposto avulso.
@DataClassName('DailyMood')
class DailyMoods extends Table {
  IntColumn get id => integer().autoIncrement()();

  DateTimeColumn get day => dateTime()();

  /// Escala: 0 muito mal … 4 muito bem (validada ao guardar).
  IntColumn get score => integer()();

  IntColumn get glassesOfWater =>
      integer().withDefault(const Constant(0))();
}

/// Definições simples chave-valor (ex.: duração habitual do ciclo que a
/// utilizadora informou opcionalmente). Só locais.
@DataClassName('AppSetting')
class AppSettings extends Table {
  TextColumn get settingKey => text()();

  TextColumn get settingValue => text()();

  @override
  Set<Column> get primaryKey => {settingKey};
}

@DriftDatabase(tables: [PeriodRecords, DailyMoods, AppSettings])
class GirlsHealthDb extends _$GirlsHealthDb {
  GirlsHealthDb() : super(driftDatabase(name: 'girls_health'));

  GirlsHealthDb.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  // ----- Registos de menstruação -----

  Future<List<PeriodRecord>> allPeriods() =>
      (select(periodRecords)..orderBy([(t) => OrderingTerm.desc(t.startDate)]))
          .get();

  Stream<List<PeriodRecord>> watchPeriods() =>
      (select(periodRecords)..orderBy([(t) => OrderingTerm.desc(t.startDate)]))
          .watch();

  /// Último início de menstruação registado (ou null — sem inventar).
  Future<DateTime?> lastPeriodStart() async {
    final rows = await (select(periodRecords)
          ..orderBy([(t) => OrderingTerm.desc(t.startDate)])
          ..limit(1))
        .get();
    return rows.isEmpty ? null : rows.first.startDate;
  }

  Future<int> insertPeriod(PeriodRecordsCompanion entry) =>
      into(periodRecords).insert(entry);

  /// Regista uma menstruação: primeiro dia + duração do sangramento
  /// (fim = início + dur − 1). É o fluxo principal da app.
  /// Registo duplicado do mesmo dia é substituído.
  Future<int> recordPeriod({
    required DateTime startDate,
    int durationDays = 5,
  }) async {
    final s = DateTime(startDate.year, startDate.month, startDate.day);
    await (delete(periodRecords)..where((t) => t.startDate.equals(s))).go();
    final dur = durationDays.clamp(1, 14);
    final end = s.add(Duration(days: dur - 1));
    return insertPeriod(PeriodRecordsCompanion.insert(
      startDate: s,
      endDate: Value(end),
    ));
  }

  Future<void> deletePeriod(int id) =>
      (delete(periodRecords)..where((t) => t.id.equals(id))).go();

  /// Durações do sangramento registadas (para a média de duração).
  Future<List<int>> recordedBleedingDurations() async {
    final rows = await (select(periodRecords)
          ..where((t) => t.endDate.isNotNull())
          ..orderBy([(t) => OrderingTerm.desc(t.startDate)]))
        .get();
    return [
      for (final r in rows) r.endDate!.difference(r.startDate).inDays + 1,
    ];
  }

  /// Média das durações entre menstruações consecutivas (para
  /// [averageCycleLength] da lógica). <2 registos → vazia.
  Future<List<int>> previousCycleLengths() async {
    final rows = await allPeriods();
    if (rows.length < 2) return const [];
    final starts = rows.map((r) => r.startDate).toList()
      ..sort((a, b) => a.compareTo(b));
    return [
      for (var i = 1; i < starts.length; i++)
        starts[i].difference(starts[i - 1]).inDays,
    ];
  }

  // ----- Humor/hidratação diários -----

  Stream<DailyMood?> watchMoodFor(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return (select(dailyMoods)..where((t) => t.day.equals(d))).watchSingleOrNull();
  }

  /// Guarda o humor do dia (substitui registo do mesmo dia — upsert manual).
  Future<void> upsertMood(
      {required DateTime day, required int score, int glasses = 0}) async {
    final d = DateTime(day.year, day.month, day.day);
    await (delete(dailyMoods)..where((t) => t.day.equals(d))).go();
    await into(dailyMoods).insert(DailyMoodsCompanion.insert(
      day: d,
      score: score.clamp(0, 4),
      glassesOfWater: Value(glasses.clamp(0, 20)),
    ));
  }

  // ----- Definições (chave-valor) -----

  /// Escreve/substitui uma definição.
  Future<void> putSetting(String key, String value) async {
    await (delete(appSettings)..where((t) => t.settingKey.equals(key))).go();
    await into(appSettings).insert(
        AppSettingsCompanion.insert(settingKey: key, settingValue: value));
  }

  Stream<String?> watchSetting(String key) =>
      (select(appSettings)..where((t) => t.settingKey.equals(key)))
          .watchSingleOrNull()
          .map((row) => row?.settingValue);
}
