import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';
import 'package:openfoodfacts/openfoodfacts.dart' as off;

/// Model for a scanned product record
class ScannedProductRecord {
  final int? id;
  final String barcode;
  final String productName;
  final String? brand;
  final String? imageUrl;
  final String nutrientsJson; // Store nutrients as JSON
  final String? ingredientsText;
  final double healthScore;
  final DateTime scannedAt;

  /// Amount eaten, in grams. Defaults to 100 g until the user can enter
  /// their own amount (all nutrients are stored per 100 g).
  final double servingGrams;
  
  ScannedProductRecord({
    this.id,
    required this.barcode,
    required this.productName,
    this.brand,
    this.imageUrl,
    required this.nutrientsJson,
    this.ingredientsText,
    required this.healthScore,
    required this.scannedAt,
    this.servingGrams = 100,
  });

  /// Calories for the logged amount (nutrients are per 100 g).
  double get calories {
    final kcal = (getNutrients()['energyKCal'] as num?)?.toDouble() ?? 0;
    return kcal * servingGrams / 100.0;
  }
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'barcode': barcode,
      'product_name': productName,
      'brand': brand,
      'image_url': imageUrl,
      'nutrients_json': nutrientsJson,
      'ingredients_text': ingredientsText,
      'health_score': healthScore,
      'scanned_at': scannedAt.toIso8601String(),
      'serving_grams': servingGrams,
    };
  }
  
  factory ScannedProductRecord.fromMap(Map<String, dynamic> map) {
    return ScannedProductRecord(
      id: map['id'] as int?,
      barcode: map['barcode'] as String,
      productName: map['product_name'] as String,
      brand: map['brand'] as String?,
      imageUrl: map['image_url'] as String?,
      nutrientsJson: map['nutrients_json'] as String,
      ingredientsText: map['ingredients_text'] as String?,
      healthScore: map['health_score'] as double,
      scannedAt: DateTime.parse(map['scanned_at'] as String),
      servingGrams: (map['serving_grams'] as num?)?.toDouble() ?? 100,
    );
  }
  
  /// Create a ScannedProductRecord from an OpenFoodFacts Product
  factory ScannedProductRecord.fromProduct(
    off.Product product,
    double healthScore,
  ) {
    // Convert nutrients to JSON
    final nutrientsJson = json.encode({
      'energyKCal': product.nutriments?.getValue(off.Nutrient.energyKCal, off.PerSize.oneHundredGrams),
      'proteins': product.nutriments?.getValue(off.Nutrient.proteins, off.PerSize.oneHundredGrams),
      'carbohydrates': product.nutriments?.getValue(off.Nutrient.carbohydrates, off.PerSize.oneHundredGrams),
      'fat': product.nutriments?.getValue(off.Nutrient.fat, off.PerSize.oneHundredGrams),
      'fiber': product.nutriments?.getValue(off.Nutrient.fiber, off.PerSize.oneHundredGrams),
      'sugars': product.nutriments?.getValue(off.Nutrient.sugars, off.PerSize.oneHundredGrams),
      'sodium': product.nutriments?.getValue(off.Nutrient.sodium, off.PerSize.oneHundredGrams),
    });
    
    return ScannedProductRecord(
      barcode: product.barcode ?? 'unknown',
      productName: product.productName ?? 'Unknown Product',
      brand: product.brands,
      imageUrl: product.imageFrontSmallUrl ?? product.imageFrontUrl,
      nutrientsJson: nutrientsJson,
      ingredientsText: product.ingredientsText,
      healthScore: healthScore,
      scannedAt: DateTime.now(),
    );
  }
  
  /// Get nutrients as a map
  Map<String, dynamic> getNutrients() {
    try {
      return json.decode(nutrientsJson) as Map<String, dynamic>;
    } catch (e) {
      return {};
    }
  }
}

/// Database helper for managing scanned products
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;
  
  factory DatabaseHelper() => _instance;
  
  DatabaseHelper._internal();
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'salud.db');
    
    print('Database path: $path');
    
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE scanned_products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        barcode TEXT NOT NULL,
        product_name TEXT NOT NULL,
        brand TEXT,
        image_url TEXT,
        nutrients_json TEXT NOT NULL,
        ingredients_text TEXT,
        health_score REAL NOT NULL,
        scanned_at TEXT NOT NULL,
        serving_grams REAL NOT NULL DEFAULT 100
      )
    ''');
    
    // Create index on barcode for faster lookups
    await db.execute('''
      CREATE INDEX idx_barcode ON scanned_products(barcode)
    ''');
    
    // Create index on scanned_at for faster time-based queries
    await db.execute('''
      CREATE INDEX idx_scanned_at ON scanned_products(scanned_at DESC)
    ''');
    
    print('Database tables created successfully');
  }
  
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE scanned_products ADD COLUMN serving_grams REAL NOT NULL DEFAULT 100',
      );
    }
  }

  /// Insert a new scanned product
  Future<int> insertScan(ScannedProductRecord record) async {
    final db = await database;
    final id = await db.insert(
      'scanned_products',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    print('Inserted scan with ID: $id');
    return id;
  }
  
  /// Get all scanned products ordered by most recent
  Future<List<ScannedProductRecord>> getAllScans() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scanned_products',
      orderBy: 'scanned_at DESC',
    );
    
    return List.generate(maps.length, (i) {
      return ScannedProductRecord.fromMap(maps[i]);
    });
  }
  
  /// Get total number of scans
  Future<int> getTotalScans() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM scanned_products');
    return Sqflite.firstIntValue(result) ?? 0;
  }
  
  /// Get number of unique products scanned
  Future<int> getUniqueProductCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(DISTINCT barcode) as count FROM scanned_products');
    return Sqflite.firstIntValue(result) ?? 0;
  }
  
  /// Get scans for a specific barcode
  Future<List<ScannedProductRecord>> getScansByBarcode(String barcode) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scanned_products',
      where: 'barcode = ?',
      whereArgs: [barcode],
      orderBy: 'scanned_at DESC',
    );
    
    return List.generate(maps.length, (i) {
      return ScannedProductRecord.fromMap(maps[i]);
    });
  }
  
  /// Check if a product has been scanned before
  Future<bool> hasBeenScanned(String barcode) async {
    final db = await database;
    final result = await db.query(
      'scanned_products',
      where: 'barcode = ?',
      whereArgs: [barcode],
      limit: 1,
    );
    return result.isNotEmpty;
  }
  
  /// Get the last scan of a specific product
  Future<ScannedProductRecord?> getLastScan(String barcode) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'scanned_products',
      where: 'barcode = ?',
      whereArgs: [barcode],
      orderBy: 'scanned_at DESC',
      limit: 1,
    );
    
    if (maps.isEmpty) return null;
    return ScannedProductRecord.fromMap(maps[0]);
  }
  
  /// Delete a specific scan
  Future<int> deleteScan(int id) async {
    final db = await database;
    return await db.delete(
      'scanned_products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  
  /// Delete all scans for a specific barcode
  Future<int> deleteAllScansForBarcode(String barcode) async {
    final db = await database;
    return await db.delete(
      'scanned_products',
      where: 'barcode = ?',
      whereArgs: [barcode],
    );
  }
  
  /// Clear all scans
  Future<int> clearAllScans() async {
    final db = await database;
    return await db.delete('scanned_products');
  }
  
  /// Get scans from the last N days
  Future<List<ScannedProductRecord>> getRecentScans(int days) async {
    final db = await database;
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    final List<Map<String, dynamic>> maps = await db.query(
      'scanned_products',
      where: 'scanned_at >= ?',
      whereArgs: [cutoffDate.toIso8601String()],
      orderBy: 'scanned_at DESC',
    );
    
    return List.generate(maps.length, (i) {
      return ScannedProductRecord.fromMap(maps[i]);
    });
  }
  
  /// Get average health score
  Future<double> getAverageHealthScore() async {
    final db = await database;
    final result = await db.rawQuery('SELECT AVG(health_score) as avg FROM scanned_products');
    final avg = result[0]['avg'];
    return avg != null ? (avg as num).toDouble() : 0.0;
  }
  
  static String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// All scans logged on the given local calendar day, oldest first.
  Future<List<ScannedProductRecord>> getScansForDay(DateTime day) async {
    final db = await database;
    // scanned_at is a local ISO-8601 string, so its first 10 chars are the local date.
    final maps = await db.query(
      'scanned_products',
      where: 'substr(scanned_at, 1, 10) = ?',
      whereArgs: [_dayKey(day)],
      orderBy: 'scanned_at ASC',
    );
    return maps.map(ScannedProductRecord.fromMap).toList();
  }

  /// Every local calendar day (midnight) that has at least one scan.
  Future<Set<DateTime>> getLoggedDays() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT DISTINCT substr(scanned_at, 1, 10) AS day FROM scanned_products',
    );
    return rows.map((r) {
      final p = (r['day'] as String).split('-').map(int.parse).toList();
      return DateTime(p[0], p[1], p[2]);
    }).toSet();
  }

  /// Consecutive days with at least one log. If nothing is logged yet today,
  /// the streak still counts up to yesterday so it doesn't read 0 every morning.
  Future<int> getCurrentStreak() async {
    final days = await getLoggedDays();
    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!days.contains(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  /// Close the database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}