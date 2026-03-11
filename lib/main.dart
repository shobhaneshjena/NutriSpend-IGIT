import 'package:flutter/material.dart';
import 'pages/home/home_page.dart';

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

void main() {
  runApp(const CalorieTrackerApp());
}

class CalorieTrackerApp extends StatelessWidget {
  const CalorieTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Calorie Tracker',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [routeObserver],
      home: const HomePage(),
    );
  }
}
