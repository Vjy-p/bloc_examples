import 'dart:developer';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../products/models/product_model.dart';

class WishlistRepository {
  static const String _dbName = 'wishlist.db';
  static const int _dbVersion = 1;
  static const String _table = 'wishlist';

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

  Future<void> insertCartProduct(ProductModel product) async {
    final db = await database;
    await db.insert(
      _table,
      _toRow(product),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ProductModel>> getAll() async {
    final db = await database;
    final rows = await db.query(_table);
    // log("get cart ${rows.length}");
    return rows
        .map((row) => productModelFromJson(row['data'] as String))
        .toList();
  }

  Future<void> saveProduct(ProductModel product) async {
    final db = await database;
    await db.insert(
      _table,
      _toRow(product),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeProduct(int id) async {
    final db = await database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<String>> getAllSavedIds() async {
    final db = await database;
    final rows = await db.query(_table, columns: ['id']);

    log('ids $rows');
    List<String> ids = [];

    for (Map e in rows) {
      ids.add(e['id']);
    }

    return ids;
  }
}
