import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SQLiteHelper {
  static final SQLiteHelper instance = SQLiteHelper._init();
  static Database? _database;

  SQLiteHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('kalajogja_archives.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        fullname TEXT NOT NULL,
        profile_image TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE session (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        user_id INTEGER NOT NULL,
        is_logged_in INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
    CREATE TABLE transmisi (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      pengirim TEXT NOT NULL,
      pesan TEXT NOT NULL,
      waktu TEXT NOT NULL
    )
    ''');

    await db.execute('''
    CREATE TABLE tutorial (
      user_id INTEGER,
      screen TEXT,
      has_seen INTEGER,
      PRIMARY KEY (user_id, screen),
      FOREIGN KEY (user_id) REFERENCES users (id)
    )
    ''');
  }

  String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<bool> registerUser(
    String username,
    String password,
    String fullname,
  ) async {
    final db = await instance.database;
    final hashedPassword = _hashPassword(password);
    try {
      await db.insert('users', {
        'username': username,
        'password_hash': hashedPassword,
        'fullname': fullname,
        'profile_image': '',
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> loginUser(
    String username,
    String password,
  ) async {
    final db = await instance.database;
    final hashedPassword = _hashPassword(password);
    final result = await db.query(
      'users',
      where: 'username = ? AND password_hash = ?',
      whereArgs: [username, hashedPassword],
    );
    if (result.isNotEmpty) {
      final user = result.first;
      await _saveSession(user['id'] as int);
      return user;
    }
    return null;
  }

  Future<void> _saveSession(int userId) async {
    final db = await instance.database;
    await db.rawInsert(
      'INSERT OR REPLACE INTO session (id, user_id, is_logged_in) VALUES (?, ?, ?)',
      [1, userId, 1],
    );
  }

  Future<bool> checkSession() async {
    final db = await instance.database;
    final result = await db.query('session', where: 'id = ?', whereArgs: [1]);
    if (result.isNotEmpty) {
      return result.first['is_logged_in'] == 1;
    }
    return false;
  }

  Future<void> logout() async {
    final db = await instance.database;
    await db.update(
      'session',
      {'is_logged_in': 0},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<Map<String, dynamic>?> getActiveUser() async {
    final db = await instance.database;
    final session = await db.query('session', where: 'id = ?', whereArgs: [1]);
    if (session.isNotEmpty && session.first['is_logged_in'] == 1) {
      final userId = session.first['user_id'];
      final user = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );
      if (user.isNotEmpty) return user.first;
    }
    return null;
  }

  Future<void> updateProfileImage(int userId, String imagePath) async {
    final db = await instance.database;
    await db.update(
      'users',
      {'profile_image': imagePath},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<String> updateUserData(
    int userId,
    String fullname,
    String username,
    String? newPassword,
  ) async {
    final db = await instance.database;
    try {
      final checkUser = await db.query(
        'users',
        where: 'username = ? AND id != ?',
        whereArgs: [username, userId],
      );
      if (checkUser.isNotEmpty) {
        return 'Username sudah digunakan oleh pengguna lain.';
      }
      Map<String, dynamic> updateData = {
        'fullname': fullname,
        'username': username,
      };
      if (newPassword != null && newPassword.trim().isNotEmpty) {
        updateData['password_hash'] = _hashPassword(newPassword);
      }
      await db.update(
        'users',
        updateData,
        where: 'id = ?',
        whereArgs: [userId],
      );
      return 'success';
    } catch (e) {
      return 'Gagal memperbarui profil: $e';
    }
  }

  
  // FITUR CRUD TRANSMISI
  Future<void> insertTransmisi(
    String pengirim,
    String pesan,
    String waktu,
  ) async {
    final db = await instance.database;
    await db.insert('transmisi', {
      'pengirim': pengirim,
      'pesan': pesan,
      'waktu': waktu,
    });
  }

  Future<List<Map<String, dynamic>>> getTransmisi() async {
    final db = await instance.database;
    return await db.query('transmisi', orderBy: 'id DESC');
  }

  Future<void> updateTransmisi(
    int id,
    String pesanBaru,
    String waktuBaru,
  ) async {
    final db = await instance.database;
    await db.update(
      'transmisi',
      {'pesan': pesanBaru, 'waktu': waktuBaru},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTransmisi(int id) async {
    final db = await instance.database;
    await db.delete('transmisi', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> hasSeenTutorial(int userId, String screenName) async {
    final db = await instance.database;
    final result = await db.query(
      'tutorial',
      where: 'user_id = ? AND screen = ?',
      whereArgs: [userId, screenName],
    );
    return result.isNotEmpty && result.first['has_seen'] == 1;
  }

  Future<void> setTutorialSeen(int userId, String screenName) async {
    final db = await instance.database;
    await db.insert('tutorial', {
      'user_id': userId,
      'screen': screenName,
      'has_seen': 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
