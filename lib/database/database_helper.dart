
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('madanclean.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        service TEXT NOT NULL,
        address TEXT NOT NULL,
        booking_date TEXT NOT NULL,
        notes TEXT,
        status TEXT NOT NULL
      )
    ''');

    await _createUsersTable(db);
    await _createAddressesTable(db);
  }

  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createUsersTable(db);
    }

    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE bookings ADD COLUMN user_id INTEGER',
      );
    }

    if (oldVersion < 4) {
      await _createAddressesTable(db);
    }
  }

  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'pelanggan'
      )
    ''');
  }

  Future<void> _createAddressesTable(Database db) async {
    await db.execute('''
      CREATE TABLE addresses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        label TEXT NOT NULL,
        address TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(
      16,
      (_) => random.nextInt(256),
    );

    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }

  Future<int> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await instance.database;
    final salt = _generateSalt();
    final passwordHash = _hashPassword(password, salt);

    return await db.insert('users', {
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password_hash': passwordHash,
      'password_salt': salt,
      'role': 'pelanggan',
    });
  }

  Future<int> promoteUserToAdmin(String email) async {
    final db = await instance.database;

    return await db.update(
      'users',
      {'role': 'admin'},
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
  }

  Future<Map<String, dynamic>?> loginUser({
    required String email,
    required String password,
  }) async {
    final db = await instance.database;

    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (result.isEmpty) return null;

    final user = result.first;
    final salt = user['password_salt'] as String;
    final savedHash = user['password_hash'] as String;
    final enteredHash = _hashPassword(password, salt);

    if (savedHash != enteredHash) return null;

    return user;
  }

  // Memperbarui nama pengguna.
  Future<int> updateUser({
    required int id,
    required String name,
  }) async {
    final db = await instance.database;

    return await db.update(
      'users',
      {'name': name.trim()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Mengambil seluruh data pengguna untuk Admin.
  // Data password tidak disertakan.
  Future<List<Map<String, dynamic>>> getUsers() async {
    final db = await instance.database;

    return await db.query(
      'users',
      columns: [
        'id',
        'name',
        'email',
        'role',
      ],
      orderBy: 'id DESC',
    );
  }

  // Menambahkan alamat pelanggan.
  Future<int> addAddress({
    required int userId,
    required String label,
    required String address,
  }) async {
    final db = await instance.database;

    return await db.insert('addresses', {
      'user_id': userId,
      'label': label.trim(),
      'address': address.trim(),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // Mengambil alamat milik pelanggan.
  Future<List<Map<String, dynamic>>> getAddresses(
    int userId,
  ) async {
    final db = await instance.database;

    return await db.query(
      'addresses',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

  // Mengubah alamat pelanggan.
  Future<int> updateAddress({
    required int id,
    required int userId,
    required String label,
    required String address,
  }) async {
    final db = await instance.database;

    return await db.update(
      'addresses',
      {
        'label': label.trim(),
        'address': address.trim(),
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  // Menghapus alamat pelanggan.
  Future<int> deleteAddress({
    required int id,
    required int userId,
  }) async {
    final db = await instance.database;

    return await db.delete(
      'addresses',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  // Membuat pesanan pelanggan.
  Future<int> createBooking(Map<String, dynamic> booking) async {
    final db = await instance.database;

    return await db.insert(
      'bookings',
      booking,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Mengambil seluruh pesanan beserta identitas pelanggan untuk Admin.
  Future<List<Map<String, dynamic>>> getBookings() async {
    final db = await instance.database;

    return await db.rawQuery('''
      SELECT
        bookings.*,
        users.name AS customer_name,
        users.email AS customer_email
      FROM bookings
      LEFT JOIN users
        ON bookings.user_id = users.id
      ORDER BY bookings.id DESC
    ''');
  }

  // Mengambil pesanan milik satu pelanggan.
  Future<List<Map<String, dynamic>>> getBookingsByUser(
    int userId,
  ) async {
    final db = await instance.database;

    return await db.query(
      'bookings',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

  // Mengubah status pesanan oleh Admin.
  Future<int> updateBookingStatus(
    int id,
    String status,
  ) async {
    final db = await instance.database;

    return await db.update(
      'bookings',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Memperbarui informasi pesanan.
  Future<int> updateBooking(
    int id,
    Map<String, dynamic> booking,
  ) async {
    final db = await instance.database;

    return await db.update(
      'bookings',
      booking,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Menghapus pesanan.
  Future<int> deleteBooking(int id) async {
    final db = await instance.database;

    return await db.delete(
      'bookings',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
