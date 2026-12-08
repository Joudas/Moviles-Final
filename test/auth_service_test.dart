import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/database/database_helper.dart';
import 'package:inventory_app/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    DatabaseHelper.databaseName = inMemoryDatabasePath;
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(DatabaseHelper.instance.close);

  Future<String?> registerAna() =>
      AuthService.register('Ana', 'ana@mail.com', 'secret123');

  test('register stores a salted hash and starts a session', () async {
    expect(await registerAna(), isNull);

    final db = await DatabaseHelper.instance.database;
    final row = (await db.query('users')).single;
    expect(row['name'], 'Ana');
    expect(row['password_hash'], isNot(contains('secret123')));
    expect((await AuthService.currentUser())?.email, 'ana@mail.com');
  });

  test('register rejects an email already in use', () async {
    await registerAna();

    final error = await AuthService.register(
      'Eva',
      ' ANA@mail.com ',
      'other123',
    );

    expect(error, 'Ese correo ya está registrado.');
    final db = await DatabaseHelper.instance.database;
    expect(await db.query('users'), hasLength(1));
  });

  test('login accepts the right password', () async {
    await registerAna();
    await AuthService.logout();

    expect(await AuthService.login('Ana@mail.com', 'secret123'), isNull);
    expect((await AuthService.currentUser())?.name, 'Ana');
  });

  test('login rejects a wrong password or unknown email', () async {
    await registerAna();
    await AuthService.logout();
    const message = 'Correo o contraseña incorrectos.';

    expect(await AuthService.login('ana@mail.com', 'wrong'), message);
    expect(await AuthService.login('eva@mail.com', 'secret123'), message);
    expect(await AuthService.currentUser(), isNull);
  });

  test('logout ends the session', () async {
    await registerAna();

    await AuthService.logout();

    expect(await AuthService.currentUser(), isNull);
  });
}
