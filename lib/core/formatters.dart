const _months = [
  'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
  'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
];

String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String formatDateTime(DateTime d) {
  final dd = d.day.toString().padLeft(2, '0');
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '$dd ${_months[d.month - 1]} ${d.year} • $hh:$mm';
}

String formatHour(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// "Aujourd'hui, 10:24" / "Hier, 10:24" / "12 avr. 2025, 10:24"
String formatChatSeparator(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  final hour = formatHour(d);
  if (diff == 0) return "Aujourd'hui, $hour";
  if (diff == 1) return 'Hier, $hour';
  return '${formatDate(d)}, $hour';
}