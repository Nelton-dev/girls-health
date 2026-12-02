/// Regras do onboarding local (1.ª utilização).
///
/// ADR-005: guardamos apenas nome/alcunha e **ano** de nascimento — nunca
/// nome legal completo nem data de nascimento exacta.
abstract final class ProfileKeys {
  static const displayName = 'display_name';
  static const birthYear = 'birth_year';
  static const privacyAccepted = 'privacy_accepted_version';
  static const onboardingCompleted = 'onboarding_completed';

  /// Versão do resumo de privacidade aceite (permite re-pedir no futuro).
  static const privacyVersion = '1';
}

const int minAge = 10;
const int maxAge = 99;

/// Valida o nome/alcunha. Devolve a mensagem de erro ou `null`.
String? validateDisplayName(String? value) {
  final name = (value ?? '').trim();
  if (name.isEmpty) return 'Escreve o nome ou alcunha.';
  if (name.length < 2) return 'Usa pelo menos 2 letras.';
  if (name.length > 30) return 'Máximo de 30 caracteres.';
  return null;
}

/// Valida a idade introduzida. Devolve a mensagem de erro ou `null`.
String? validateAge(String? value) {
  final raw = (value ?? '').trim();
  if (raw.isEmpty) return 'Indica a tua idade.';
  final age = int.tryParse(raw);
  if (age == null || age < minAge || age > maxAge) {
    return 'Idade entre $minAge e $maxAge anos.';
  }
  return null;
}

/// Ano de nascimento aproximado a partir da idade (ADR-005 §2).
int? birthYearFromAge(String? value, {DateTime? now}) {
  if (validateAge(value) != null) return null;
  final age = int.parse(value!.trim());
  return (now ?? DateTime.now()).year - age;
}

/// Menores de 18 anos (ADR-005 §1).
bool isMinor(int age) => age < 18;

/// Saudação com o nome guardado; sem nome cai para um cumprimento neutro.
String greetingFor(String? displayName) {
  final name = (displayName ?? '').trim();
  return name.isEmpty ? 'Olá! ' : 'Olá, $name! ';
}
