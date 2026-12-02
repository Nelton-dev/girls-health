import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'package:girls_health_mobile/main.dart';
import 'package:girls_health_mobile/data/database.dart';
import 'package:girls_health_mobile/data/providers.dart';

void main() {
  testWidgets('Arranca no ecrã Início', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    
    final testDb = GirlsHealthDb.forTesting(NativeDatabase.memory());
    
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dbProvider.overrideWithValue(testDb),
        ],
        child: const GirlsHealthApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Início'), findsWidgets);
    expect(find.text('O teu ciclo'), findsOneWidget);
    
    await testDb.close();
  });
}
