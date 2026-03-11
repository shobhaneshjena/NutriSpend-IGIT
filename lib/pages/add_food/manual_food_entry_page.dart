import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../database/sqlite_helper.dart';
import '../../models/food_item.dart';

class ManualFoodEntryPage extends StatefulWidget {
  const ManualFoodEntryPage({super.key});

  @override
  State<ManualFoodEntryPage> createState() => _ManualFoodEntryPageState();
}

class _ManualFoodEntryPageState extends State<ManualFoodEntryPage> {
  final nameController = TextEditingController();
  final calorieController = TextEditingController();

  bool isVeg = true;
  bool isHealthy = true;

  @override
  void initState() {
    super.initState();
    nameController.addListener(update);
    calorieController.addListener(update);
  }

  void update() {
    setState(() {});
  }

  bool get isFormValid =>
      nameController.text.isNotEmpty && calorieController.text.isNotEmpty;

  Future<void> saveFood() async {
    final food = FoodItem(
      name: nameController.text,
      calories: int.parse(calorieController.text),
      date: DateTime.now(),
      isVeg: isVeg,
      isHealthy: isHealthy,
      source: "manual",
    );

    await SQLiteHelper.instance.insertFood(food);
Navigator.pop(context, true);
  }

  InputDecoration input(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget switchTile(String title, bool value, Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: SwitchListTile(
        title: Text(title, style: GoogleFonts.poppins(fontSize: 14)),
        value: value,
        activeColor: const Color(0xff22c55e),
        onChanged: (v) => setState(() => onChanged(v)),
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
          "Manual Entry",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: input("Food Name"),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: calorieController,
              keyboardType: TextInputType.number,
              decoration: input("Calories"),
            ),

            const SizedBox(height: 16),

            switchTile("Vegetarian", isVeg, (v) => isVeg = v),

            switchTile("Healthy Food", isHealthy, (v) => isHealthy = v),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isFormValid ? saveFood : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff22c55e),
                  disabledBackgroundColor: Colors.grey.shade300,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  "Save",
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
