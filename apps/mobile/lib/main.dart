import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/router.dart';
import 'app/splash_screen.dart';
import 'app/theme.dart';
import 'update/update_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Datas em pt_BR (calendário, meses, DatePicker) — antes do 1º DateFormat.
  await initializeDateFormatting('pt_BR');
  runApp(const ProviderScope(child: GirlsHealthApp()));
  UpdateService.scheduleAutoCheck();
}

class GirlsHealthApp extends ConsumerWidget {
  const GirlsHealthApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Girls Health',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: router,
      // Splash com a logo completa aprovada (branco puro) por cima da app.
      builder: (context, child) =>
          SplashGate(child: child ?? const SizedBox.shrink()),
      // pt_BR para o DatePicker/seletores (delegates da própria
      // material_ui — não confundir com flutter_localizations).
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR'), Locale('en', 'US')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
