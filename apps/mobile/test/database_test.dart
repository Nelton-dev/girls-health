import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:girls_health_mobile/cycle/cycle_logic.dart';
import 'package:girls_health_mobile/data/database.dart';
import 'package:girls_health_mobile/diary/diary_logic.dart';

void main() {
  late GirlsHealthDb db;

  setUp(() {
    db = GirlsHealthDb.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  group('PeriodRecords', () {
    test('inserir e ler último início de menstruação', () async {
      expect(await db.lastPeriodStart(), isNull);

      final base = DateTime(2026, 11, 8);
      await db.insertPeriod(PeriodRecordsCompanion.insert(startDate: base));
      // Registo mais antigo — o mais recente deve ganhar.
      await db.insertPeriod(
          PeriodRecordsCompanion.insert(startDate: DateTime(2026, 11, 30)));

      final last = await db.lastPeriodStart();
      expect(last, DateTime(2026, 11, 30));
      expect((await db.allPeriods()).length, 2);
    });

    test('previousCycleLengths: <2 registos → vazio', () async {
      expect(await db.previousCycleLengths(), isEmpty);

      await db.insertPeriod(
          PeriodRecordsCompanion.insert(startDate: DateTime(2026, 11, 1)));
      expect(await db.previousCycleLengths(), isEmpty);
    });

    test('previousCycleLengths: diferença entre inícios consecutivos', () async {
      await db.insertPeriod(
          PeriodRecordsCompanion.insert(startDate: DateTime(2026, 10, 1)));
      await db.insertPeriod(
          PeriodRecordsCompanion.insert(startDate: DateTime(2026, 10, 29)));
      await db.insertPeriod(
          PeriodRecordsCompanion.insert(startDate: DateTime(2026, 11, 26)));

      final lengths = await db.previousCycleLengths();
      expect(lengths, [28, 28]);
    });

    test('eliminar registo', () async {
      final id = await db.insertPeriod(
          PeriodRecordsCompanion.insert(startDate: DateTime(2026, 12, 1)));
      await db.deletePeriod(id);
      expect(await db.allPeriods(), isEmpty);
    });

    test('recordPeriod guarda duração (fim = início + dur − 1)', () async {
      await db.recordPeriod(startDate: DateTime(2026, 12, 1), durationDays: 4);
      final rows = await db.allPeriods();
      expect(rows.single.startDate, DateTime(2026, 12, 1));
      expect(rows.single.endDate, DateTime(2026, 12, 4));
      expect(await db.recordedBleedingDurations(), [4]);
    });

    test('recordPeriod duplicado do mesmo dia substitui', () async {
      await db.recordPeriod(startDate: DateTime(2026, 12, 1), durationDays: 3);
      await db.recordPeriod(startDate: DateTime(2026, 12, 1), durationDays: 6);
      final rows = await db.allPeriods();
      expect(rows.length, 1);
      expect(await db.recordedBleedingDurations(), [6]);
    });

    test('definições chave-valor (ciclo opcional)', () async {
      expect(await db.watchSetting('cycle_length').first, isNull);
      await db.putSetting('cycle_length', '32');
      expect(await db.watchSetting('cycle_length').first, '32');
      await db.putSetting('cycle_length', '30'); // substitui
      expect(await db.watchSetting('cycle_length').first, '30');
    });
  });

  group('DailyMoods', () {
    test('upsert substitui registo do mesmo dia', () async {
      final today = DateTime.now();
      await db.upsertMood(day: today, score: 1, glasses: 3);
      await db.upsertMood(day: today, score: 4, glasses: 6);

      final rows = await db.allPeriods(); // sanity: tabela vazia
      expect(rows, isEmpty);

      final stream = db.watchMoodFor(today);
      final mood = await stream.first;
      expect(mood!.score, 4);
      expect(mood.glassesOfWater, 6);
    });

    test('valores fora da faixa são aparados (0-4 / 0-20)', () async {
      final today = DateTime.now();
      await db.upsertMood(day: today, score: 99, glasses: 500);
      final mood = await db.watchMoodFor(today).first;
      expect(mood!.score, 4);
      expect(mood.glassesOfWater, 20);
    });

    test('dia sem registo → null (não inventa)', () async {
      final mood = await db.watchMoodFor(DateTime(2020, 1, 1)).first;
      expect(mood, isNull);
    });
  });

  group('Registo diário (diário/sintomas)', () {
    test('guarda fluxo, sintomas, sinais e notas', () async {
      final day = DateTime(2026, 12, 2);
      await db.upsertDailyLog(
        day: day,
        moodScore: 2,
        flow: 3,
        symptomIds: ['cramps', 'fatigue'],
        alertSignIds: ['fever'],
        glasses: 4,
        notes: 'Dia difícil.',
      );

      final log = await db.dailyLogFor(day);
      expect(log, isNotNull);
      expect(log!.flow, 3);
      expect(log.score, 2);
      expect(log.glassesOfWater, 4);
      expect(decodeIds(log.symptomsJson).toSet(), {'cramps', 'fatigue'});
      expect(decodeIds(log.alertSignsJson), ['fever']);
      expect(log.notes, 'Dia difícil.');
      expect(log.updatedAt, isNotNull);
    });

    test('upsert do mesmo dia substitui o registo', () async {
      final day = DateTime(2026, 12, 2);
      await db.upsertDailyLog(
        day: day,
        moodScore: 1,
        flow: 1,
        symptomIds: ['cramps'],
        alertSignIds: const [],
      );
      await db.upsertDailyLog(
        day: day,
        moodScore: 4,
        flow: 0,
        symptomIds: const [],
        alertSignIds: const [],
      );

      final rows = await db.recentDailyLogs();
      expect(rows.length, 1);
      expect(rows.single.score, 4);
      expect(decodeIds(rows.single.symptomsJson), isEmpty);
    });

    test('upsertMood do Início preserva fluxo/sintomas/notas', () async {
      final day = DateTime(2026, 12, 2);
      await db.upsertDailyLog(
        day: day,
        moodScore: 2,
        flow: 4,
        symptomIds: ['cramps'],
        alertSignIds: ['severe_pain'],
        notes: 'Nota privada',
      );

      await db.upsertMood(day: day, score: 0, glasses: 7);

      final log = await db.dailyLogFor(day);
      expect(log!.score, 0);
      expect(log.glassesOfWater, 7);
      expect(log.flow, 4);
      expect(decodeIds(log.symptomsJson), ['cramps']);
      expect(decodeIds(log.alertSignsJson), ['severe_pain']);
      expect(log.notes, 'Nota privada');
    });

    test('histórico ordena do mais recente para o mais antigo', () async {
      await db.upsertDailyLog(
          day: DateTime(2026, 12, 1),
          moodScore: 3,
          flow: 0,
          symptomIds: const [],
          alertSignIds: const []);
      await db.upsertDailyLog(
          day: DateTime(2026, 12, 3),
          moodScore: 3,
          flow: 0,
          symptomIds: const [],
          alertSignIds: const []);
      await db.upsertDailyLog(
          day: DateTime(2026, 12, 2),
          moodScore: 3,
          flow: 0,
          symptomIds: const [],
          alertSignIds: const []);

      final rows = await db.recentDailyLogs(limit: 2);
      expect(rows.map((r) => r.day), [DateTime(2026, 12, 3), DateTime(2026, 12, 2)]);
    });

    test('eliminar registo do dia', () async {
      final day = DateTime(2026, 12, 2);
      await db.upsertDailyLog(
          day: day,
          moodScore: 3,
          flow: 0,
          symptomIds: const [],
          alertSignIds: const []);
      await db.deleteDailyLog(day);
      expect(await db.dailyLogFor(day), isNull);
    });
  });

  group('fluxo integrado registo → ciclo', () {
    test('registar menstruação ontem → hoje é dia 2', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      await db.insertPeriod(
          PeriodRecordsCompanion.insert(startDate: yesterday));

      final state = computeCycleState(
        today: DateTime.now(),
        lastPeriodStart: await db.lastPeriodStart(),
        cycleLength: averageCycleLength(await db.previousCycleLengths()),
      );
      // Ondem foi dia 1 → hoje dia 2 (fase menstrual com 5 dias).
      expect(state.dayOfCycle, 2);
      expect(state.phase, CyclePhase.menstrual);
      expect(state.hasData, isTrue);
    });
  });
}
