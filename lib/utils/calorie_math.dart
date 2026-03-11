import '../models/food_item.dart';

class CalorieMath {
  static int totalCalories(List<FoodItem> foods) {
    return foods.fold(0, (sum, f) => sum + f.calories);
  }

  static int vegCount(List<FoodItem> foods) {
    return foods.where((f) => f.isVeg).length;
  }

  static int nonVegCount(List<FoodItem> foods) {
    return foods.where((f) => !f.isVeg).length;
  }

  static int healthyCount(List<FoodItem> foods) {
    return foods.where((f) => f.isHealthy).length;
  }

  static int unhealthyCount(List<FoodItem> foods) {
    return foods.where((f) => !f.isHealthy).length;
  }
}