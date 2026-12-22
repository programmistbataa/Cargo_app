import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../core/password_hasher.dart';

class AppDatabase {
  static Future<Database>? _db;
  static Future<Database> get instance => _db ??= _open();

  static Future<Database> _open() async {
    return openDatabase(
      join(await getDatabasesPath(), 'cargo.db'),
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _create,
    );
  }

  static Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        role TEXT NOT NULL CHECK(role IN ('customer','admin'))
      )''');
    await db.execute('''
      CREATE TABLE parcels(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        owner_id INTEGER NOT NULL REFERENCES users(id),
        track_code TEXT NOT NULL UNIQUE,
        description TEXT NOT NULL,
        status TEXT NOT NULL,
        weight REAL,
        price INTEGER
      )''');
    await db.execute('''
      CREATE TABLE status_history(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        parcel_id INTEGER NOT NULL REFERENCES parcels(id) ON DELETE CASCADE,
        status TEXT NOT NULL,
        changed_at TEXT NOT NULL
      )''');

    // Туршилтын админ
    final salt = newSalt();
    await db.insert('users', {
      'name': 'Админ',
      'phone': '99000000',
      'password_hash': hashPassword('admin123', salt),
      'salt': salt,
      'role': 'admin',
    });
  }
}
