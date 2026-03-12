import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/mpesa_transaction.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('mpesa_analyzer.db');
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

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const doubleType = 'REAL NOT NULL';

    await db.execute('''
CREATE TABLE transactions (
  id $idType,
  receiptCode $textType UNIQUE,
  amount $doubleType,
  transactionCost $doubleType,
  type $textType,
  date $textType,
  counterparty $textType,
  rawSms $textType
)
''');
  }

  Future<MpesaTransaction> insertTransaction(MpesaTransaction transaction) async {
    final db = await instance.database;
    final id = await db.insert(
      'transactions',
      transaction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    return MpesaTransaction(
      id: id,
      receiptCode: transaction.receiptCode,
      amount: transaction.amount,
      transactionCost: transaction.transactionCost,
      type: transaction.type,
      date: transaction.date,
      counterparty: transaction.counterparty,
      rawSms: transaction.rawSms,
    );
  }

  Future<List<MpesaTransaction>> getAllTransactions() async {
    final db = await instance.database;
    final result = await db.query('transactions', orderBy: 'date DESC');
    return result.map((json) => MpesaTransaction.fromMap(json)).toList();
  }

  Future<List<MpesaTransaction>> getTransactionsByType(String type) async {
    final db = await instance.database;
    final result = await db.query(
      'transactions',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'date DESC',
    );
    return result.map((json) => MpesaTransaction.fromMap(json)).toList();
  }
  
  Future<int> getTransactionCount() async {
    final db = await instance.database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM transactions');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> clearDatabase() async {
    final db = await instance.database;
    await db.delete('transactions');
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
