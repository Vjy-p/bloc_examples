import 'dart:developer';

import 'package:bloc_examples/payments/models/payment_model.dart';
import 'package:bloc_examples/payments/models/payment_status.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class PaymentRepository {
  PaymentRepository._internal();
  static final PaymentRepository instance = PaymentRepository._internal();

  static const String _dbName = 'payments.db';
  static const int _dbVersion = 1;
  static const String _table = 'payments';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database?> _initDatabase() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, _dbName);

      final resp = await openDatabase(
        path,
        version: _dbVersion,
        onCreate: (db, version) async {
          // await db.execute('DROP TABLE IF EXISTS $_table');
          await db.execute('''
              CREATE TABLE $_table (
                id TEXT PRIMARY KEY,
                data TEXT NOT NULL
              )
          ''');
        },
      );

      log("created database table ${resp.isOpen}");

      return resp;
    } catch (e, stackTree) {
      log("error create database $e $stackTree");
    }
    return null;
  }

  Map<String, dynamic> _toRow(PaymentModel order) => {
    'id': order.id,
    'data': paymentModelToJson(order),
  };

  PaymentModel _fromRow(Map<String, dynamic> row) =>
      paymentModelFromJson(row['data']);

  Future<void> savePayment(PaymentModel payment) async {
    try {
      final db = await database;

      await getTableColumnNames(db, _table);
      db.insert(
        _table,
        _toRow(payment),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e, stackTree) {
      log("Error save payments $e $stackTree");
    }
  }

  Future<List<String>> getTableColumnNames(
    Database db,
    String tableName,
  ) async {
    // Query SQLite metadata for the specific table
    final List<Map<String, dynamic>> columnData = await db.rawQuery(
      'PRAGMA table_info($tableName)',
    );
    log("column names $columnData");
    // Map the rows to extract just the string under the 'name' key
    return columnData.map((column) => column['name'].toString()).toList();
  }

  Future updatePayment({
    required String paymentId,
    String? razorPaymentId,
    String? razorOrderId,
    String? signature,
    String? error,
  }) async {
    final db = await database;

    PaymentModel? payment = await getPaymentById(paymentId);
    if (payment != null) {
      payment.copyWith(
        razorpayPaymentId: razorPaymentId,
        razorpayOrderId: razorOrderId,
        signature: signature,
        errorDescription: error,
      );

      return db.update(
        _table,
        _toRow(payment),
        where: 'id = ?',
        whereArgs: [payment.id],
      );
    } else {
      // db.insert(
      //   _table,
      //   payment.toJson(),
      //   conflictAlgorithm: ConflictAlgorithm.replace,
      // );
    }
  }

  Future<PaymentModel?> getPaymentById(String id) async {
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

  Future<List<PaymentModel>> getAllPayments({bool newestFirst = true}) async {
    final db = await database;
    final rows = await db.query(
      _table,
      orderBy: 'createdAt ${newestFirst ? 'DESC' : 'ASC'}',
    );
    return rows.map(_fromRow).toList();
  }

  Future<List<PaymentModel>> getpaymentsByStatus(PaymentStatus status) async {
    final db = await database;
    final rows = await db.query(
      _table,
      where: 'status = ?',
      whereArgs: [status.name],
      orderBy: 'createdAt DESC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<int> deletePaymentById(String id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAllPayments() async {
    final db = await database;
    final resp = await db.delete(_table);
    log("payments table deleted");
    return resp;
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
