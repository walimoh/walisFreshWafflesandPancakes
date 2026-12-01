import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
import 'seed_data.dart';

/// Single access point for the local SQLite database.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const _databaseName = 'walis_waffles.db';
  static const _databaseVersion = 2;

  Database? _database;

  Future<Database> get database async {
    return _database ??= await _openDatabase();
  }

  Future<Database> _openDatabase() async {
    final path = join(await getDatabasesPath(), _databaseName);
    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Fresh install: create every table and seed the menu.
  Future<void> _onCreate(Database db, int version) async {
    await _createFoodItemsTable(db);
    await _createOrderPlanTables(db);
    await _seedMenu(db);
  }

  /// Version 1 only had the menu, so older installs get the order tables added.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createOrderPlanTables(db);
    }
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

  Future<void> _createOrderPlanTables(Database db) async {
    await db.execute('''
      CREATE TABLE order_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_date TEXT NOT NULL UNIQUE,
        target_cents INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE order_plan_items (
        plan_id INTEGER NOT NULL REFERENCES order_plans(id) ON DELETE CASCADE,
        food_item_id INTEGER NOT NULL REFERENCES food_items(id) ON DELETE CASCADE,
        PRIMARY KEY (plan_id, food_item_id)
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

  // Order plans

  /// Saves a plan and its items. Any plan already saved for that date is replaced.
  Future<void> saveOrderPlan(OrderPlan plan) async {
    final db = await database;
    await db.transaction((txn) async {
      final dateKey = toDateKey(plan.date);
      await txn.delete('order_plans', where: 'plan_date = ?', whereArgs: [dateKey]);

      final planId = await txn.insert('order_plans', {
        'plan_date': dateKey,
        'target_cents': plan.targetCents,
      });

      for (final item in plan.items) {
        await txn.insert('order_plan_items', {
          'plan_id': planId,
          'food_item_id': item.id,
        });
      }
    });
  }

  Future<OrderPlan?> getOrderPlanByDate(DateTime date) async {
    final plans = await _queryPlans(
      where: 'p.plan_date = ?',
      whereArgs: [toDateKey(date)],
    );
    return plans.isEmpty ? null : plans.first;
  }

  /// Loads plans with their items in one query, then groups the rows by plan.
  Future<List<OrderPlan>> _queryPlans({
    String? where,
    List<Object?>? whereArgs,
  }) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT p.id AS plan_id, p.plan_date, p.target_cents,
             f.id AS food_id, f.name, f.price_cents
      FROM order_plans p
      LEFT JOIN order_plan_items opi ON opi.plan_id = p.id
      LEFT JOIN food_items f ON f.id = opi.food_item_id
      ${where == null ? '' : 'WHERE $where'}
      ORDER BY p.plan_date DESC, f.name
    ''', whereArgs);

    final plans = <int, OrderPlan>{};
    for (final row in rows) {
      final planId = row['plan_id'] as int;
      final plan = plans.putIfAbsent(
        planId,
        () => OrderPlan(
          id: planId,
          date: fromDateKey(row['plan_date'] as String),
          targetCents: row['target_cents'] as int,
          items: [],
        ),
      );

      if (row['food_id'] != null) {
        plan.items.add(FoodItem(
          id: row['food_id'] as int,
          name: row['name'] as String,
          priceCents: row['price_cents'] as int,
        ));
      }
    }
    return plans.values.toList();
  }
}
