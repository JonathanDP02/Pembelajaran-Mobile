import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minggu_14/security/token_store.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test(
    'secure token store saves access and refresh tokens separately',
    () async {
      final store = SecureTokenStore();

      await store.save('access-test', 'refresh-test');

      expect(await store.readAccess(), 'access-test');
      expect(await store.readRefresh(), 'refresh-test');
    },
  );

  test('logout clears both secure tokens', () async {
    final store = SecureTokenStore();
    await store.save('access-test', 'refresh-test');

    await store.clear();

    expect(await store.readAccess(), isNull);
    expect(await store.readRefresh(), isNull);
  });
}
