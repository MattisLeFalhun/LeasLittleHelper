import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/time_storage.dart';
import '../models/time_entry.dart';
import '../utils/date_formatter.dart';

class TimeEditorDialog extends StatefulWidget {
  final DateTime date;
  final TimeEntry? existingEntry;
  final TimeStorage storage;

  const TimeEditorDialog({
    super.key,
    required this.date,
    this.existingEntry,
    required this.storage,
  });

  @override
  State<TimeEditorDialog> createState() => _TimeEditorDialogState();
}

class _TimeEditorDialogState extends State<TimeEditorDialog> {
  late TextEditingController _hourController;
  late TextEditingController _minuteController;
  final _minuteFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _hourController = TextEditingController(
      text: widget.existingEntry?.hour.toString().padLeft(2, '0') ?? '',
    );
    _minuteController = TextEditingController(
      text: widget.existingEntry?.minute.toString().padLeft(2, '0') ?? '',
    );
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _minuteFocusNode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final hour = int.tryParse(_hourController.text);
    final minute = int.tryParse(_minuteController.text);

    if (hour == null || hour < 0 || hour > 23) {
      _showError('Hour must be between 0 and 23');
      return;
    }
    if (minute == null || minute < 0 || minute > 59) {
      _showError('Minute must be between 0 and 59');
      return;
    }

    await widget.storage.saveTime(widget.date, hour, minute);
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _delete() async {
    await widget.storage.deleteTime(widget.date);
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(formatLongDate(widget.date)),
      content: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 80,
            child: TextField(
              controller: _hourController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32),
              decoration: const InputDecoration(
                hintText: 'HH',
                border: OutlineInputBorder(),
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              onChanged: (value) {
                if (value.length == 2) {
                  _minuteFocusNode.requestFocus();
                }
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              ':',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            width: 80,
            child: TextField(
              controller: _minuteController,
              focusNode: _minuteFocusNode,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32),
              decoration: const InputDecoration(
                hintText: 'MM',
                border: OutlineInputBorder(),
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              onSubmitted: (_) => _save(),
            ),
          ),
        ],
      ),
      actions: [
        if (widget.existingEntry != null)
          TextButton(
            onPressed: _delete,
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
