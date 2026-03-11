import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/calorie_stats_service.dart';
import '../../models/daily_calorie_summary.dart';

class MonthlyCalorieChart extends StatefulWidget {
  const MonthlyCalorieChart({super.key});

  @override
  State<MonthlyCalorieChart> createState() => _MonthlyCalorieChartState();
}

class _MonthlyCalorieChartState extends State<MonthlyCalorieChart> {
  List<double> calories = [];
  int daysInMonth = 30;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final data = await CalorieStatsService.getMonthlyCalories();

    final now = DateTime.now();
    daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);

    List<double> month = List.filled(daysInMonth, 0);

    for (var d in data) {
      int index = d.date.day - 1;
      if (index >= 0 && index < daysInMonth) {
        month[index] = d.calories.toDouble();
      }
    }

    if (!mounted) return;

    setState(() {
      calories = month;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (calories.isEmpty) {
      return const SizedBox(height: 240);
    }

    double maxY = calories.reduce((a, b) => a > b ? a : b) + 200;

    return Container(
      height: 240,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            color: Colors.black.withOpacity(.05),
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: BarChart(
        BarChartData(
          maxY: maxY,

          /// GRID
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 500,
            getDrawingHorizontalLine: (value) {
              return FlLine(color: Colors.grey.shade200, strokeWidth: 1);
            },
          ),

          borderData: FlBorderData(show: false),

          /// AXIS TITLES
          titlesData: FlTitlesData(
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),

            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),

            /// LEFT AXIS (CALORIES)
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 500,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  );
                },
              ),
            ),

            /// BOTTOM AXIS (DATES)
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) {
                  int day = value.toInt();

                  // show only some labels to avoid overlap
                  const visibleDays = {1, 5, 10, 15, 20, 25, 30};

                  if (!visibleDays.contains(day)) {
                    return const SizedBox();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      day.toString(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          /// TOOLTIP
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  "${rod.toY.toInt()} kcal",
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
          ),

          /// BARS
          barGroups: List.generate(daysInMonth, (index) {
            return BarChartGroupData(
              x: index + 1,
              barRods: [
                BarChartRodData(
                  toY: calories[index],
                  width: 8,
                  borderRadius: BorderRadius.circular(4),
                  gradient: const LinearGradient(
                    colors: [Color(0xff22c55e), Color(0xff4ade80)],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
