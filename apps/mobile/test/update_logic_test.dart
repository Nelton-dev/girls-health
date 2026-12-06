import 'package:flutter_test/flutter_test.dart';

import 'package:girls_health_mobile/update/update_service.dart';

void main() {
  group('parseVersion', () {
    test('lê tag com build', () {
      final v = parseVersion('v1.2.3+7');
      expect(v, isNotNull);
      expect(v!.versionName, '1.2.3');
      expect(v.build, 7);
    });

    test('lê versão sem build', () {
      final v = parseVersion('1.0.2');
      expect(v, isNotNull);
      expect(v!.build, 0);
    });

    test('rejeita texto inválido', () {
      expect(parseVersion('release-final'), isNull);
    });
  });

  group('isNewerVersion', () {
    test('patch maior é atualização', () {
      expect(
        isNewerVersion(parseVersion('1.0.3+4')!, parseVersion('1.0.2+3')!),
        isTrue,
      );
    });

    test('mesma versão, build maior é atualização', () {
      expect(
        isNewerVersion(parseVersion('1.0.2+4')!, parseVersion('1.0.2+3')!),
        isTrue,
      );
    });

    test('versão igual não é atualização', () {
      expect(
        isNewerVersion(parseVersion('1.0.2+3')!, parseVersion('1.0.2+3')!),
        isFalse,
      );
    });

    test('versão anterior não é atualização', () {
      expect(
        isNewerVersion(parseVersion('1.0.1+2')!, parseVersion('1.0.2+3')!),
        isFalse,
      );
    });
  });
}
