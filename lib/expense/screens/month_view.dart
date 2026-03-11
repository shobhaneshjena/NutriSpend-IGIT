import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../data/expense_dao.dart';
import '../models/expense.dart';

class MonthView extends StatefulWidget {
  @override
  State<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends State<MonthView> {
  final EntryDao _dao = EntryDao();
  late Future<List<Entry>> _entriesFuture;

  DateTime _currentMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadMonth();
  }

  void _loadMonth() {
    final start = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final end = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);

    setState(() {
      _entriesFuture = _dao.getEntriesBetween(start, end);
    });
  }

  Map<int, List<Entry>> _groupByDay(List<Entry> entries) {
    final map = <int, List<Entry>>{};
    for (final e in entries) {
      map.putIfAbsent(e.date.day, () => []);
      map[e.date.day]!.add(e);
    }
    return map;
  }

  double _foodTotal(List<Entry> e) =>
      e.where((x) => x.type == 'food').fold(0.0, (s, x) => s + x.amount);

  double _otherTotal(List<Entry> e) =>
      e.where((x) => x.type == 'expense').fold(0.0, (s, x) => s + x.amount);

  double _monthTotal(List<Entry> e) => e.fold(0.0, (s, x) => s + x.amount);

  String _monthName(int m) => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ][m - 1];

  void _openMonthPicker() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.6,
          ),
          itemCount: 12,
          itemBuilder: (_, i) {
            final month = i + 1;
            final selected = month == _currentMonth.month;

            return GestureDetector(
              onTap: () {
                Navigator.pop(context);
                setState(() {
                  _currentMonth = DateTime(_currentMonth.year, month);
                  _loadMonth();
                });
              },
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.surfaceVariant,
                ),
                child: Text(
                  _monthName(month),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                    color: selected ? Colors.white : Colors.black87,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openDayDetails(int day, List<Entry> entries) {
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
                '${_monthName(_currentMonth.month)} $day',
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

  Widget _dayCell(int day, List<Entry>? entries) {
    final food = entries == null ? 0.0 : _foodTotal(entries);
    final other = entries == null ? 0.0 : _otherTotal(entries);
    final total = food + other;

    return GestureDetector(
      onTap: entries == null ? null : () => _openDayDetails(day, entries),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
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
                            top: Radius.circular(14),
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
                            bottom: Radius.circular(14),
                          ),
                        ),
                      ),
                    ),
                ],
              ),

            Positioned(
              top: 8,
              left: 8,
              child: Text(
                day.toString(),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(
      _currentMonth.year,
      _currentMonth.month,
    );
    final startOffset = firstDay.weekday % 7;

    return FutureBuilder<List<Entry>>(
      future: _entriesFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final entries = snapshot.data!;
        final grouped = _groupByDay(entries);

        final total = _monthTotal(entries);
        final food = _foodTotal(entries);
        final other = _otherTotal(entries);

        final totalCells = startOffset + daysInMonth;

        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: GestureDetector(
                  onTap: _openMonthPicker,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${_monthName(_currentMonth.month)} '
                        '${_currentMonth.year}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.expand_more),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: const [
                    _Weekday('Sun'),
                    _Weekday('Mon'),
                    _Weekday('Tue'),
                    _Weekday('Wed'),
                    _Weekday('Thu'),
                    _Weekday('Fri'),
                    _Weekday('Sat'),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              GridView.builder(
                padding: const EdgeInsets.all(12),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.75,
                ),
                itemCount: totalCells,
                itemBuilder: (_, index) {
                  if (index < startOffset) return const SizedBox();
                  final day = index - startOffset + 1;
                  if (day > daysInMonth) return const SizedBox();
                  return _dayCell(day, grouped[day]);
                },
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _summaryTile('Total', total, Colors.black),
                        _summaryTile('Food', food, Colors.green.shade700),
                        _summaryTile('Other', other, Colors.blue.shade700),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MONTHLY BREAKDOWN',
                          style: TextStyle(
                            fontSize: 12,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 16),

                        _horizontalBar(
                          label: 'Total',
                          amount: total,
                          max: total,
                          color: Colors.black,
                        ),
                        const SizedBox(height: 14),

                        _horizontalBar(
                          label: 'Food',
                          amount: food,
                          max: total,
                          color: Colors.green.shade500,
                        ),
                        const SizedBox(height: 14),

                        _horizontalBar(
                          label: 'Other',
                          amount: other,
                          max: total,
                          color: Colors.blue.shade500,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _horizontalBar({
    required String label,
    required double amount,
    required double max,
    required Color color,
  }) {
    final ratio = max == 0 ? 0.0 : amount / max;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              '₹${amount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Container(
            height: 10,
            color: Colors.grey.shade200,
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: ratio.clamp(0.0, 1.0),
              child: Container(color: color),
            ),
          ),
        ),
      ],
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

class _Weekday extends StatelessWidget {
  final String label;
  const _Weekday(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
        color: Colors.grey.shade600,
      ),
    );
  }
}
