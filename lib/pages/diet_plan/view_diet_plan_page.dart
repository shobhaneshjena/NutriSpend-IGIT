import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../database/sqlite_helper.dart';
import '../../models/diet_plan.dart';

class ViewDietPlanPage extends StatefulWidget {
  const ViewDietPlanPage({super.key});

  @override
  State<ViewDietPlanPage> createState() => _ViewDietPlanPageState();
}

class _ViewDietPlanPageState extends State<ViewDietPlanPage> {
  List<DietPlan> plans = [];

  final List<String> weekOrder = [
    "Monday",
    "Tuesday",
    "Wednesday",
    "Thursday",
    "Friday",
    "Saturday",
    "Sunday",
  ];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final data = await SQLiteHelper.instance.getDietPlans();

    data.sort((a, b) {
      final aData = parsePlan(a.planText);
      final bData = parsePlan(b.planText);

      final aDay = weekOrder.indexOf(aData["day"] ?? "");
      final bDay = weekOrder.indexOf(bData["day"] ?? "");

      return aDay.compareTo(bDay);
    });

    setState(() => plans = data);
  }

  Map<String, String> parsePlan(String text) {
    text = text.replaceAll("{", "").replaceAll("}", "");

    final Map<String, String> result = {};
    final parts = text.split(",");

    for (var part in parts) {
      final index = part.indexOf(":");
      if (index == -1) continue;

      final key = part.substring(0, index).trim();
      final value = part.substring(index + 1).trim();

      result[key] = value;
    }

    return result;
  }

  Future<void> editPlan(DietPlan plan) async {
    final data = parsePlan(plan.planText);

    final breakfast = TextEditingController(text: data["breakfast"]);
    final lunch = TextEditingController(text: data["lunch"]);
    final dinner = TextEditingController(text: data["dinner"]);
    final snacks = TextEditingController(text: data["snacks"]);
    final calories = TextEditingController(text: data["dailyCalories"]);

    String selectedDay = data["day"] ?? "";

    InputDecoration fieldStyle(String label) {
      return InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      );
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            InputDecoration fieldStyle(String label) {
              return InputDecoration(
                labelText: label,
                labelStyle: GoogleFonts.poppins(),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              );
            }

            return Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    
                    Text(
                      "Edit Diet Plan",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 18),

                    
                    Text(
                      "Day of Week",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: weekOrder.map((day) {
                        final selected = selectedDay == day;

                        return ChoiceChip(
                          label: Text(
                            day,
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                          selected: selected,
                          selectedColor: const Color(
                            0xff22c55e,
                          ).withOpacity(.2),
                          side: BorderSide(
                            color: selected
                                ? const Color(0xff22c55e)
                                : Colors.grey.shade300,
                          ),
                          onSelected: (_) {
                            setModalState(() {
                              selectedDay = day;
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),

                    
                    TextField(
                      controller: breakfast,
                      decoration: fieldStyle("Breakfast"),
                    ),

                    const SizedBox(height: 12),

                    
                    TextField(
                      controller: lunch,
                      decoration: fieldStyle("Lunch"),
                    ),

                    const SizedBox(height: 12),

                    
                    TextField(
                      controller: dinner,
                      decoration: fieldStyle("Dinner"),
                    ),

                    const SizedBox(height: 12),

                    
                    TextField(
                      controller: snacks,
                      decoration: fieldStyle("Snacks"),
                    ),

                    const SizedBox(height: 12),

                    
                    TextField(
                      controller: calories,
                      keyboardType: TextInputType.number,
                      decoration: fieldStyle("Daily Calories"),
                    ),

                    const SizedBox(height: 22),

                    
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final newText =
                              "{day: $selectedDay, breakfast: ${breakfast.text}, lunch: ${lunch.text}, dinner: ${dinner.text}, snacks: ${snacks.text}, dailyCalories: ${calories.text}}";

                          final updated = DietPlan(
                            id: plan.id,
                            planText: newText,
                            createdAt: plan.createdAt,
                          );

                          final db = await SQLiteHelper.instance.database;

                          await db.update(
                            "diet_plans",
                            updated.toMap(),
                            where: "id=?",
                            whereArgs: [plan.id],
                          );

                          Navigator.pop(context);
                          load();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff22c55e),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          "Save Changes",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    
                    SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget mealTile(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xff22c55e), size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "$title\n$value",
              style: GoogleFonts.poppins(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget planCard(DietPlan plan) {
    final data = parsePlan(plan.planText);

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 18,
            color: Colors.black.withOpacity(.05),
            offset: const Offset(0, 10),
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
                data["day"] ?? "No Day Set",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => editPlan(plan),
              ),
            ],
          ),

          mealTile("Breakfast", data["breakfast"] ?? "", Icons.free_breakfast),
          mealTile("Lunch", data["lunch"] ?? "", Icons.lunch_dining),
          mealTile("Dinner", data["dinner"] ?? "", Icons.dinner_dining),
          mealTile("Snacks", data["snacks"] ?? "", Icons.cookie),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xffdcfce7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              "Calories: ${data["dailyCalories"] ?? ""}",
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyState() {
    return Center(
      child: Text(
        "No Diet Plans Saved",
        style: GoogleFonts.poppins(fontSize: 18),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        title: Text(
          "Saved Diet Plans",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: plans.isEmpty
          ? emptyState()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: plans.map(planCard).toList(),
            ),
    );
  }
}
