// Date and time text helpers. The server sends clinic-local text
// ("2026-10-12", "09:30"), so the phone's time zone is never applied to it.

const List<String> monthNames = [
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

/// Monday first, to match [DateTime.weekday].
const List<String> dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

DateTime parseDate(String date) {
  final p = date.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]);
}

String isoDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String addDays(String date, int days) =>
    isoDate(parseDate(date).add(Duration(days: days)));

String weekdayName(String date) => dayNames[parseDate(date).weekday - 1];

/// "Oct 12"
String monthDay(String date) {
  final d = parseDate(date);
  return '${monthNames[d.month - 1]} ${d.day}';
}

/// "Mon, Oct 12"
String longDate(String date) => '${weekdayName(date)}, ${monthDay(date)}';

/// "13:30" becomes "1:30 PM".
String time12(String time) {
  final hour = int.parse(time.substring(0, 2));
  final minutes = time.substring(3);
  final h = hour % 12 == 0 ? 12 : hour % 12;
  return '$h:$minutes ${hour < 12 ? 'AM' : 'PM'}';
}
