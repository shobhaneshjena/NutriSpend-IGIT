import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../database/sqlite_helper.dart';
import '../../models/food_item.dart';

class MonthlyDietCalendarPage extends StatefulWidget {
  const MonthlyDietCalendarPage({super.key});

  @override
  State<MonthlyDietCalendarPage> createState() =>
      _MonthlyDietCalendarPageState();
}

class _MonthlyDietCalendarPageState extends State<MonthlyDietCalendarPage> {
  Map<int, int> caloriesPerDay = {};
  List<FoodItem> foods = [];

  int selectedDay = DateTime.now().day;

  @override
  void initState() {
    super.initState();
    loadMonth();
  }

  Future<void> loadMonth() async {
    final all = await SQLiteHelper.instance.getAllFoods();

    Map<int, int> map = {};

    for (var food in all) {
      final day = food.date.day;

      map[day] = (map[day] ?? 0) + food.calories;
    }

    setState(() {
      caloriesPerDay = map;
    });

    loadFoods(selectedDay);
  }

  Future<void> loadFoods(int day) async {
    final all = await SQLiteHelper.instance.getAllFoods();

    final filtered = all.where((f) => f.date.day == day).toList();

    setState(() {
      foods = filtered;
      selectedDay = day;
    });
  }

  int get maxCalories {
    if (caloriesPerDay.isEmpty) return 1000;
    return caloriesPerDay.values.reduce((a, b) => a > b ? a : b);
  }

  Widget barChart() {
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);

    return Container(
      height: 180,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(daysInMonth, (i) {
          final day = i + 1;
          final cal = caloriesPerDay[day] ?? 0;

          final height = (cal / maxCalories) * 150;

          return Expanded(
            child: GestureDetector(
              onTap: () => loadFoods(day),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: height < 4 ? 4 : height,
                    width: 6,
                    decoration: BoxDecoration(
                      color: day == selectedDay
                          ? const Color(0xff16a34a)
                          : const Color(0xff22c55e).withOpacity(.5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "$day",
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget foodCard(FoodItem food) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              food.name,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            "${food.calories} kcal",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: const Color(0xff22c55e),
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyState() {
    return Center(
      child: Text("No food logged for this day", style: GoogleFonts.poppins()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Monthly Diet",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),

      body: Column(
        children: [
          const SizedBox(height: 20),

          /// VERTICAL CALORIE GRAPH
          barChart(),

          const SizedBox(height: 20),

          /// SELECTED DAY LABEL
          Text(
            "Day $selectedDay",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 10),

          /// FOOD LIST
          Expanded(
            child: foods.isEmpty
                ? emptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: foods.length,
                    itemBuilder: (_, i) => foodCard(foods[i]),
                  ),
          ),
        ],
      ),
    );
  }
}
