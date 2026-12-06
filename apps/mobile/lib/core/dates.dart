/// Dates en français, sans dépendance (pas d'intl : APK plus léger).
library;

const _jours = [
  'Lundi',
  'Mardi',
  'Mercredi',
  'Jeudi',
  'Vendredi',
  'Samedi',
  'Dimanche',
];
const _initialesJours = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
const _moisCourts = [
  'janv.',
  'févr.',
  'mars',
  'avr.',
  'mai',
  'juin',
  'juil.',
  'août',
  'sept.',
  'oct.',
  'nov.',
  'déc.',
];

String _two(int n) => n.toString().padLeft(2, '0');

DateTime startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// « 14:12 »
String formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// « 06/12/2026 »
String formatShortDate(DateTime d) =>
    '${_two(d.day)}/${_two(d.month)}/${d.year}';

/// « Samedi 6 déc. 2026 à 14:12 »
String formatLongDateTime(DateTime d) =>
    '${_jours[d.weekday - 1]} ${d.day} ${_moisCourts[d.month - 1]} '
    '${d.year} à ${formatTime(d)}';

/// « L », « M »… pour les axes de graphique.
String weekdayInitial(DateTime d) => _initialesJours[d.weekday - 1];

/// « Aujourd'hui », « Hier » ou « Jeudi 4 déc. ».
String formatDayLabel(DateTime d, DateTime now) {
  if (isSameDay(d, now)) return "Aujourd'hui";
  if (isSameDay(d, now.subtract(const Duration(days: 1)))) return 'Hier';
  return '${_jours[d.weekday - 1]} ${d.day} ${_moisCourts[d.month - 1]}';
}

/// « Il y a 10 min », « 14:12 », « Hier ».
String formatRelative(DateTime d, DateTime now) {
  final diff = now.difference(d);
  if (diff.inMinutes < 1) return "À l'instant";
  if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
  if (isSameDay(d, now)) return formatTime(d);
  return formatDayLabel(d, now);
}
