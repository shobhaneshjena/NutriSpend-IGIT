import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/calorie_stats_service.dart';

class VegNonVegChart extends StatefulWidget {
  const VegNonVegChart({super.key});

  @override
  State<VegNonVegChart> createState() => _VegNonVegChartState();
}

class _VegNonVegChartState extends State<VegNonVegChart> {
  int veg = 0;
  int nonVeg = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final data = await CalorieStatsService.vegVsNonVeg();
  if (!mounted) return;
    setState(() {
      veg = data["veg"] ?? 0;
      nonVeg = data["nonVeg"] ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    int total = veg + nonVeg;

    if (total == 0) {
      return const Center(child: Text("No food data"));
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Food Type", style: TextStyle(fontWeight: FontWeight.w600)),

        const SizedBox(height: 12),

        SizedBox(
          height: 110,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  centerSpaceRadius: 36,
                  sectionsSpace: 2,
                  sections: [
                    PieChartSectionData(
                      value: veg.toDouble(),
                      color: const Color(0xff22c55e),
                      radius: 18,
                      title: "",
                    ),
                    PieChartSectionData(
                      value: nonVeg.toDouble(),
                      color: const Color(0xffef4444),
                      radius: 18,
                      title: "",
                    ),
                  ],
                ),
              ),

              Text(
                "$total",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        legend(const Color(0xff22c55e), "Veg", veg),
        const SizedBox(height: 4),
        legend(const Color(0xffef4444), "Non-Veg", nonVeg),
      ],
    );
  }

  Widget legend(Color color, String label, int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text("$label: $count", style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
