/// Formats a saved date in a friendly, compact way.
String formatSavedDate(DateTime date) {
  const months = [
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
  ];
  final hour24 = date.hour;
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final ampm = hour24 >= 12 ? 'PM' : 'AM';
  final time = '$hour12:$minute $ampm';

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  if (day == today) return 'Today · $time';
  if (day == today.subtract(const Duration(days: 1))) {
    return 'Yesterday · $time';
  }
  return '${date.day} ${months[date.month - 1]} ${date.year} · $time';
}
