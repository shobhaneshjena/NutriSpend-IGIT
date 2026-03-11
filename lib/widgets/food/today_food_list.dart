import 'package:flutter/material.dart';
import '../../database/sqlite_helper.dart';
import '../../models/food_item.dart';
import 'food_item_card.dart';

class TodayFoodList extends StatefulWidget {
  const TodayFoodList({super.key});

  @override
  State<TodayFoodList> createState() => _TodayFoodListState();
}

class _TodayFoodListState extends State<TodayFoodList> {
  List<FoodItem> foods = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final data = await SQLiteHelper.instance.getFoodsByDate(DateTime.now());

    if (!mounted) return;

    setState(() {
      foods = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
       
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text(
            "Today's Food",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),

        Column(
          children: foods.map((f) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FoodItemCard(food: f),
            );
          }).toList(),
        ),
      ],
    );
  }
}
