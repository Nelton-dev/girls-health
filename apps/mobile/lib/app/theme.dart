import 'package:material_ui/material_ui.dart';

/// Girls Health — paleta APROVADA.
/// Ver docs/design/stitch_girls_health_mobile_dashboard/DIVERGENCIA-PALETA.md
/// NÃO substituir pelos tokens Material 3 do DESIGN.md.
abstract final class GColors {
  // Paleta aprovada
  static const primary = Color(0xFFF5A6C8); // rosa
  static const secondary = Color(0xFFA78BFA); // lavanda
  static const tertiary = Color(0xFF80D8C3); // menta
  static const accent = Color(0xFFFFD38A); // âmbar
  static const canvas = Color(0xFFFFF9FC);
  static const ink = Color(0xFF30263A);

  // Derivadas documentadas (mesma família, DESIGN.md prosa)
  static const primaryStrong = Color(0xFFE27396);
  static const secondaryStrong = Color(0xFF8B5CF6);
  static const tertiaryStrong = Color(0xFF5EEAD4);
  static const accentStrong = Color(0xFFFBBF24);
  static const inkMuted = Color(0xFF6B5E78);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFFFF0F6);

  // Cartões pastel das acções rápidas (code.html)
  static const actionPink = Color(0xFFFDE7F0);
  static const actionLavender = Color(0xFFEDE9FE);
  static const actionMint = Color(0xFFE6FAF5);
  static const actionAmber = Color(0xFFFEF3C7);
}

ThemeData buildTheme() {
  final base = ThemeData.light(useMaterial3: true);

  return base.copyWith(
    scaffoldBackgroundColor: GColors.canvas,
    colorScheme: base.colorScheme.copyWith(
      primary: GColors.primaryStrong,
      secondary: GColors.secondaryStrong,
      tertiary: GColors.tertiaryStrong,
      surface: GColors.surface,
      onSurface: GColors.ink,
      error: const Color(0xFFBA1A1A),
    ),
    textTheme: base.textTheme.apply(
      fontFamily: 'PlusJakartaSans',
      bodyColor: GColors.ink,
      displayColor: GColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: GColors.canvas,
      surfaceTintColor: Colors.transparent,
      foregroundColor: GColors.ink,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: GColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: GColors.primaryStrong,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: GColors.surface,
      selectedItemColor: GColors.primaryStrong,
      unselectedItemColor: GColors.inkMuted,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
  );
}

/// Sombras "whisper" do DESIGN.md.
List<BoxShadow> get whisperShadow => [
      const BoxShadow(
        color: Color(0x0F30263A),
        blurRadius: 24,
        offset: Offset(0, 8),
      ),
    ];
