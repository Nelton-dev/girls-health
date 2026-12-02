import 'package:flutter_test/flutter_test.dart';
import 'package:girls_health_mobile/diary/diary_logic.dart';

void main() {
  group('catálogos', () {
    test('ids de sintomas são únicos', () {
      final ids = symptomCatalog.map((s) => s.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('ids de sinais de alerta são únicos', () {
      final ids = alertSignCatalog.map((s) => s.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('todos os grupos de sintomas têm pelo menos um item', () {
      for (final group in SymptomGroup.values) {
        expect(
          symptomCatalog.where((s) => s.group == group),
          isNotEmpty,
          reason: 'grupo ${group.name} vazio',
        );
      }
    });
  });

  group('serialização', () {
    test('encode/decode preserva ids e remove duplicados', () {
      final raw = encodeIds(['cramps', 'fatigue', 'cramps']);
      expect(decodeIds(raw).toSet(), {'cramps', 'fatigue'});
    });

    test('JSON inválido ou vazio → lista vazia (não rebenta)', () {
      expect(decodeIds(null), isEmpty);
      expect(decodeIds(''), isEmpty);
      expect(decodeIds('não é json'), isEmpty);
      expect(decodeIds('{"a":1}'), isEmpty);
    });
  });

  group('sinais de alerta', () {
    test('sem ids → sem alerta', () {
      expect(hasAlertSigns(const []), isFalse);
    });

    test('com id → alerta', () {
      expect(hasAlertSigns(const ['fever']), isTrue);
    });
  });

  group('fluxo', () {
    test('labels pedidas no design', () {
      expect(FlowLevel.none.label, 'Sem fluxo');
      expect(FlowLevel.heavy.label, 'Forte');
    });

    test('fromValue faz clamp para os extremos', () {
      expect(FlowLevelX.fromValue(-3), FlowLevel.none);
      expect(FlowLevelX.fromValue(99), FlowLevel.heavy);
      expect(FlowLevelX.fromValue(2), FlowLevel.light);
    });
  });

  group('humor', () {
    test('0-4 mapeiam para rótulo e emoji', () {
      expect(moodLabel(4), 'Radiante');
      expect(moodLabel(0), 'Com cólicas');
      expect(moodEmoji(3), '😌');
    });
  });
}
