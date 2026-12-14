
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
    if (_database != null) {
      await _ensureDefaultAdmin(_database!);
      return _database!;
    }

    _database = await _initDB('madanclean.db');

    await _ensureDefaultAdmin(_database!);

    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 9,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // ==========================================
  // MEMBUAT DATABASE
  // ==========================================

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        service TEXT NOT NULL,
        address TEXT NOT NULL,
        booking_date TEXT NOT NULL,
        notes TEXT,
        status TEXT NOT NULL,
        price INTEGER,
        original_price INTEGER,
        discount_amount INTEGER DEFAULT 0,
        discount_percent INTEGER DEFAULT 0,
        promo_id INTEGER
      )
    ''');

    await _createUsersTable(db);
    await _createAddressesTable(db);
    await _createServicesTable(db);
    await _createPromosTable(db);
    await _createNotificationsTable(db);
    await _createReviewsTable(db);

    await _seedDefaultServices(db);
  }

  // ==========================================
  // MIGRASI DATABASE
  // ==========================================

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

    if (oldVersion < 5) {
      await _createServicesTable(db);
      await _seedDefaultServices(db);
    }

    if (oldVersion < 6) {
      await db.execute(
        'ALTER TABLE bookings ADD COLUMN price INTEGER',
      );
    }

    if (oldVersion < 7) {
      await _createPromosTable(db);
    }

    if (oldVersion < 8) {
      await db.execute(
        'ALTER TABLE bookings ADD COLUMN original_price INTEGER',
      );

      await db.execute(
        'ALTER TABLE bookings ADD COLUMN discount_amount INTEGER DEFAULT 0',
      );

      await db.execute(
        'ALTER TABLE bookings ADD COLUMN discount_percent INTEGER DEFAULT 0',
      );

      await db.execute(
        'ALTER TABLE bookings ADD COLUMN promo_id INTEGER',
      );
    }

    if (oldVersion < 9) {
      await _createNotificationsTable(db);
      await _createReviewsTable(db);
    }
  }

  // ==========================================
  // TABEL PENGGUNA
  // ==========================================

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

  // ==========================================
  // TABEL ALAMAT
  // ==========================================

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

  // ==========================================
  // TABEL LAYANAN
  // ==========================================

  Future<void> _createServicesTable(Database db) async {
    await db.execute('''
      CREATE TABLE services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price INTEGER NOT NULL,
        icon TEXT NOT NULL
      )
    ''');
  }

  // ==========================================
  // TABEL PROMO
  // ==========================================

  Future<void> _createPromosTable(Database db) async {
    await db.execute('''
      CREATE TABLE promos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        discount_percent INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // ==========================================
  // TABEL NOTIFIKASI
  // ==========================================

  Future<void> _createNotificationsTable(Database db) async {
    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        type TEXT NOT NULL,
        booking_id INTEGER,
        recipient_role TEXT NOT NULL DEFAULT 'admin',
        recipient_user_id INTEGER,
        is_read INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // ==========================================
  // TABEL RATING DAN ULASAN
  // ==========================================

  Future<void> _createReviewsTable(Database db) async {
    await db.execute('''
      CREATE TABLE reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_id INTEGER NOT NULL UNIQUE,
        user_id INTEGER NOT NULL,
        rating INTEGER NOT NULL,
        review TEXT,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // ==========================================
  // DATA LAYANAN AWAL
  // ==========================================

  Future<void> _seedDefaultServices(Database db) async {
    final services = [
      {
        'name': 'Cleaning Rumah',
        'description': 'Membersihkan seluruh area rumah.',
        'price': 150000,
        'icon': 'home',
      },
      {
        'name': 'Cleaning Kamar',
        'description': 'Membersihkan dan merapikan kamar.',
        'price': 75000,
        'icon': 'bed',
      },
      {
        'name': 'Cleaning Sofa',
        'description': 'Membersihkan sofa dan kursi.',
        'price': 100000,
        'icon': 'chair',
      },
      {
        'name': 'Cleaning Kamar Mandi',
        'description': 'Membersihkan area kamar mandi.',
        'price': 85000,
        'icon': 'bath',
      },
      {
        'name': 'Deep Cleaning',
        'description': 'Pembersihan menyeluruh.',
        'price': 250000,
        'icon': 'cleaning',
      },
    ];

    for (final service in services) {
      await db.insert(
        'services',
        service,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  // ==========================================
  // KEAMANAN PASSWORD
  // ==========================================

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

  // ==========================================
  // ADMIN DEFAULT OTOMATIS
  // ==========================================

  Future<void> _ensureDefaultAdmin(Database db) async {
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: ['admin@gmail.com'],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return;
    }

    const email = 'admin@gmail.com';
    const password = '123123123';

    final salt = _generateSalt();
    final passwordHash = _hashPassword(password, salt);

    await db.insert('users', {
      'name': 'Administrator',
      'email': email,
      'password_hash': passwordHash,
      'password_salt': salt,
      'role': 'admin',
    });
  }

  // ==========================================
  // REGISTRASI PENGGUNA
  // ==========================================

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

  // ==========================================
  // TAMBAH PENGGUNA OLEH ADMIN
  // ==========================================

  Future<int> addUser({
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

  // ==========================================
  // PROMOSI AKUN MENJADI ADMIN
  // ==========================================

  Future<int> promoteUserToAdmin(String email) async {
    final db = await instance.database;

    return await db.update(
      'users',
      {'role': 'admin'},
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
  }

  // ==========================================
  // LOGIN
  // ==========================================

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

  // ==========================================
  // EDIT PENGGUNA
  // ==========================================

  Future<int> updateUser({
    required int id,
    required String name,
    String? email,
  }) async {
    final db = await instance.database;

    final Map<String, dynamic> values = {
      'name': name.trim(),
    };

    if (email != null) {
      values['email'] = email.trim().toLowerCase();
    }

    return await db.update(
      'users',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==========================================
  // AMBIL SELURUH PENGGUNA
  // ==========================================

  Future<List<Map<String, dynamic>>> getUsers() async {
    final db = await instance.database;

    return await db.query(
      'users',
      columns: ['id', 'name', 'email', 'role'],
      orderBy: 'id DESC',
    );
  }

  // ==========================================
  // HAPUS PENGGUNA
  // ==========================================

  Future<int> deleteUser(int id) async {
    final db = await instance.database;

    return await db.transaction((txn) async {
      final result = await txn.query(
        'users',
        columns: ['role'],
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (result.isEmpty) return 0;

      if (result.first['role'] == 'admin') {
        return 0;
      }

      await txn.update(
        'bookings',
        {'user_id': null},
        where: 'user_id = ?',
        whereArgs: [id],
      );

      await txn.delete(
        'addresses',
        where: 'user_id = ?',
        whereArgs: [id],
      );

      return await txn.delete(
        'users',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  // ==========================================
  // MANAJEMEN LAYANAN
  // ==========================================

  Future<int> addService({
    required String name,
    required String description,
    required int price,
    String icon = 'cleaning',
  }) async {
    final db = await instance.database;

    return await db.insert('services', {
      'name': name.trim(),
      'description': description.trim(),
      'price': price,
      'icon': icon,
    });
  }

  Future<List<Map<String, dynamic>>> getServices() async {
    final db = await instance.database;

    return await db.query(
      'services',
      orderBy: 'id DESC',
    );
  }

  Future<int> updateService({
    required int id,
    required String name,
    required String description,
    required int price,
    String icon = 'cleaning',
  }) async {
    final db = await instance.database;

    return await db.update(
      'services',
      {
        'name': name.trim(),
        'description': description.trim(),
        'price': price,
        'icon': icon,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteService(int id) async {
    final db = await instance.database;

    return await db.delete(
      'services',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==========================================
  // MANAJEMEN PROMO
  // ==========================================

  Future<int> addPromo({
    required String name,
    required String description,
    required int discountPercent,
    bool isActive = true,
  }) async {
    final db = await instance.database;

    if (discountPercent < 1 || discountPercent > 100) {
      throw ArgumentError(
        'Diskon harus antara 1 sampai 100 persen.',
      );
    }

    return await db.insert('promos', {
      'name': name.trim(),
      'description': description.trim(),
      'discount_percent': discountPercent,
      'is_active': isActive ? 1 : 0,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getPromos() async {
    final db = await instance.database;

    return await db.query(
      'promos',
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getActivePromos() async {
    final db = await instance.database;

    return await db.query(
      'promos',
      where: 'is_active = ?',
      whereArgs: [1],
      orderBy: 'id DESC',
    );
  }

  Future<int> updatePromo({
    required int id,
    required String name,
    required String description,
    required int discountPercent,
  }) async {
    final db = await instance.database;

    if (discountPercent < 1 || discountPercent > 100) {
      throw ArgumentError(
        'Diskon harus antara 1 sampai 100 persen.',
      );
    }

    return await db.update(
      'promos',
      {
        'name': name.trim(),
        'description': description.trim(),
        'discount_percent': discountPercent,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updatePromoStatus(int id, bool isActive) async {
    final db = await instance.database;

    return await db.update(
      'promos',
      {
        'is_active': isActive ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deletePromo(int id) async {
    final db = await instance.database;

    return await db.delete(
      'promos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==========================================
  // MANAJEMEN ALAMAT
  // ==========================================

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

  Future<List<Map<String, dynamic>>> getAddresses(int userId) async {
    final db = await instance.database;

    return await db.query(
      'addresses',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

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

  // ==========================================
  // MEMBUAT PESANAN + MENGGUNAKAN PROMO
  // + NOTIFIKASI ADMIN
  // ==========================================

  Future<int> createBooking(Map<String, dynamic> booking) async {
    final db = await instance.database;

    return await db.transaction((txn) async {
      final bookingData = Map<String, dynamic>.from(booking);

      final serviceResult = await txn.query(
        'services',
        columns: ['price'],
        where: 'name = ?',
        whereArgs: [bookingData['service']],
        limit: 1,
      );

      if (serviceResult.isEmpty) {
        throw Exception('Layanan tidak ditemukan.');
      }

      final originalPrice =
          (serviceResult.first['price'] as num).toInt();

      int discountPercent = 0;
      int discountAmount = 0;
      int? promoId;

      if (bookingData['promo_id'] != null) {
        promoId = (bookingData['promo_id'] as num).toInt();

        final promoResult = await txn.query(
          'promos',
          where: 'id = ? AND is_active = ?',
          whereArgs: [promoId, 1],
          limit: 1,
        );

        if (promoResult.isEmpty) {
          throw Exception(
            'Promo sudah tidak aktif atau tidak tersedia.',
          );
        }

        discountPercent =
            (promoResult.first['discount_percent'] as num).toInt();

        if (discountPercent < 1 || discountPercent > 100) {
          throw Exception('Persentase promo tidak valid.');
        }

        discountAmount =
            (originalPrice * discountPercent / 100).round();
      }

      final finalPrice = originalPrice - discountAmount;

      bookingData['original_price'] = originalPrice;
      bookingData['discount_amount'] = discountAmount;
      bookingData['discount_percent'] = discountPercent;
      bookingData['promo_id'] = promoId;
      bookingData['price'] = finalPrice;

      final bookingId = await txn.insert(
        'bookings',
        bookingData,
      );

      await txn.insert('notifications', {
        'title': 'Pesanan Baru!',
        'message':
            'Pesanan ${bookingData['service']} telah masuk.',
        'type': 'new_booking',
        'booking_id': bookingId,
        'recipient_role': 'admin',
        'is_read': 0,
        'created_at': DateTime.now().toIso8601String(),
      });

      return bookingId;
    });
  }

  // ==========================================
  // AMBIL SELURUH PESANAN
  // ==========================================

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

  // ==========================================
  // AMBIL PESANAN BERDASARKAN PENGGUNA
  // ==========================================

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

  // ==========================================
  // UBAH STATUS PESANAN + NOTIFIKASI PELANGGAN
  // ==========================================

  Future<int> updateBookingStatus(int id, String status) async {
    final db = await instance.database;

    return await db.transaction((txn) async {
      final result = await txn.query(
        'bookings',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (result.isEmpty) return 0;

      final booking = result.first;

      final updated = await txn.update(
        'bookings',
        {'status': status},
        where: 'id = ?',
        whereArgs: [id],
      );

      final userId = booking['user_id'];

      if (userId != null) {
        await txn.insert('notifications', {
          'title': 'Status Pesanan Diperbarui',
          'message':
              'Pesanan ${booking['service']} sekarang berstatus $status.',
          'type': 'booking_status',
          'booking_id': id,
          'recipient_role': 'pelanggan',
          'recipient_user_id': userId,
          'is_read': 0,
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      return updated;
    });
  }

  // ==========================================
  // EDIT PESANAN
  // ==========================================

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

  // ==========================================
  // HAPUS PESANAN
  // ==========================================

  Future<int> deleteBooking(int id) async {
    final db = await instance.database;

    return await db.delete(
      'bookings',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==========================================
  // MANAJEMEN NOTIFIKASI
  // ==========================================

  Future<List<Map<String, dynamic>>> getAdminNotifications() async {
    final db = await instance.database;

    return await db.query(
      'notifications',
      where: 'recipient_role = ?',
      whereArgs: ['admin'],
      orderBy: 'id DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getUserNotifications(
    int userId,
  ) async {
    final db = await instance.database;

    return await db.query(
      'notifications',
      where: 'recipient_user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

  Future<int> getUnreadAdminNotificationsCount() async {
    final db = await instance.database;

    final result = await db.rawQuery('''
      SELECT COUNT(*) AS total
      FROM notifications
      WHERE recipient_role = 'admin'
      AND is_read = 0
    ''');

    return (result.first['total'] as num).toInt();
  }

  Future<int> getUnreadUserNotificationsCount(int userId) async {
    final db = await instance.database;

    final result = await db.rawQuery('''
      SELECT COUNT(*) AS total
      FROM notifications
      WHERE recipient_user_id = ?
      AND is_read = 0
    ''', [userId]);

    return (result.first['total'] as num).toInt();
  }

  Future<int> markNotificationAsRead(int id) async {
    final db = await instance.database;

    return await db.update(
      'notifications',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> markAllAdminNotificationsAsRead() async {
    final db = await instance.database;

    return await db.update(
      'notifications',
      {'is_read': 1},
      where: 'recipient_role = ?',
      whereArgs: ['admin'],
    );
  }

  Future<int> markAllUserNotificationsAsRead(int userId) async {
    final db = await instance.database;

    return await db.update(
      'notifications',
      {'is_read': 1},
      where: 'recipient_user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> deleteNotification(int id) async {
    final db = await instance.database;

    return await db.delete(
      'notifications',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==========================================
  // RATING DAN ULASAN
  // ==========================================

  Future<int> addReview({
    required int bookingId,
    required int userId,
    required int rating,
    String review = '',
  }) async {
    final db = await instance.database;

    if (rating < 1 || rating > 5) {
      throw ArgumentError('Rating harus antara 1 sampai 5.');
    }

    return await db.transaction((txn) async {
      final bookingResult = await txn.query(
        'bookings',
        where: 'id = ? AND user_id = ?',
        whereArgs: [bookingId, userId],
        limit: 1,
      );

      if (bookingResult.isEmpty) {
        throw Exception('Pesanan tidak ditemukan.');
      }

      final booking = bookingResult.first;

      if (booking['status'].toString().toLowerCase().trim() !=
          'selesai') {
        throw Exception(
          'Ulasan hanya bisa diberikan setelah pesanan selesai.',
        );
      }

      final existingReview = await txn.query(
        'reviews',
        where: 'booking_id = ?',
        whereArgs: [bookingId],
        limit: 1,
      );

      if (existingReview.isNotEmpty) {
        throw Exception('Pesanan ini sudah memiliki ulasan.');
      }

      final reviewId = await txn.insert('reviews', {
        'booking_id': bookingId,
        'user_id': userId,
        'rating': rating,
        'review': review.trim(),
        'created_at': DateTime.now().toIso8601String(),
      });

      await txn.insert('notifications', {
        'title': 'Ulasan Baru!',
        'message':
            'Pelanggan memberikan rating $rating bintang untuk pesanan ${booking['service']}.',
        'type': 'new_review',
        'booking_id': bookingId,
        'recipient_role': 'admin',
        'is_read': 0,
        'created_at': DateTime.now().toIso8601String(),
      });

      return reviewId;
    });
  }

  Future<List<Map<String, dynamic>>> getReviews() async {
    final db = await instance.database;

    return await db.rawQuery('''
      SELECT
        reviews.*,
        users.name AS customer_name,
        bookings.service AS service_name
      FROM reviews
      LEFT JOIN users
        ON reviews.user_id = users.id
      LEFT JOIN bookings
        ON reviews.booking_id = bookings.id
      ORDER BY reviews.id DESC
    ''');
  }

  Future<List<Map<String, dynamic>>> getReviewsByUser(
    int userId,
  ) async {
    final db = await instance.database;

    return await db.query(
      'reviews',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

  Future<bool> hasReviewed(int bookingId) async {
    final db = await instance.database;

    final result = await db.query(
      'reviews',
      where: 'booking_id = ?',
      whereArgs: [bookingId],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<double> getAverageRating() async {
    final db = await instance.database;

    final result = await db.rawQuery('''
      SELECT AVG(rating) AS average_rating
      FROM reviews
    ''');

    final average = result.first['average_rating'];

    return average == null ? 0.0 : (average as num).toDouble();
  }

  // ==========================================
  // LAPORAN PESANAN DAN PENDAPATAN
  // ==========================================

  Future<Map<String, dynamic>> getBookingReportSummary() async {
    final db = await instance.database;

    final result = await db.rawQuery('''
      SELECT
        COUNT(*) AS total_pesanan,

        SUM(
          CASE
            WHEN LOWER(TRIM(status)) = 'menunggu'
            THEN 1 ELSE 0
          END
        ) AS menunggu,

        SUM(
          CASE
            WHEN LOWER(TRIM(status)) = 'diproses'
            THEN 1 ELSE 0
          END
        ) AS diproses,

        SUM(
          CASE
            WHEN LOWER(TRIM(status)) = 'selesai'
            THEN 1 ELSE 0
          END
        ) AS selesai,

        SUM(
          CASE
            WHEN LOWER(TRIM(status)) IN ('ditolak', 'dibatalkan')
            THEN 1 ELSE 0
          END
        ) AS dibatalkan,

        SUM(
          CASE
            WHEN LOWER(TRIM(status)) = 'selesai'
            THEN COALESCE(price, 0)
            ELSE 0
          END
        ) AS total_pendapatan

      FROM bookings
    ''');

    return result.first;
  }

  Future<List<Map<String, dynamic>>> getBookingReportHistory() async {
    final db = await instance.database;

    return await db.rawQuery('''
      SELECT
        bookings.id,
        bookings.service,
        bookings.booking_date,
        bookings.status,
        bookings.price,
        bookings.original_price,
        bookings.discount_amount,
        bookings.discount_percent,
        bookings.promo_id,
        bookings.address,
        users.name AS customer_name

      FROM bookings

      LEFT JOIN users
        ON bookings.user_id = users.id

      ORDER BY bookings.id DESC
    ''');
  }

  Future<List<Map<String, dynamic>>> getBookingReportByDate() async {
    final db = await instance.database;

    return await db.rawQuery('''
      SELECT
        booking_date,
        COUNT(*) AS total_pesanan,

        SUM(
          CASE
            WHEN LOWER(TRIM(status)) = 'selesai'
            THEN 1 ELSE 0
          END
        ) AS pesanan_selesai,

        SUM(
          CASE
            WHEN LOWER(TRIM(status)) = 'selesai'
            THEN COALESCE(price, 0)
            ELSE 0
          END
        ) AS pendapatan

      FROM bookings

      GROUP BY booking_date

      ORDER BY booking_date DESC
    ''');
  }
}
