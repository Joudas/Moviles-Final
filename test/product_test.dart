import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/database/database_helper.dart';
import 'package:inventory_app/model/price.dart';
import 'package:inventory_app/model/product_model.dart';
import 'package:inventory_app/repository/product_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
    DatabaseHelper.databaseName = inMemoryDatabasePath;
  });

  tearDown(DatabaseHelper.instance.close);

  const keyboard = ProductModel(name: 'Keyboard', price: 45000, quantity: 12);

  test('insert and getAll return the stored product', () async {
    final id = await ProductRepository.insert(keyboard);

    final stored = (await ProductRepository.getAll()).single;

    expect(stored.id, id);
    expect(stored.name, 'Keyboard');
    expect(stored.price, 45000);
    expect(stored.quantity, 12);
  });

  test('update changes only the given product', () async {
    final id = await ProductRepository.insert(keyboard);
    await ProductRepository.insert(keyboard);

    await ProductRepository.update(
      ProductModel(id: id, name: 'Mouse', price: 25000.5, quantity: 3),
    );

    final products = await ProductRepository.getAll();
    expect(products.map((p) => p.name), unorderedEquals(['Mouse', 'Keyboard']));
    final updated = products.singleWhere((p) => p.id == id);
    expect(updated.price, 25000.5);
    expect(updated.quantity, 3);
  });

  test('delete removes only the given product', () async {
    final first = await ProductRepository.insert(keyboard);
    final second = await ProductRepository.insert(keyboard);

    await ProductRepository.delete(first);

    expect((await ProductRepository.getAll()).single.id, second);
  });

  test('parsePrice reads dots as thousands and a comma as decimal', () {
    expect(parsePrice('45000'), 45000);
    expect(parsePrice(' 45.000 '), 45000);
    expect(parsePrice('1.250,5'), 1250.5);
  });

  test('parsePrice rejects ambiguous or invalid text', () {
    for (final text in [
      '',
      'abc',
      '-5',
      '45.5',
      '4,555',
      '1.00.000',
      '1000000000000',
    ]) {
      expect(parsePrice(text), isNull, reason: text);
    }
  });

  test('formatPrice groups thousands and keeps decimals only if any', () {
    expect(formatPrice(45000), '45.000');
    expect(formatPrice(1250.5), '1.250,50');
    expect(formatPrice(0), '0');
  });
}
