import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tck/expense/screens/home_screen.dart';

import '../../widgets/common/add_food_button.dart';
import '../../widgets/food/today_food_list.dart';
import '../../widgets/charts/weekly_calorie_chart.dart';
import '../../widgets/charts/monthly_calorie_chart.dart';
import '../../widgets/charts/veg_nonveg_chart.dart';
import '../../widgets/charts/healthy_unhealthy_chart.dart';

import '../../database/sqlite_helper.dart';
import '../../models/food_item.dart';

import '../bmi/bmi_page.dart';
import '../diet_plan/generate_diet_plan_page.dart';
import '../diet_plan/view_diet_plan_page.dart';
import '../diet_history/weekly_diet_page.dart';
import '../diet_history/monthly_diet_calendar_page.dart';

import '../../main.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RouteAware {
  int todayCalories = 0;
  final int calorieGoal = 2000;

  int reloadKey = 0;

  @override
  void initState() {
    super.initState();
    refreshHome();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)! as PageRoute);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    refreshHome();
  }

  Future<void> refreshHome() async {
    await loadTodayCalories();

    if (mounted) {
      setState(() {
        reloadKey++;
      });
    }
  }

  Future<void> loadTodayCalories() async {
    List<FoodItem> foods = await SQLiteHelper.instance.getFoodsByDate(
      DateTime.now(),
    );

    int total = 0;

    for (var food in foods) {
      total += food.calories;
    }

    if (mounted) {
      setState(() {
        todayCalories = total;
      });
    }
  }

  Widget sectionTitle(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget heroCard() {
    double progress = todayCalories / calorieGoal;
    int remaining = calorieGoal - todayCalories;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xff16a34a), Color(0xff4ade80)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(.35),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.local_fire_department,
                color: Colors.white,
                size: 30,
              ),
              const SizedBox(width: 10),
              Text(
                "Today's Calories",
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Text(
                "$todayCalories",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                "kcal",
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
              ),
              const Spacer(),
              Text(
                "/ $calorieGoal",
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),

          const SizedBox(height: 16),

          LinearProgressIndicator(
            value: progress > 1 ? 1 : progress,
            minHeight: 10,
            backgroundColor: Colors.white24,
            valueColor: const AlwaysStoppedAnimation(Colors.white),
          ),

          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              statItem("Consumed", "$todayCalories kcal"),
              statItem("Remaining", "${remaining > 0 ? remaining : 0} kcal"),
              statItem("Goal", "$calorieGoal kcal"),
            ],
          ),
        ],
      ),
    );
  }

  Widget statItem(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget actionCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              blurRadius: 18,
              color: Colors.black.withOpacity(.05),
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: const Color(0xff22c55e)),
            const SizedBox(height: 6),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget chartCard(Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            color: Colors.black.withOpacity(.05),
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: AddFoodButton(onFoodAdded: refreshHome),
      backgroundColor: const Color(0xfff5f7fb),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          "AI Calorie Tracker",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),

      body: RefreshIndicator(
        onRefresh: refreshHome,
        child: KeyedSubtree(
          key: ValueKey(reloadKey),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                heroCard(),

                const SizedBox(height: 30),

                sectionTitle("Quick Actions"),

                const SizedBox(height: 12),

                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.5,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    actionCard(
                      title: "BMI",
                      icon: Icons.monitor_weight_outlined,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const BMIPage()),
                      ),
                    ),

                    actionCard(
                      title: "Generate Diet",
                      icon: Icons.auto_awesome,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const GenerateDietPlanPage(),
                        ),
                      ),
                    ),

                    actionCard(
                      title: "View Diet Plan",
                      icon: Icons.restaurant_menu,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ViewDietPlanPage(),
                        ),
                      ),
                    ),

                    actionCard(
                      title: "Weekly Diet",
                      icon: Icons.calendar_view_week,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const WeeklyDietPage(),
                        ),
                      ),
                    ),

                    actionCard(
                      title: "Monthly Diet",
                      icon: Icons.calendar_month,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MonthlyDietCalendarPage(),
                        ),
                      ),
                    ),

                    actionCard(
                      title: "Expense Tracker",
                      icon: Icons.calendar_month,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ExpenseHomeScreen()),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const TodayFoodList(),

                const SizedBox(height: 30),

                sectionTitle("Analytics"),

                const SizedBox(height: 10),

                const WeeklyCalorieChart(),

                const SizedBox(height: 18),

                Row(
                  children: const [
                    Expanded(child: VegNonVegChart()),
                    SizedBox(width: 14),
                    Expanded(child: HealthyUnhealthyChart()),
                  ],
                ),

                const SizedBox(height: 18),

                const MonthlyCalorieChart(),

                const SizedBox(height: 40),

                const Text(
                  'Version 1.7.3',
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
