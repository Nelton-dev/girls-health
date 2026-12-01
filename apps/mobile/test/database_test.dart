import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:girls_health_mobile/cycle/cycle_logic.dart';
import 'package:girls_health_mobile/data/database.dart';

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
