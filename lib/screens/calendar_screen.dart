import 'package:flutter/material.dart';
import '../services/time_storage.dart';
import '../models/time_entry.dart';
import '../utils/date_formatter.dart';
import '../widgets/hearts_rain.dart';
import 'time_editor_dialog.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _storage = TimeStorage();
  late DateTime _currentMonth;
  Map<DateTime, TimeEntry> _entries = {};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month, 1);
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final entries = await _storage.getEntriesForMonth(
      _currentMonth.year,
      _currentMonth.month,
    );
    setState(() {
      _entries = entries;
    });
  }

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
    });
    _loadEntries();
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
    });
    _loadEntries();
  }

  Future<void> _editDay(DateTime date) async {
    final entry = _entries[DateTime(date.year, date.month, date.day)];
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => TimeEditorDialog(
        date: date,
        existingEntry: entry,
        storage: _storage,
      ),
    );
    if (result == true && mounted) {
      showHeartsRain(context);
      _loadEntries();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          _buildMonthHeader(),
          _buildWeekdayHeaders(),
          Expanded(child: _buildCalendarGrid()),
        ],
      ),
    );
  }

  Widget _buildMonthHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _previousMonth,
          ),
          Text(
            '${monthNames[_currentMonth.month - 1]} ${_currentMonth.year}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _nextMonth,
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeaders() {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: days
            .map((day) => Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final firstDayOfMonth = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final daysInMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Monday = 1, Sunday = 7 in Dart's weekday
    final startingWeekday = firstDayOfMonth.weekday;
    final leadingEmptyDays = startingWeekday - 1;

    final totalCells = leadingEmptyDays + daysInMonth;
    final rows = (totalCells / 7).ceil();

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 0.8,
      ),
      itemCount: rows * 7,
      itemBuilder: (context, index) {
        if (index < leadingEmptyDays) {
          return const SizedBox();
        }
        final day = index - leadingEmptyDays + 1;
        if (day > daysInMonth) {
          return const SizedBox();
        }
        return _buildDayCell(day, today);
      },
    );
  }

  Widget _buildDayCell(int day, DateTime today) {
    final date = DateTime(_currentMonth.year, _currentMonth.month, day);
    final entry = _entries[date];
    final isToday = date == today;

    return GestureDetector(
      onTap: () => _editDay(date),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isToday
              ? Theme.of(context).colorScheme.primaryContainer
              : entry != null
                  ? Theme.of(context).colorScheme.secondaryContainer
                  : null,
          borderRadius: BorderRadius.circular(8),
          border: isToday
              ? Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                )
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              day.toString(),
              style: TextStyle(
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (entry != null)
              Text(
                entry.formattedTime,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
          ],
        ),
      ),
    );
  }
}
