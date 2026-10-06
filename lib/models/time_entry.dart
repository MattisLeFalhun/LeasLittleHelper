class TimeEntry {
  final DateTime date;
  final int hour;
  final int minute;

  TimeEntry({
    required this.date,
    required this.hour,
    required this.minute,
  });

  String get formattedTime {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
