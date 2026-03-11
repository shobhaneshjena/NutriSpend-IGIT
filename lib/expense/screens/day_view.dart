import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../data/expense_dao.dart';
import '../models/expense.dart';
import '../widgets/add_entry_sheet.dart';

class DayView extends StatefulWidget {
  const DayView({super.key});

  @override
  State<DayView> createState() => DayViewState();
}

class DayViewState extends State<DayView> {
  final EntryDao _dao = EntryDao();
  late Future<List<Entry>> _entriesFuture;

  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));

    setState(() {
      _entriesFuture = _dao.getEntriesBetween(start, end);
    });
  }

  double _total(List<Entry> entries) =>
      entries.fold(0.0, (sum, e) => sum + e.amount);

  double _foodTotal(List<Entry> entries) =>
      entries.where((e) => e.type == 'food').fold(0.0, (s, e) => s + e.amount);

  double _otherTotal(List<Entry> entries) => entries
      .where((e) => e.type == 'expense')
      .fold(0.0, (s, e) => s + e.amount);

  void _onEntryTap(Entry entry) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Edit'),
            onTap: () async {
              Navigator.pop(context);
              final updated = await showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => AddEntrySheet(entry: entry),
              );
              if (updated == true) reload();
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Delete'),
            onTap: () async {
              await _dao.deleteEntry(entry.id!);
              Navigator.pop(context);
              reload();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildChart(double food, double other) {
    if (food == 0 && other == 0) return const SizedBox();

    return SizedBox(
      height: 160,
      child: PieChart(
        PieChartData(
          centerSpaceRadius: 45,
          sectionsSpace: 3,
          sections: [
            PieChartSectionData(
              value: food,
              title: 'Food',
              color: Colors.green.shade400,
              radius: 40,
              titleStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            PieChartSectionData(
              value: other,
              title: 'Other',
              color: Colors.blue.shade400,
              radius: 40,
              titleStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryTile(String label, double amount, Color color) {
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
          '₹${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Widget _entryCard(Entry e) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: Icon(
          e.type == 'food' ? Icons.restaurant : Icons.shopping_bag,
          size: 20,
          color: e.type == 'food' ? Colors.green : Colors.blue,
        ),
        title: Text(
          e.title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          '${e.category} • '
          '${e.date.hour}:${e.date.minute.toString().padLeft(2, '0')}',
          style: const TextStyle(fontSize: 12, letterSpacing: 0.2),
        ),
        trailing: Text(
          '₹${e.amount}',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: 0.2,
          ),
        ),
        onTap: () => _onEntryTap(e),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Entry>>(
        future: _entriesFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final entries = snapshot.data!;
          final total = _total(entries);
          final food = _foodTotal(entries);
          final other = _otherTotal(entries);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TOTAL SPENT TODAY',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '₹${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _summaryTile(
                              'Food Spent',
                              food,
                              Colors.green.shade600,
                            ),
                            _summaryTile(
                              'Other Spent',
                              other,
                              Colors.blue.shade600,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                _buildChart(food, other),

                const SizedBox(height: 20),

                Text(
                  'ENTRIES',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),

                if (entries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        'No entries today',
                        style: TextStyle(letterSpacing: 0.3),
                      ),
                    ),
                  )
                else
                  Column(
                    children: entries
                        .map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: _entryCard(e),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
