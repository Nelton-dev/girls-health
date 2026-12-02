import 'dart:convert';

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

/// Registo diário local: humor, hidratação, fluxo, sintomas e notas.
///
/// Os sintomas e sinais de alerta são guardados como listas JSON de ids
/// (catálogo em `diary/diary_logic.dart`). Nunca saem do telemóvel nesta
/// fase (ADR-003/004); a escola nunca vê registos individuais (ADR-006).
@DataClassName('DailyMood')
class DailyMoods extends Table {
  IntColumn get id => integer().autoIncrement()();

  DateTimeColumn get day => dateTime()();

  /// Escala: 0 muito mal … 4 muito bem (validada ao guardar).
  IntColumn get score => integer()();

  IntColumn get glassesOfWater =>
      integer().withDefault(const Constant(0))();

  /// Fluxo menstrual: 0 sem fluxo, 1 manchas, 2 ligeiro, 3 médio, 4 forte.
  IntColumn get flow => integer().withDefault(const Constant(0))();

  /// Ids do catálogo de sintomas, ex.: `["cramps","fatigue"]`.
  TextColumn get symptomsJson => text().withDefault(const Constant('[]'))();

  /// Ids do catálogo de sinais de alerta (orientação, nunca diagnóstico).
  TextColumn get alertSignsJson =>
      text().withDefault(const Constant('[]'))();

  /// Notas livres da utilizadora (opcionais).
  TextColumn get notes => text().nullable()();

  /// Última actualização do registo (audit local).
  DateTimeColumn get updatedAt => dateTime().nullable()();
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
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async => m.createAll(),
        onUpgrade: (m, from, to) async {
          // v2: o registo diário ganhou fluxo, sintomas, sinais de alerta,
          // notas e timestamp de actualização.
          if (from < 2) {
            await m.addColumn(dailyMoods, dailyMoods.flow);
            await m.addColumn(dailyMoods, dailyMoods.symptomsJson);
            await m.addColumn(dailyMoods, dailyMoods.alertSignsJson);
            await m.addColumn(dailyMoods, dailyMoods.notes);
            await m.addColumn(dailyMoods, dailyMoods.updatedAt);
          }
        },
      );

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

  // ----- Registo diário (humor, hidratação, fluxo, sintomas) -----

  /// Normaliza o dia à meia-noite (chave única de facto).
  DateTime _dayKey(DateTime day) => DateTime(day.year, day.month, day.day);

  Stream<DailyMood?> watchMoodFor(DateTime day) {
    final d = _dayKey(day);
    return (select(dailyMoods)..where((t) => t.day.equals(d)))
        .watchSingleOrNull();
  }

  /// Alias semântico usado pelo diário.
  Stream<DailyMood?> watchDailyLog(DateTime day) => watchMoodFor(day);

  /// Registo do próprio dia, sem criar linha se não existir.
  Future<DailyMood?> dailyLogFor(DateTime day) {
    final d = _dayKey(day);
    return (select(dailyMoods)..where((t) => t.day.equals(d))).getSingleOrNull();
  }

  /// Guarda o humor/hidratação do dia preservando os restantes campos do
  /// registo diário (fluxo, sintomas, notas) — o mini-card do Início não
  /// deve apagar o diário.
  Future<void> upsertMood(
      {required DateTime day, required int score, int glasses = 0}) async {
    final d = _dayKey(day);
    final existing = await dailyLogFor(d);
    await (delete(dailyMoods)..where((t) => t.day.equals(d))).go();
    await into(dailyMoods).insert(DailyMoodsCompanion.insert(
      day: d,
      score: score.clamp(0, 4),
      glassesOfWater: Value(glasses.clamp(0, 20)),
      flow: Value(existing?.flow ?? 0),
      symptomsJson: Value(existing?.symptomsJson ?? '[]'),
      alertSignsJson: Value(existing?.alertSignsJson ?? '[]'),
      notes: Value(existing?.notes),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Guarda o registo diário completo (substitui o dia).
  Future<void> upsertDailyLog({
    required DateTime day,
    required int moodScore,
    required int flow,
    required Iterable<String> symptomIds,
    required Iterable<String> alertSignIds,
    int glasses = 0,
    String? notes,
  }) async {
    final d = _dayKey(day);
    final cleanNotes = notes?.trim();
    await (delete(dailyMoods)..where((t) => t.day.equals(d))).go();
    await into(dailyMoods).insert(DailyMoodsCompanion.insert(
      day: d,
      score: moodScore.clamp(0, 4),
      glassesOfWater: Value(glasses.clamp(0, 20)),
      flow: Value(flow.clamp(0, 4)),
      symptomsJson: Value(jsonEncode(symptomIds.toSet().toList())),
      alertSignsJson: Value(jsonEncode(alertSignIds.toSet().toList())),
      notes: Value(cleanNotes == null || cleanNotes.isEmpty ? null : cleanNotes),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Registos diários mais recentes (histórico do diário).
  Stream<List<DailyMood>> watchRecentDailyLogs({int limit = 30}) =>
      (select(dailyMoods)
            ..orderBy([(t) => OrderingTerm.desc(t.day)])
            ..limit(limit))
          .watch();

  Future<List<DailyMood>> recentDailyLogs({int limit = 30}) =>
      (select(dailyMoods)
            ..orderBy([(t) => OrderingTerm.desc(t.day)])
            ..limit(limit))
          .get();

  Future<void> deleteDailyLog(DateTime day) =>
      (delete(dailyMoods)..where((t) => t.day.equals(_dayKey(day)))).go();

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

  /// Lê várias definições numa só consulta (perfil local — ADR-005).
  Stream<Map<String, String>> watchSettings(Iterable<String> keys) {
    final wanted = keys.toList(growable: false);
    return (select(appSettings)..where((t) => t.settingKey.isIn(wanted)))
        .watch()
        .map((rows) => {
              for (final row in rows) row.settingKey: row.settingValue,
            });
  }
}
