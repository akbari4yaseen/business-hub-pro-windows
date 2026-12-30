import 'package:sqflite/sqflite.dart';
import 'package:BusinessHubPro/core/utils/password_helper.dart';

class UserDao {
  final Database db;

  static const int _adminId = 1;
  static const String _adminUsername = 'Admin';

  UserDao(this.db);

  Future<bool> updatePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final currentHash = PasswordHelper.hash(currentPassword);
    final newHash = PasswordHelper.hash(newPassword);

    final rows = await db.update(
      'user',
      {'password': newHash},
      where: 'id = ? AND password = ?',
      whereArgs: [_adminId, currentHash],
    );

    return rows > 0;
  }

  Future<bool> validate(String password) async {
    final hash = PasswordHelper.hash(password);

    final result = await db.query(
      'user',
      columns: ['id'],
      where: 'username = ? AND password = ?',
      whereArgs: [_adminUsername, hash],
      limit: 1,
    );

    if (result.isEmpty) {
      return false;
    }

    await db.update(
      'user',
      {'is_logged_in': 1},
      where: 'id = ?',
      whereArgs: [_adminId],
    );

    return true;
  }

  Future<void> logout() async {
    await db.update(
      'user',
      {'is_logged_in': 0},
      where: 'id = ?',
      whereArgs: [_adminId],
    );
  }

  Future<bool> isLoggedIn() async {
    final result = await db.query(
      'user',
      columns: ['id'],
      where: 'id = ? AND is_logged_in = 1',
      whereArgs: [_adminId],
      limit: 1,
    );

    return result.isNotEmpty;
  }
}
