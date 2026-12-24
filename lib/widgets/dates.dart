import 'package:clock/clock.dart';

const monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December',
];

/// From Sunday, like [MaterialLocalizations.firstDayOfWeekIndex].
const weekdayNames = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

/// "Tu 22"
String weekdayText(DateTime d) => '${weekdayNames[d.weekday % 7]} ${d.day}';

/// "December", or "December 2025" in another year.
String monthText(DateTime d) =>
    '${monthNames[d.month - 1]}${d.year == clock.now().year ? '' : ' ${d.year}'}';

/// "22 December", or "22 December 2025" in another year.
String dateText(DateTime d) => '${d.day} ${monthText(d)}';
