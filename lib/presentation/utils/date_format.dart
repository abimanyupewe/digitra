const _weekdaysShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _weekdaysLong = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const _monthsShort = [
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
const _monthsLong = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String weekdayShort(DateTime date) => _weekdaysShort[date.weekday - 1];

String weekdayLong(DateTime date) => _weekdaysLong[date.weekday - 1];

String dateShort(DateTime date) => '${date.day} ${_monthsShort[date.month - 1]}';

String dateLong(DateTime date) {
  return '${date.day} ${_monthsLong[date.month - 1]} ${date.year}';
}
