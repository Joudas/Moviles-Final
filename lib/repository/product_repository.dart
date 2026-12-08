import 'package:inventory_app/database/database_helper.dart';
import 'package:inventory_app/model/product_model.dart';

class ProductRepository {
  static Future<int> insert(ProductModel product) async {
    final db = await DatabaseHelper.instance.database;
    return db.insert('products', product.toMap());
  }

  static Future<List<ProductModel>> getAll() async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('products', orderBy: 'id');
    return rows.map(ProductModel.fromMap).toList();
  }

  static Future<void> update(ProductModel product) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  static Future<void> delete(int id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}
