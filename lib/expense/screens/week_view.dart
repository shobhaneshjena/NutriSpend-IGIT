import 'package:flutter/material.dart';
import '../data/expense_dao.dart';
import '../models/expense.dart';

class WeekView extends StatefulWidget {
  @override
  State<WeekView> createState() => _WeekViewState();
}

class _WeekViewState extends State<WeekView> {
  final EntryDao _dao = EntryDao();
  late Future<List<Entry>> _entriesFuture;

  late DateTime _weekStart;

  @override
  void initState() {
    super.initState();
    _initWeek();
  }

  void _initWeek() {
    final now = DateTime.now();
    _weekStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    _loadWeek();
  }

  void _loadWeek() {
    final end = _weekStart.add(const Duration(days: 7));
    setState(() {
      _entriesFuture = _dao.getEntriesBetween(_weekStart, end);
    });
  }

  int _dayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  Map<int, List<Entry>> _groupByDay(List<Entry> entries) {
    final map = <int, List<Entry>>{};
    for (int i = 0; i < 7; i++) {
      final d = _weekStart.add(Duration(days: i));
      map[_dayKey(d)] = [];
    }
    for (final e in entries) {
      final key = _dayKey(e.date);
      if (map.containsKey(key)) {
        map[key]!.add(e);
      }
    }
    return map;
  }

  double _total(List<Entry> e) => e.fold(0.0, (s, x) => s + x.amount);
  double _food(List<Entry> e) =>
      e.where((x) => x.type == 'food').fold(0.0, (s, x) => s + x.amount);
  double _other(List<Entry> e) =>
      e.where((x) => x.type == 'expense').fold(0.0, (s, x) => s + x.amount);

  String _weekday(int i) =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i];

  void _openDayDetails(DateTime day, List<Entry> entries) {
    if (entries.isEmpty) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_weekday(day.weekday - 1)} • ${day.day}/${day.month}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ...entries.map(
                (e) => ListTile(
                  dense: true,
                  leading: Icon(
                    e.type == 'food' ? Icons.restaurant : Icons.shopping_bag,
                    color: e.type == 'food' ? Colors.green : Colors.blue,
                    size: 20,
                  ),
                  title: Text(e.title),
                  trailing: Text(
                    '₹${e.amount}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dayRow(int index, DateTime day, List<Entry> entries) {
    final food = _food(entries);
    final other = _other(entries);
    final total = food + other;

    return GestureDetector(
      onTap: () => _openDayDetails(day, entries),
      child: Container(
        height: 64,
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Theme.of(context).colorScheme.surfaceVariant,
        ),
        child: Stack(
          children: [
            if (total > 0)
              Column(
                children: [
                  if (food > 0)
                    Flexible(
                      flex: (food / total * 100).round(),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.green.shade300,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  if (other > 0)
                    Flexible(
                      flex: (other / total * 100).round(),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.blue.shade300,
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(16),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_weekday(index)} • ${day.day}/${day.month}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    total == 0 ? '—' : '₹${total.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Entry>>(
      future: _entriesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        final entries = snapshot.data ?? [];
        final grouped = _groupByDay(entries);

        final weekTotal = _total(entries);
        final foodTotal = _food(entries);
        final otherTotal = _other(entries);

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                color: Theme.of(context).colorScheme.surfaceVariant,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'THIS WEEK',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '₹${weekTotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _summaryTile(
                            'Food Spent',
                            foodTotal,
                            Colors.green.shade700,
                          ),
                          _summaryTile(
                            'Other Spent',
                            otherTotal,
                            Colors.blue.shade700,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              ...List.generate(7, (i) {
                final day = _weekStart.add(Duration(days: i));
                return _dayRow(i, day, grouped[_dayKey(day)]!);
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryTile(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10.5,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '₹${value.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
