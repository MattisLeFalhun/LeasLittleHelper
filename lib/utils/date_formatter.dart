const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];

String formatLongDate(DateTime date) {
  return '${monthNames[date.month - 1]} ${date.day}, ${date.year}';
}
