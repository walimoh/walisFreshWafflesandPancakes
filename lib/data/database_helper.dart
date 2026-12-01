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

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'walis_waffles.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (Database db, int version) async {
        await _createFoodItemsTable(db);
        await _createOrderPlanTables(db);
        for (final item in seedMenu) {
          await db.insert('food_items', item.toMap());
        }
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        // Version 1 only had the menu table.
        if (oldVersion < 2) {
          await _createOrderPlanTables(db);
        }
      },
    );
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
        plan_date TEXT NOT NULL,
        target_cents INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE order_plan_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL,
        food_item_id INTEGER NOT NULL
      )
    ''');
  }

  // Food items

  Future<List<FoodItem>> getFoodItems() async {
    final db = await database;
    final rows = await db.query('food_items', orderBy: 'name ASC');
    return rows.map((row) => FoodItem.fromMap(row)).toList();
  }

  Future<FoodItem?> getFoodItemById(int id) async {
    final db = await database;
    final rows = await db.query('food_items', where: 'id = ?', whereArgs: [id]);
    return rows.isNotEmpty ? FoodItem.fromMap(rows.first) : null;
  }

  Future<int> insertFoodItem(FoodItem item) async {
    final db = await database;
    return db.insert('food_items', item.toMap());
  }

  Future<int> updateFoodItem(FoodItem item) async {
    final db = await database;
    return db.update('food_items', item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  /// Deletes a menu item and removes it from any saved order plans.
  Future<void> deleteFoodItem(int id) async {
    final db = await database;
    await db.delete('order_plan_items', where: 'food_item_id = ?', whereArgs: [id]);
    await db.delete('food_items', where: 'id = ?', whereArgs: [id]);
  }

  // Order plans

  /// Saves a new plan, or updates it if it already has an id.
  /// Any other plan on the same date is replaced.
  Future<void> saveOrderPlan(OrderPlan plan) async {
    final db = await database;

    final existing = await getOrderPlanByDate(plan.date);
    if (existing != null && existing.id != plan.id) {
      await deleteOrderPlan(existing.id!);
    }

    final values = {
      'plan_date': formatDate(plan.date),
      'target_cents': plan.targetCents,
    };

    int planId;
    if (plan.id == null) {
      planId = await db.insert('order_plans', values);
    } else {
      planId = plan.id!;
      await db.update('order_plans', values, where: 'id = ?', whereArgs: [planId]);
      await db.delete('order_plan_items', where: 'plan_id = ?', whereArgs: [planId]);
    }

    for (final item in plan.items) {
      await db.insert('order_plan_items', {
        'plan_id': planId,
        'food_item_id': item.id,
      });
    }
  }

  Future<OrderPlan?> getOrderPlanByDate(DateTime date) async {
    final db = await database;
    final rows = await db.query(
      'order_plans',
      where: 'plan_date = ?',
      whereArgs: [formatDate(date)],
    );
    return rows.isNotEmpty ? _buildPlan(rows.first) : null;
  }

  /// Returns every saved plan, newest date first.
  Future<List<OrderPlan>> getAllOrderPlans() async {
    final db = await database;
    final rows = await db.query('order_plans', orderBy: 'plan_date DESC');
    final plans = <OrderPlan>[];
    for (final row in rows) {
      plans.add(await _buildPlan(row));
    }
    return plans;
  }

  Future<void> deleteOrderPlan(int id) async {
    final db = await database;
    await db.delete('order_plan_items', where: 'plan_id = ?', whereArgs: [id]);
    await db.delete('order_plans', where: 'id = ?', whereArgs: [id]);
  }

  /// Turns an order_plans row into an OrderPlan by loading its food items.
  Future<OrderPlan> _buildPlan(Map<String, dynamic> row) async {
    final db = await database;
    final itemRows = await db.query(
      'order_plan_items',
      where: 'plan_id = ?',
      whereArgs: [row['id']],
    );

    final items = <FoodItem>[];
    for (final itemRow in itemRows) {
      final item = await getFoodItemById(itemRow['food_item_id'] as int);
      if (item != null) {
        items.add(item);
      }
    }

    return OrderPlan(
      id: row['id'] as int,
      date: DateTime.parse(row['plan_date'] as String),
      targetCents: row['target_cents'] as int,
      items: items,
    );
  }
}
