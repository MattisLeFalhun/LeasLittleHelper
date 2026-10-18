import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/time_storage.dart';
import '../utils/date_formatter.dart';
import '../widgets/hearts_rain.dart';
import '../widgets/love_message_modal.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _hourController = TextEditingController();
  final _minuteController = TextEditingController();
  final _hourFocusNode = FocusNode();
  final _minuteFocusNode = FocusNode();
  final _storage = TimeStorage();
  bool _saved = false;

  DateTime get _shiftDate => DateTime.now().subtract(const Duration(days: 1));

  @override
  void initState() {
    super.initState();
    _loadYesterdayEntry();
  }

  Future<void> _loadYesterdayEntry() async {
    final entry = await _storage.getTime(_shiftDate);
    if (entry != null) {
      setState(() {
        _hourController.text = entry.hour.toString().padLeft(2, '0');
        _minuteController.text = entry.minute.toString().padLeft(2, '0');
      });
    }
  }

  Future<void> _saveTime() async {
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

    await _storage.saveTime(_shiftDate, hour, minute);
    if (mounted) {
      showHeartsRain(context);
      showLoveMessageModal(context);
    }
    setState(() {
      _saved = true;
    });
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _saved = false;
        });
      }
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _hourFocusNode.dispose();
    _minuteFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lea's Little Helper"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Log your shift end time',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              formatLongDate(_shiftDate),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _hourController,
                    focusNode: _hourFocusNode,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 48),
                    decoration: const InputDecoration(
                      hintText: 'HH',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(vertical: 16),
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
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    ':',
                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _minuteController,
                    focusNode: _minuteFocusNode,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 48),
                    decoration: const InputDecoration(
                      hintText: 'MM',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                    onSubmitted: (_) => _saveTime(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _saveTime,
              icon: Icon(_saved ? Icons.check : Icons.save),
              label: Text(_saved ? 'Saved!' : 'Save'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                backgroundColor: _saved ? Colors.green : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

}
