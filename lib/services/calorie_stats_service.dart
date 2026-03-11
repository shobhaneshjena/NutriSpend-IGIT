import '../database/sqlite_helper.dart';
import '../models/daily_calorie_summary.dart';
import '../models/food_item.dart';

class CalorieStatsService {
  static Future<List<DailyCalorieSummary>> getWeeklyCalories() async {
    final foods = await SQLiteHelper.instance.getAllFoods();

    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 6));

    final Map<DateTime, int> map = {};

    for (var f in foods) {
      if (f.date.isAfter(weekAgo)) {
        final day = DateTime(f.date.year, f.date.month, f.date.day);

        map[day] = (map[day] ?? 0) + f.calories;
      }
    }

    return map.entries
        .map((e) => DailyCalorieSummary(date: e.key, calories: e.value))
        .toList();
  }

  static Future<List<DailyCalorieSummary>> getMonthlyCalories() async {
    final foods = await SQLiteHelper.instance.getAllFoods();

    final now = DateTime.now();

    final Map<DateTime, int> map = {};

    for (var f in foods) {
      if (f.date.month == now.month && f.date.year == now.year) {
        final day = DateTime(f.date.year, f.date.month, f.date.day);

        map[day] = (map[day] ?? 0) + f.calories;
      }
    }

    return map.entries
        .map((e) => DailyCalorieSummary(date: e.key, calories: e.value))
        .toList();
  }

  static Future<Map<String, int>> vegVsNonVeg() async {
    final foods = await SQLiteHelper.instance.getAllFoods();

    int veg = foods.where((f) => f.isVeg).length;
    int nonVeg = foods.where((f) => !f.isVeg).length;

    return {"veg": veg, "nonVeg": nonVeg};
  }

  static Future<Map<String, int>> healthyVsUnhealthy() async {
    final foods = await SQLiteHelper.instance.getAllFoods();

    int healthy = foods.where((f) => f.isHealthy).length;
    int unhealthy = foods.where((f) => !f.isHealthy).length;

    return {"healthy": healthy, "unhealthy": unhealthy};
  }
}