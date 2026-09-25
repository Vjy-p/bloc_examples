import 'package:bloc_examples/products/models/product_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class CartRepository {
  static const String _dbName = 'cart.db';
  static const int _dbVersion = 1;
  static const String _table = 'cart';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id TEXT PRIMARY KEY,
            data TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Map<String, dynamic> _toRow(ProductModel product) => {
    'id': product.id,
    'data': productModelToJson(product),
  };

  ProductModel _fromRow(Map<String, dynamic> row) =>
      productModelFromJson(row['data'] as String);

  Future<void> insertCartProduct(ProductModel product) async {
    final db = await database;
    await db.insert(
      _table,
      _toRow(product),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateCart(ProductModel product) async {
    final db = await database;
    return db.update(
      _table,
      _toRow(product),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<ProductModel?> getProductById(int id) async {
    final db = await database;
    final rows = await db.query(
      _table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  Future<List<ProductModel>> getCart({bool newestFirst = true}) async {
    final db = await database;
    final rows = await db.query(_table);
    // log("get cart ${rows.length}");
    return rows
        .map((row) => productModelFromJson(row['data'] as String))
        .toList();
  }

  Future<int> deleteProductById(int id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteCart() async {
    final db = await database;
    return db.delete(_table);
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
