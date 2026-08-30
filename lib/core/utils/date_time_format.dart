/// Shared friendly date/time formatting, hand-rolled rather than pulling in
/// `intl` for a handful of display strings (CLAUDE.md section 18: no new
/// package unless genuinely necessary). Used by the Follow-ups feature,
/// which needs both a date and a time — the existing `formatShortDate`
/// helpers scattered across detail screens are date-only and left as-is.
library;

const _monthAbbreviations = [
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

/// e.g. "27 Aug 2026".
String formatFriendlyDate(DateTime dt) {
  final local = dt.toLocal();
  return '${local.day} ${_monthAbbreviations[local.month - 1]} ${local.year}';
}

/// e.g. "10:30 AM".
String formatFriendlyTime(DateTime dt) {
  final local = dt.toLocal();
  final hour24 = local.hour;
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = hour24 < 12 ? 'AM' : 'PM';
  return '$hour12:$minute $period';
}

/// e.g. "27 Aug 2026, 10:30 AM".
String formatFriendlyDateTime(DateTime dt) => '${formatFriendlyDate(dt)}, ${formatFriendlyTime(dt)}';
