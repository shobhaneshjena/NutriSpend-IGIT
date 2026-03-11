import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/bmi_calculator.dart';

enum UnitSystem { metric, imperial }

class BMIPage extends StatefulWidget {
  const BMIPage({super.key});

  @override
  State<BMIPage> createState() => _BMIPageState();
}

class _BMIPageState extends State<BMIPage> {
  UnitSystem unit = UnitSystem.metric;

  final heightCmController = TextEditingController();
  final weightKgController = TextEditingController();

  final feetController = TextEditingController();
  final inchController = TextEditingController();
  final poundController = TextEditingController();

  double? bmi;
  String? category;

  void calculate() {
    try {
      double heightCm;
      double weightKg;

      if (unit == UnitSystem.metric) {
        heightCm = double.parse(heightCmController.text);
        weightKg = double.parse(weightKgController.text);
      } else {
        double feet = double.parse(feetController.text);
        double inch = double.parse(inchController.text);
        double pounds = double.parse(poundController.text);

        double totalInches = feet * 12 + inch;
        heightCm = totalInches * 2.54;
        weightKg = pounds * 0.453592;
      }

      final result = BMICalculator.calculate(heightCm, weightKg);

      setState(() {
        bmi = result;
        category = BMICalculator.category(result);
      });
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid values")),
      );
    }
  }

  Color categoryColor() {
    if (bmi == null) return Colors.grey;

    if (bmi! < 18.5) return Colors.blue;
    if (bmi! < 25) return const Color(0xff22c55e);
    if (bmi! < 30) return Colors.orange;

    return Colors.red;
  }

  InputDecoration modernInput(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Widget modernButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: calculate,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xff22c55e),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 2,
        ),
        child: Text(
          "Calculate BMI",
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget bmiGauge() {
    double progress = bmi == null ? 0 : (bmi! / 40).clamp(0, 1);

    return SizedBox(
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 170,
            height: 170,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 14,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(categoryColor()),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                bmi == null ? "--" : bmi!.toStringAsFixed(1),
                style: GoogleFonts.poppins(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: categoryColor(),
                ),
              ),
              if (category != null)
                Text(
                  category!,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: categoryColor(),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget metricInputs() {
    return Column(
      children: [
        TextField(
          controller: heightCmController,
          keyboardType: TextInputType.number,
          decoration: modernInput("Height (cm)"),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: weightKgController,
          keyboardType: TextInputType.number,
          decoration: modernInput("Weight (kg)"),
        ),
      ],
    );
  }

  Widget imperialInputs() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: feetController,
                keyboardType: TextInputType.number,
                decoration: modernInput("Feet"),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: inchController,
                keyboardType: TextInputType.number,
                decoration: modernInput("Inches"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        TextField(
          controller: poundController,
          keyboardType: TextInputType.number,
          decoration: modernInput("Weight (lb)"),
        ),
      ],
    );
  }

  Widget unitToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ChoiceChip(
          label: Text("Metric", style: GoogleFonts.poppins()),
          selected: unit == UnitSystem.metric,
          selectedColor: const Color(0xff22c55e).withOpacity(.2),
          onSelected: (_) => setState(() => unit = UnitSystem.metric),
        ),
        const SizedBox(width: 10),
        ChoiceChip(
          label: Text("Imperial", style: GoogleFonts.poppins()),
          selected: unit == UnitSystem.imperial,
          selectedColor: const Color(0xff22c55e).withOpacity(.2),
          onSelected: (_) => setState(() => unit = UnitSystem.imperial),
        ),
      ],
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
          "BMI Calculator",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            bmiGauge(),

            const SizedBox(height: 24),

            unitToggle(),

            const SizedBox(height: 24),

            if (unit == UnitSystem.metric) metricInputs(),

            if (unit == UnitSystem.imperial) imperialInputs(),

            const SizedBox(height: 24),

            modernButton(),
          ],
        ),
      ),
    );
  }
}
