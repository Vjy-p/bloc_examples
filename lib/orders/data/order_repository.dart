// import 'dart:convert';
// import 'dart:developer';

// import 'package:bloc_examples/orders/bloc/order_state.dart';
// import 'package:bloc_examples/orders/models/order_status.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// import '../../products/models/product_model.dart';

// class OrderRepository {
//   static const _key = 'neon_orders_v1';

//   Future<List<OrderSummary>> getOrders() async {
//     final prefs = await SharedPreferences.getInstance();
//     final raw = prefs.getStringList(_key) ?? const [];
//     return raw
//         .map((e) => _fromJson(jsonDecode(e) as Map<String, dynamic>))
//         .toList();
//   }

//   Future<bool> saveOrders(List<OrderSummary> orders) async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       bool resp = await prefs.setStringList(
//         _key,
//         orders.map((e) => jsonEncode(_toJson(e))).toList(),
//       );
//       log("saved orders $resp");
//       return resp;
//     } catch (e, stackTree) {
//       log("error save orders $e $stackTree");
//       return false;
//     }
//   }

//   Map<String, dynamic> _toJson(OrderSummary order) => {
//     'id': order.id,
//     'products': order.products.map((e) => e.toJson()).toList(),
//     'status': order.status.name,
//     'createdAt': order.createdAt.toIso8601String(),
//     'confirmedAt': order.confirmedAt?.toIso8601String(),
//     'dispatchedAt': order.dispatchedAt?.toIso8601String(),
//     'outForDeliveredAt': order.outForDeliveredAt?.toIso8601String(),
//     'deliveredAt': order.deliveredAt?.toIso8601String(),
//     'total': order.total,
//   };

//   OrderSummary _fromJson(Map<String, dynamic> json) => OrderSummary(
//     id: json['id'].toString(),
//     status: OrderStatus.values.firstWhere(
//       (e) => e.name == json['status'],
//       orElse: () => OrderStatus.ordered,
//     ),
//     createdAt: DateTime.parse(json['createdAt'].toString()),
//     confirmedAt: json['confirmedAt'] != null
//         ? DateTime.parse(json['confirmedAt'] as String)
//         : null,
//     dispatchedAt: json['dispatchedAt'] != null
//         ? DateTime.parse(json['dispatchedAt'] as String)
//         : null,
//     outForDeliveredAt: json['outForDeliveredAt'] != null
//         ? DateTime.parse(json['outForDeliveredAt'] as String)
//         : null,
//     deliveredAt: json['deliveredAt'] != null
//         ? DateTime.parse(json['deliveredAt'] as String)
//         : null,
//     total: (json['total'] as num).toDouble(),
//     products: (json['products'] as List? ?? const [])
//         .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map)))
//         .toList(),
//   );
// }

import 'package:bloc_examples/orders/models/order_model.dart';
import 'package:bloc_examples/orders/models/order_status.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class OrderRepository {
  OrderRepository._internal();
  static final OrderRepository instance = OrderRepository._internal();

  static const String _dbName = 'orders.db';
  static const int _dbVersion = 1;
  static const String _table = 'orders';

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
            status TEXT NOT NULL,
            total REAL NOT NULL,
            createdAt TEXT NOT NULL,
            data TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Map<String, dynamic> _toRow(OrderModel order) => {
    'id': order.id,
    'status': order.status.name,
    'total': order.total,
    'createdAt': order.createdAt.toIso8601String(),
    'data': order.toJson(),
  };

  OrderModel _fromRow(Map<String, dynamic> row) =>
      OrderModel.fromJson(row['data'] as String);

  Future<void> insertOrder(OrderModel order) async {
    final db = await database;
    await db.insert(
      _table,
      _toRow(order),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveOrders(List<OrderModel> orders) async {
    final db = await database;
    final batch = db.batch();
    for (final order in orders) {
      batch.insert(
        _table,
        _toRow(order),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<int> updateOrder(OrderModel order) async {
    final db = await database;
    return db.update(
      _table,
      _toRow(order),
      where: 'id = ?',
      whereArgs: [order.id],
    );
  }

  Future<OrderModel?> getOrderById(String id) async {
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

  Future<List<OrderModel>> getOrders({bool newestFirst = true}) async {
    final db = await database;
    final rows = await db.query(
      _table,
      orderBy: 'createdAt ${newestFirst ? 'DESC' : 'ASC'}',
    );
    return rows.map(_fromRow).toList();
  }

  Future<List<OrderModel>> getOrdersByStatus(OrderStatus status) async {
    final db = await database;
    final rows = await db.query(
      _table,
      where: 'status = ?',
      whereArgs: [status.name],
      orderBy: 'createdAt DESC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<int> deleteOrderById(String id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAllOrders() async {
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
