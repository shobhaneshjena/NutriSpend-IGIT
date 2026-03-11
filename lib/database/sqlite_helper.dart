import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/food_item.dart';
import '../models/diet_plan.dart';

class SQLiteHelper {
  static final SQLiteHelper instance = SQLiteHelper._init();
  static Database? _database;

  SQLiteHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('calorie_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
CREATE TABLE food_items (
id INTEGER PRIMARY KEY AUTOINCREMENT,
name TEXT,
calories INTEGER,
date TEXT,
isVeg INTEGER,
isHealthy INTEGER,
source TEXT,
imagePath TEXT
)
''');

    await db.execute('''
CREATE TABLE diet_plans (
id INTEGER PRIMARY KEY AUTOINCREMENT,
planText TEXT,
createdAt TEXT
)
''');
  }

  Future<int> insertFood(FoodItem food) async {
    final db = await instance.database;
    return await db.insert('food_items', food.toMap());
  }

  Future<List<FoodItem>> getFoodsByDate(DateTime date) async {
    final db = await instance.database;

    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    final result = await db.query(
      'food_items',
      where: 'date >= ? AND date < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
    );

    return result.map((e) => FoodItem.fromMap(e)).toList();
  }

  Future<List<FoodItem>> getAllFoods() async {
    final db = await instance.database;
    final result = await db.query('food_items');
    return result.map((e) => FoodItem.fromMap(e)).toList();
  }

  Future<int> insertDietPlan(DietPlan plan) async {
    final db = await instance.database;
    return await db.insert('diet_plans', plan.toMap());
  }

  Future<List<DietPlan>> getDietPlans() async {
    final db = await instance.database;
    final result = await db.query('diet_plans');
    return result.map((e) => DietPlan.fromMap(e)).toList();
  }

  Future<int> deleteDietPlan(int id) async {
    final db = await database;
    return await db.delete('diet_plans', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteFood(int id) async {
    final db = await database;

    return await db.delete('foods', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateFood(FoodItem food) async {
    final db = await database;

    return await db.update(
      'foods',
      food.toMap(),
      where: 'id = ?',
      whereArgs: [food.id],
    );
  }
}
