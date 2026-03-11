import 'package:flutter/material.dart';
import 'package:tck/expense/screens/day_view.dart';
import 'package:tck/expense/screens/month_view.dart';
import 'package:tck/expense/screens/week_view.dart';
import 'package:tck/expense/widgets/add_entry_sheet.dart';


class ExpenseHomeScreen extends StatefulWidget {
  @override
  State<ExpenseHomeScreen> createState() => _ExpenseHomeScreenState();
}

class _ExpenseHomeScreenState extends State<ExpenseHomeScreen> {
  final GlobalKey<DayViewState> _dayKey = GlobalKey<DayViewState>();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'EXPENSE TRACKER',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2.0,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Food & Daily Spending',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'DAY'),
              Tab(text: 'WEEK'),
              Tab(text: 'MONTH'),
            ],
          ),
        ),

        body: TabBarView(
          children: [
            DayView(key: _dayKey),
            WeekView(),
            MonthView(),
          ],
        ),

        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.black87,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.add, size: 28, color: Colors.white),
          onPressed: () async {
            final added = await showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => AddEntrySheet(),
            );

            if (added == true) {
              _dayKey.currentState?.reload();
            }
          },
        ),
      ),
    );
  }
}
