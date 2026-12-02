import 'dart:convert';

/// Catálogo e regras do diário — Dart puro (testável, sem Flutter).
///
/// Nada aqui faz diagnóstico: os sintomas são registos subjectivos e os
/// sinais de alerta apenas orientam a procurar um profissional (ADR-008).

enum FlowLevel { none, spotting, light, medium, heavy }

extension FlowLevelX on FlowLevel {
  int get value => index;

  String get label => switch (this) {
        FlowLevel.none => 'Sem fluxo',
        FlowLevel.spotting => 'Manchas',
        FlowLevel.light => 'Ligeiro',
        FlowLevel.medium => 'Médio',
        FlowLevel.heavy => 'Forte',
      };

  static FlowLevel fromValue(int value) {
    if (value < 0) return FlowLevel.none;
    if (value >= FlowLevel.values.length) return FlowLevel.heavy;
    return FlowLevel.values[value];
  }
}

enum SymptomGroup { corpo, humor, outro }

extension SymptomGroupX on SymptomGroup {
  String get label => switch (this) {
        SymptomGroup.corpo => 'No corpo',
        SymptomGroup.humor => 'Humor e energia',
        SymptomGroup.outro => 'Outros',
      };
}

class Symptom {
  const Symptom(this.id, this.label, this.group);

  final String id;
  final String label;
  final SymptomGroup group;
}

/// Sintomas comuns do ciclo — informativos, não diagnósticos.
const symptomCatalog = <Symptom>[
  Symptom('cramps', 'Cólicas', SymptomGroup.corpo),
  Symptom('back_pain', 'Dores nas costas', SymptomGroup.corpo),
  Symptom('headache', 'Dor de cabeça', SymptomGroup.corpo),
  Symptom('breast_tenderness', 'Mamas sensíveis', SymptomGroup.corpo),
  Symptom('bloating', 'Inchaço', SymptomGroup.corpo),
  Symptom('acne', 'Borbulhas', SymptomGroup.corpo),
  Symptom('nausea', 'Náuseas', SymptomGroup.corpo),
  Symptom('dizziness', 'Tonturas', SymptomGroup.corpo),
  Symptom('diarrhea', 'Diarreia', SymptomGroup.corpo),
  Symptom('constipation', 'Prisão de ventre', SymptomGroup.corpo),
  Symptom('fatigue', 'Cansaço', SymptomGroup.humor),
  Symptom('low_energy', 'Pouca energia', SymptomGroup.humor),
  Symptom('mood_swings', 'Alterações de humor', SymptomGroup.humor),
  Symptom('irritability', 'Irritabilidade', SymptomGroup.humor),
  Symptom('anxiety', 'Ansiedade', SymptomGroup.humor),
  Symptom('sadness', 'Tristeza', SymptomGroup.humor),
  Symptom('insomnia', 'Dificuldade em dormir', SymptomGroup.humor),
  Symptom('cravings', 'Vontade de comer doces', SymptomGroup.outro),
  Symptom('discharge', 'Corrimento', SymptomGroup.outro),
  Symptom('itching', 'Comichão', SymptomGroup.outro),
];

class AlertSign {
  const AlertSign(this.id, this.label);

  final String id;
  final String label;
}

/// Sinais que justificam procurar um profissional de saúde.
/// São orientação — nunca um diagnóstico (ADR-008 §4).
const alertSignCatalog = <AlertSign>[
  AlertSign(
    'severe_pain',
    'Dor tão forte que não te deixa fazer as tarefas do dia',
  ),
  AlertSign(
    'heavy_bleeding',
    'Sangramento que enche um penso em menos de 1 hora, durante várias horas',
  ),
  AlertSign('fever', 'Febre (38 °C ou mais)'),
  AlertSign('fainting', 'Desmaio ou quase desmaio'),
  AlertSign('foul_discharge', 'Corrimento com mau cheiro ou cor estranha'),
  AlertSign('pregnancy_bleeding', 'Sangramento durante a gravidez'),
  AlertSign('no_period_3_months', 'Sem menstruação há 3 meses (e não estás grávida)'),
];

/// Aviso mostrado quando há pelo menos um sinal selecionado.
const alertGuidance =
    'Isto não é um diagnóstico. Procura um centro de saúde ou um profissional '
    'de saúde para avaliares estes sinais.';

Symptom? symptomById(String id) {
  for (final s in symptomCatalog) {
    if (s.id == id) return s;
  }
  return null;
}

AlertSign? alertSignById(String id) {
  for (final s in alertSignCatalog) {
    if (s.id == id) return s;
  }
  return null;
}

/// Serializa ids para a coluna `symptomsJson`/`alertSignsJson`.
String encodeIds(Iterable<String> ids) =>
    jsonEncode(ids.where((id) => id.isNotEmpty).toSet().toList());

/// Lê ids de uma coluna JSON; valores inválidos são ignorados (não rebenta).
List<String> decodeIds(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return [
      for (final item in decoded)
        if (item is String && item.isNotEmpty) item,
    ];
  } on FormatException {
    return const [];
  }
}

/// `true` quando a utilizadora marcou algum sinal de alerta.
bool hasAlertSigns(Iterable<String> ids) => ids.any((id) => id.isNotEmpty);

String moodLabel(int score) => switch (score.clamp(0, 4)) {
      0 => 'Com cólicas',
      1 => 'Cansada',
      2 => 'Sensível',
      3 => 'Tranquila',
      _ => 'Radiante',
    };

String moodEmoji(int score) => switch (score.clamp(0, 4)) {
      0 => '😣',
      1 => '😴',
      2 => '🥺',
      3 => '😌',
      _ => '😊',
    };
