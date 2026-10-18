import 'package:shared_preferences/shared_preferences.dart';
import '../models/time_entry.dart';

class TimeStorage {
  static const String _prefix = 'time_entry_';

  Future<void> saveTime(DateTime date, int hour, int minute) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _prefix + TimeEntry.dateKey(date);
    final value = '$hour:$minute';
    await prefs.setString(key, value);
  }

  Future<void> deleteTime(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _prefix + TimeEntry.dateKey(date);
    await prefs.remove(key);
  }

  Future<TimeEntry?> getTime(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _prefix + TimeEntry.dateKey(date);
    final value = prefs.getString(key);
    return _parseTimeEntry(date, value);
  }

  Future<Map<DateTime, TimeEntry>> getEntriesForMonth(int year, int month) async {
    final prefs = await SharedPreferences.getInstance();
    final entries = <DateTime, TimeEntry>{};

    final daysInMonth = DateTime(year, month + 1, 0).day;
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final key = _prefix + TimeEntry.dateKey(date);
      final value = prefs.getString(key);
      final entry = _parseTimeEntry(date, value);
      if (entry != null) {
        entries[date] = entry;
      }
    }
    return entries;
  }

  TimeEntry? _parseTimeEntry(DateTime date, String? value) {
    if (value == null) return null;

    final parts = value.split(':');
    if (parts.length != 2) return null;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;

    return TimeEntry(date: date, hour: hour, minute: minute);
  }
}
