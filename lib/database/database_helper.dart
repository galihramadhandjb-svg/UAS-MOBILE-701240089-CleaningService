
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
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        service TEXT NOT NULL,
        address TEXT NOT NULL,
        booking_date TEXT NOT NULL,
        notes TEXT,
        status TEXT NOT NULL
      )
    ''');
  }

  Future<int> createBooking(Map<String, dynamic> booking) async {
    final db = await instance.database;

    return await db.insert(
      'bookings',
      booking,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getBookings() async {
    final db = await instance.database;

    return await db.query(
      'bookings',
      orderBy: 'id DESC',
    );
  }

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

  Future<int> deleteBooking(int id) async {
    final db = await instance.database;

    return await db.delete(
      'bookings',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
