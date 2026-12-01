import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/router.dart';
import 'app/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Datas em pt_BR (calendário, meses) — necessário antes do primeiro DateFormat.
  await initializeDateFormatting('pt_BR');
  runApp(const ProviderScope(child: GirlsHealthApp()));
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
    );
  }
}
