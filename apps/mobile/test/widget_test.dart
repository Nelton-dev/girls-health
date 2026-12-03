import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/native.dart';

import 'package:girls_health_mobile/main.dart';
import 'package:girls_health_mobile/data/database.dart';
import 'package:girls_health_mobile/data/providers.dart';

void main() {
  Future<GirlsHealthDb> pumpApp(WidgetTester tester) async {
    final testDb = GirlsHealthDb.forTesting(NativeDatabase.memory());
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(testDb),
        ],
        child: const GirlsHealthApp(),
      ),
    );
    // Passa o splash (900 ms de espera + 320 ms de fade) e resolve o perfil.
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    return testDb;
  }

  testWidgets('Arranca no ecrã Início com o nome do onboarding',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'display_name': 'Teste',
      'birth_year': 2000,
    });

    final testDb = await pumpApp(tester);

    expect(find.text('Início'), findsWidgets);
    expect(find.text('O teu ciclo'), findsOneWidget);
    expect(find.textContaining('Olá, Teste!'), findsOneWidget);

    await testDb.close();
  });

  testWidgets('Navega para o Diário pela barra inferior', (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_completed': true,
      'display_name': 'Teste',
      'birth_year': 2000,
    });

    final testDb = await pumpApp(tester);
    await tester.tap(find.text('Diário'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Fluxo'), findsOneWidget);

    await testDb.close();
  });

  testWidgets('Primeiro arranque mostra o onboarding', (tester) async {
    SharedPreferences.setMockInitialValues({});

    final testDb = await pumpApp(tester);

    expect(find.text('Bem-vinda ao Girls Health'), findsOneWidget);
    expect(find.text('Começar'), findsOneWidget);

    await testDb.close();
  });
}
