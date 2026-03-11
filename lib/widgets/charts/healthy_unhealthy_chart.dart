import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/calorie_stats_service.dart';

class HealthyUnhealthyChart extends StatefulWidget {
  const HealthyUnhealthyChart({super.key});

  @override
  State<HealthyUnhealthyChart> createState() => _HealthyUnhealthyChartState();
}

class _HealthyUnhealthyChartState extends State<HealthyUnhealthyChart> {
  int healthy = 0;
  int unhealthy = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final data = await CalorieStatsService.healthyVsUnhealthy();
    if (!mounted) return;
    setState(() {
      healthy = data["healthy"] ?? 0;
      unhealthy = data["unhealthy"] ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    int total = healthy + unhealthy;

    if (total == 0) {
      return const Center(child: Text("No food data"));
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          "Food Quality",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),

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
                      value: healthy.toDouble(),
                      color: const Color(0xff22c55e),
                      radius: 18,
                      title: "",
                    ),
                    PieChartSectionData(
                      value: unhealthy.toDouble(),
                      color: const Color(0xffff9800),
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

        legend(const Color(0xff22c55e), "Healthy", healthy),
        const SizedBox(height: 4),
        legend(const Color(0xffff9800), "Unhealthy", unhealthy),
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
