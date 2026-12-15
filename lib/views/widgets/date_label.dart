const _months = [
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

const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String dateLabel(DateTime date) => isSameDay(date, DateTime.now())
    ? 'Today'
    : '${weekdayNames[date.weekday - 1]}, ${date.day} '
          '${_months[date.month - 1]} ${date.year}';
