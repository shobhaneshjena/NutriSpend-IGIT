import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../database/sqlite_helper.dart';
import '../../models/food_item.dart';
import '../../utils/date_utils.dart';

class WeeklyDietPage extends StatefulWidget {
  const WeeklyDietPage({super.key});

  @override
  State<WeeklyDietPage> createState() => _WeeklyDietPageState();
}

class _WeeklyDietPageState extends State<WeeklyDietPage> {
  Map<String, List<FoodItem>> groupedFoods = {};

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final all = await SQLiteHelper.instance.getAllFoods();

    final start = DateUtilsHelper.startOfWeek(DateTime.now());
    final end = DateUtilsHelper.endOfWeek(DateTime.now());

    final weekFoods = all
        .where((f) => f.date.isAfter(start) && f.date.isBefore(end))
        .toList();

    final Map<String, List<FoodItem>> map = {};

    for (var food in weekFoods) {
      final day = "${food.date.day}/${food.date.month}/${food.date.year}";

      map.putIfAbsent(day, () => []);
      map[day]!.add(food);
    }

    setState(() {
      groupedFoods = map;
    });
  }

  Widget foodTile(FoodItem food) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(food.name, style: GoogleFonts.poppins(fontSize: 14)),
          ),
          Text(
            "${food.calories} kcal",
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget dayCard(String day, List<FoodItem> foods) {
    int totalCalories = foods.fold(0, (sum, f) => sum + f.calories);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            blurRadius: 18,
            color: Colors.black.withOpacity(.05),
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
  
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                day,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
              Text(
                "$totalCalories kcal",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xff22c55e),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          ...foods.map(foodTile),
        ],
      ),
    );
  }

  Widget emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.restaurant_menu, size: 60, color: Colors.grey),
          const SizedBox(height: 10),
          Text(
            "No meals logged this week",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          Text(
            "Start adding food to track your diet",
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          "This Week Diet",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),

      body: groupedFoods.isEmpty
          ? emptyState()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: groupedFoods.entries
                  .map((e) => dayCard(e.key, e.value))
                  .toList(),
            ),
    );
  }
}
