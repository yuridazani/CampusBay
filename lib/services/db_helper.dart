import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('campusbay.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Tambah kolom image_path ke tabel products yang sudah ada
      await db.execute('ALTER TABLE products ADD COLUMN image_path TEXT');
    }
  }

  Future _createDB(Database db, int version) async {
    // Tabel Users untuk login
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        name TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Tabel Products untuk listing barang
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        price INTEGER NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        campus TEXT NOT NULL,
        seller_name TEXT NOT NULL,
        seller_email TEXT NOT NULL,
        image_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Insert dummy user untuk testing
    await db.insert('users', {
      'email': 'student@ui.ac.id',
      'password': '12345678',
      'name': 'Budi Santoso',
      'created_at': DateTime.now().toIso8601String(),
    });

    // Insert dummy products
    final dummyProducts = [
      {
        'title': 'Macbook Air M1 2020',
        'price': 10500000,
        'category': 'Elektronik',
        'description':
            'Dijual santai karena mau upgrade ke Pro. Battery health 90%',
        'campus': 'Fasilkom UI',
        'seller_name': 'Budi Santoso',
        'seller_email': 'student@ui.ac.id',
        'created_at': DateTime.now().toIso8601String(),
        'image_path': 'assets/images/macbook.png',
      },
      {
        'title': 'Buku Algoritma Lengkap',
        'price': 75000,
        'category': 'Buku',
        'description': 'Buku kuliah semester 2, kondisi masih bagus',
        'campus': 'Teknik UI',
        'seller_name': 'Siti Aminah',
        'seller_email': 'siti@ui.ac.id',
        'created_at': DateTime.now().toIso8601String(),
        'image_path': 'assets/images/buku.png',
      },
      {
        'title': 'Kemeja Flanel Kotak-kotak',
        'price': 50000,
        'category': 'Fashion',
        'description': 'Beli kemarin, ternyata kekecilan. Baru pakai 1x',
        'campus': 'FEB UI',
        'seller_name': 'Ahmad Rizki',
        'seller_email': 'ahmad@ui.ac.id',
        'created_at': DateTime.now().toIso8601String(),
        'image_path': 'assets/images/kemeja.png',
      },
      {
        'title': 'Meja Belajar Lipat',
        'price': 150000,
        'category': 'Perabot',
        'description': 'Meja lipat portable, cocok untuk kos-kosan',
        'campus': 'Psikologi UI',
        'seller_name': 'Dewi Lestari',
        'seller_email': 'dewi@ui.ac.id',
        'created_at': DateTime.now().toIso8601String(),
        'image_path': 'assets/images/meja.png',
      },
    ];

    for (var product in dummyProducts) {
      await db.insert('products', product);
    }
  }

  // === USER METHODS ===
  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<int> registerUser(String email, String password, String name) async {
    final db = await database;
    return await db.insert('users', {
      'email': email,
      'password': password,
      'name': name,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<int> updateUser(int id, String name, String email) async {
    final db = await database;
    return await db.update(
      'users',
      {'name': name, 'email': email},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // === PRODUCT METHODS ===
  Future<List<Map<String, dynamic>>> getAllProducts() async {
    final db = await database;
    return await db.query('products', orderBy: 'created_at DESC');
  }

  Future<List<Map<String, dynamic>>> getProductsByCategory(
    String category,
  ) async {
    final db = await database;
    return await db.query(
      'products',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'created_at DESC',
    );
  }

  Future<int> insertProduct(Map<String, dynamic> product) async {
    final db = await database;
    return await db.insert('products', product);
  }

  Future<Map<String, dynamic>?> getProductById(int id) async {
    final db = await database;
    final result = await db.query('products', where: 'id = ?', whereArgs: [id]);

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  // Mengambil produk milik user tertentu
  Future<List<Map<String, dynamic>>> getProductsByEmail(String email) async {
    final db = await database;
    return await db.query(
      'products',
      where: 'seller_email = ?',
      whereArgs: [email],
      orderBy: 'created_at DESC',
    );
  }

  // Fungsi untuk menghapus produk (sudah ada sebelumnya)
  Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // --- TAMBAHKAN FUNGSI INI ---
  // Fungsi untuk memperbarui data produk
  Future<int> updateProduct(Map<String, dynamic> productData) async {
    final db = await database;
    int id = productData['id']; // Pastikan ID ada dalam map
    return await db.update(
      'products',
      productData,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
