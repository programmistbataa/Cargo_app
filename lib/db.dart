import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'rules.dart';

typedef DbRow = Map<String, Object?>;

class User {
  User(DbRow r)
      : id = r['id'] as int,
        name = r['name'] as String,
        isAdmin = r['role'] == 'admin';
  final int id;
  final String name;
  final bool isAdmin;
}

String hashPassword(String password, String salt) {
  List<int> bytes = utf8.encode('$salt$password');
  for (var i = 0; i < 10000; i++) {
    bytes = sha256.convert(bytes).bytes;
  }
  return base64Encode(bytes);
}

DbRow _userRow(String name, String phone, String password, String role) {
  final r = Random.secure();
  final salt = base64Encode(List.generate(16, (i) => r.nextInt(256)));
  return {
    'name': name,
    'phone': phone,
    'salt': salt,
    'hash': hashPassword(password, salt),
    'role': role,
  };
}

class Repo {
  Repo(this.db);
  final Database db;

  static Future<Repo> open() async => Repo(await openDatabase(
        join(await getDatabasesPath(), 'cargo.db'),
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, v) async {
          await db.execute('CREATE TABLE users(id INTEGER PRIMARY KEY, '
              'name TEXT NOT NULL, phone TEXT NOT NULL UNIQUE, '
              'salt TEXT NOT NULL, hash TEXT NOT NULL, role TEXT NOT NULL)');
          await db.execute('CREATE TABLE cargo(id INTEGER PRIMARY KEY, '
              'owner_id INTEGER NOT NULL REFERENCES users(id), '
              'track TEXT NOT NULL UNIQUE, description TEXT NOT NULL, '
              'status INTEGER NOT NULL, weight REAL, price INTEGER)');
          await db.execute('CREATE TABLE history(id INTEGER PRIMARY KEY, '
              'cargo_id INTEGER NOT NULL REFERENCES cargo(id) ON DELETE CASCADE, '
              'status INTEGER NOT NULL, at TEXT NOT NULL)');
          await db.insert(
              'users', _userRow('Админ', '99999999', 'admin123', 'admin'));
        },
      ));

  Future<User?> userById(int id) async {
    final r = await db.query('users', where: 'id = ?', whereArgs: [id]);
    return r.isEmpty ? null : User(r.first);
  }

  Future<User> login(String phone, String password) async {
    final r = await db.query('users', where: 'phone = ?', whereArgs: [phone]);
    if (r.isEmpty ||
        hashPassword(password, r.first['salt'] as String) != r.first['hash']) {
      throw 'Утас эсвэл нууц үг буруу';
    }
    return User(r.first);
  }

  Future<User> register(String name, String phone, String password) async {
    try {
      final id = await db.insert(
          'users', _userRow(name, phone, password, 'user'));
      return (await userById(id))!;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw 'Энэ утас бүртгэлтэй байна';
      rethrow;
    }
  }

  /// Хэрэглэгч зөвхөн өөрийнхөө ачааг авна.
  Future<List<DbRow>> list(User u, {int? id}) {
    final where = [if (!u.isAdmin) 'c.owner_id = ?', if (id != null) 'c.id = ?'];
    return db.rawQuery(
        'SELECT c.*, u.name, u.phone FROM cargo c JOIN users u ON u.id = c.owner_id '
        '${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} ORDER BY c.id DESC',
        [if (!u.isAdmin) u.id, if (id != null) id]);
  }

  Future<List<DbRow>> history(int cargoId) => db.query('history',
      where: 'cargo_id = ?', whereArgs: [cargoId], orderBy: 'id');

  /// id == null бол шинээр нэмнэ, эс бөгөөс засна.
  Future<void> save(User u, String track, String description, {int? id}) async {
    if (u.isAdmin) throw 'Админ ачаа нэмэх, засахгүй';
    final error = trackError(track) ?? requiredError(description);
    if (error != null) throw error;
    final values = <String, Object?>{
      'track': track.toUpperCase(),
      'description': description.trim(),
    };
    try {
      await db.transaction((t) async {
        if (id == null) {
          final newId = await t.insert('cargo',
              {...values, 'owner_id': u.id, 'status': Status.registered.index});
          await _log(t, newId, Status.registered);
        } else {
          final n = await t.update('cargo', values,
              where: 'id = ? AND owner_id = ? AND status = ?',
              whereArgs: [id, u.id, Status.registered.index]);
          if (n == 0) throw 'Засах боломжгүй';
        }
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) throw 'Трак код бүртгэлтэй байна';
      rethrow;
    }
  }

  Future<void> delete(User u, int id) async {
    final n = await db.delete('cargo',
        where: 'id = ? AND owner_id = ? AND status = ?',
        whereArgs: [id, u.id, Status.registered.index]);
    if (n == 0) throw 'Устгах боломжгүй';
  }

  Future<void> weigh(User u, int id, double kg) async {
    if (!u.isAdmin || !validWeight(kg)) throw 'Жин бүртгэх боломжгүй';
    final n = await db.update('cargo', {'weight': kg, 'price': price(kg)},
        where: 'id = ? AND status = ?',
        whereArgs: [id, Status.warehouse.index]);
    if (n == 0) throw 'Зөвхөн агуулахад жинлэнэ';
  }

  Future<void> advance(User u, int id) async {
    if (!u.isAdmin) throw 'Эрх хүрэхгүй';
    await db.transaction((t) async {
      final c = (await t.query('cargo', where: 'id = ?', whereArgs: [id])).first;
      final from = Status.values[c['status'] as int];
      final to = from.next;
      if (to == null) throw 'Эцсийн төлөвт байна';
      final error = advanceError(from, to, c['weight'] as double?);
      if (error != null) throw error;
      await t.update('cargo', {'status': to.index},
          where: 'id = ?', whereArgs: [id]);
      await _log(t, id, to);
    });
  }

  Future<void> _log(Transaction t, int id, Status s) => t.insert('history',
      {'cargo_id': id, 'status': s.index, 'at': DateTime.now().toIso8601String()});
}
