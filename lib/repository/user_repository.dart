import 'package:inventory_app/database/database_helper.dart';
import 'package:inventory_app/model/user_model.dart';

class UserRepository {
  static Future<int> insert(UserModel user) async {
    final db = await DatabaseHelper.instance.database;
    return db.insert('users', user.toMap());
  }

  static Future<UserModel?> findByEmail(String email) =>
      _findOne('email = ?', email);

  static Future<UserModel?> findById(int id) => _findOne('id = ?', id);

  static Future<UserModel?> _findOne(String where, Object value) async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query('users', where: where, whereArgs: [value]);
    return rows.isEmpty ? null : UserModel.fromMap(rows.first);
  }
}
