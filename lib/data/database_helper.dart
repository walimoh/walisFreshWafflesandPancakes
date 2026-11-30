import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import 'seed_data.dart';

/// Single access point for the local SQLite database.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const _databaseName = 'walis_waffles.db';
  static const _databaseVersion = 1;

  Database? _database;

  Future<Database> get database async {
    return _database ??= await _openDatabase();
  }

  Future<Database> _openDatabase() async {
    final path = join(await getDatabasesPath(), _databaseName);
    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  /// Fresh install: create the menu table and seed it.
  Future<void> _onCreate(Database db, int version) async {
    await _createFoodItemsTable(db);
    await _seedMenu(db);
  }

  Future<void> _createFoodItemsTable(Database db) async {
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price_cents INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _seedMenu(Database db) async {
    final batch = db.batch();
    for (final item in seedMenu) {
      batch.insert('food_items', item.toMap());
    }
    await batch.commit(noResult: true);
  }

  // Food items

  Future<List<FoodItem>> getFoodItems() async {
    final db = await database;
    final rows = await db.query('food_items', orderBy: 'name');
    return rows.map(FoodItem.fromMap).toList();
  }
}
