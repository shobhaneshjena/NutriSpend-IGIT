import 'package:flutter/material.dart';
import '../data/expense_dao.dart';
import '../models/expense.dart';

class AddEntrySheet extends StatefulWidget {
  final Entry? entry;

  const AddEntrySheet({this.entry, Key? key}) : super(key: key);

  @override
  State<AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<AddEntrySheet> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();

  final EntryDao _dao = EntryDao();

  String _type = 'expense';
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();

    if (widget.entry != null) {
      _titleController.text = widget.entry!.title;
      _amountController.text = widget.entry!.amount.toString();
      _categoryController.text = widget.entry!.category;
      _type = widget.entry!.type;
      _selectedDate = widget.entry!.date;
    }
  }

  Future<void> _save() async {
    if (_titleController.text.isEmpty ||
        _amountController.text.isEmpty) return;

    final entry = Entry(
      id: widget.entry?.id,
      title: _titleController.text,
      amount: double.parse(_amountController.text),
      type: _type,
      category: _categoryController.text,
      date: _selectedDate,
    );

    if (widget.entry == null) {
      await _dao.insertEntry(entry);
    } else {
      await _dao.updateEntry(entry);
    }

    Navigator.pop(context, true);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.entry == null ? 'Add Entry' : 'Edit Entry',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: RadioListTile(
                    title: const Text('Expense'),
                    value: 'expense',
                    groupValue: _type,
                    onChanged: (v) => setState(() => _type = v!),
                  ),
                ),
                Expanded(
                  child: RadioListTile(
                    title: const Text('Food'),
                    value: 'food',
                    groupValue: _type,
                    onChanged: (v) => setState(() => _type = v!),
                  ),
                ),
              ],
            ),

            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            TextField(
              controller: _categoryController,
              decoration: const InputDecoration(labelText: 'Category'),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Text(
                  'Date: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                ),
                const Spacer(),
                TextButton(
                  onPressed: _pickDate,
                  child: const Text('Pick Date'),
                ),
              ],
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _save,
              child: const Text('Save'),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
