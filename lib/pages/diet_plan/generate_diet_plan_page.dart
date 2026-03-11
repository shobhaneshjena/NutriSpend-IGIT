import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../database/sqlite_helper.dart';
import '../../models/diet_plan.dart';
import '../../services/gemini_diet_plan_service.dart';

class GenerateDietPlanPage extends StatefulWidget {
  const GenerateDietPlanPage({super.key});

  @override
  State<GenerateDietPlanPage> createState() => _GenerateDietPlanPageState();
}

class _GenerateDietPlanPageState extends State<GenerateDietPlanPage> {
  final age = TextEditingController();
  final profession = TextEditingController();
  final country = TextEditingController();
  final location = TextEditingController();
  final customPrompt = TextEditingController();

  String gender = "Male";

  Map<String, dynamic>? plan;
  bool loading = false;

  @override
  void initState() {
    super.initState();

    age.addListener(update);
    profession.addListener(update);
    country.addListener(update);
    location.addListener(update);
  }

  void update() {
    setState(() {});
  }

  bool get isFormValid =>
      age.text.isNotEmpty &&
      profession.text.isNotEmpty &&
      country.text.isNotEmpty &&
      location.text.isNotEmpty;

  Future<void> generate() async {
    setState(() => loading = true);

    try {
      final result = await GeminiDietPlanService.generateDietPlan(
        age: int.parse(age.text),
        gender: gender,
        profession: profession.text,
        country: country.text,
        location: location.text,
        customPrompt: customPrompt.text,
      );

      setState(() {
        plan = result;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => loading = false);
  }

  Future<void> save() async {
    await SQLiteHelper.instance.insertDietPlan(
      DietPlan(planText: plan.toString(), createdAt: DateTime.now()),
    );

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Diet plan saved")));

    Navigator.pop(context);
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

  Widget meal(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text("$title\n$value", style: GoogleFonts.poppins(fontSize: 13)),
    );
  }

  Widget preview() {
    if (plan == null) return const SizedBox();

    return Container(
      margin: const EdgeInsets.only(top: 18),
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
          Text(
            "Generated Diet Plan",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 10),

          meal("Breakfast", plan!["breakfast"]),
          meal("Lunch", plan!["lunch"]),
          meal("Dinner", plan!["dinner"]),
          meal("Snacks", plan!["snacks"]),

          const SizedBox(height: 10),

          Text(
            "Daily Calories: ${plan!["dailyCalories"]}",
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: save,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff22c55e),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                "Save Plan",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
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
          "Generate Diet Plan",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: age,
              keyboardType: TextInputType.number,
              decoration: input("Age"),
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField(
              value: gender,
              decoration: input("Gender"),
              items: const [
                DropdownMenuItem(value: "Male", child: Text("Male")),
                DropdownMenuItem(value: "Female", child: Text("Female")),
              ],
              onChanged: (v) => setState(() => gender = v.toString()),
            ),

            const SizedBox(height: 12),

            TextField(controller: profession, decoration: input("Profession")),

            const SizedBox(height: 12),

            TextField(controller: country, decoration: input("Country")),

            const SizedBox(height: 12),

            TextField(controller: location, decoration: input("City / Region")),

            const SizedBox(height: 12),

            TextField(
              controller: customPrompt,
              decoration: input("Custom diet preference (optional)"),
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (!isFormValid || loading) ? null : generate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff22c55e),
                  disabledBackgroundColor: Colors.grey.shade300,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: loading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        "Generate Diet Plan",
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),

            preview(),
          ],
        ),
      ),
    );
  }
}
