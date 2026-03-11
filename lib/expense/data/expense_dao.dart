import 'database.dart';
import '../models/expense.dart';

class EntryDao {
  Future<void> insertEntry(Entry entry) async {
    final db = await AppDatabase.database;
    await db.insert('entries', entry.toMap());
  }

  Future<void> updateEntry(Entry entry) async {
    final db = await AppDatabase.database;
    await db.update(
      'entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<void> deleteEntry(int id) async {
    final db = await AppDatabase.database;
    await db.delete(
      'entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Entry>> getEntriesBetween(DateTime start, DateTime end) async {
    final db = await AppDatabase.database;

    final result = await db.query(
      'entries',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      ],
      orderBy: 'date DESC',
    );

    return result.map((e) => Entry.fromMap(e)).toList();
  }
}
