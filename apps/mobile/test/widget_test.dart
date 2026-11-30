import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:girls_health_mobile/main.dart';

void main() {
  testWidgets('Arranca no ecrã Início', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: GirlsHealthApp()),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Início'), findsWidgets);
    expect(find.text('O teu ciclo'), findsOneWidget);
  });
}
