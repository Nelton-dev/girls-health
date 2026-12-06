import 'package:material_ui/material_ui.dart';

/// Chave de navegação global — permite ao updater abrir diálogos a partir
/// do arranque da app (fora de um `BuildContext` de ecrã).
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
