import 'package:intl/intl.dart';

String formatLongDate(DateTime date) {
  final localDate = date.toLocal();
  final day = localDate.day;

  return '${_ordinalDay(day)} ${DateFormat('MMM, y').format(localDate)}';
}

String _ordinalDay(int day) {
  if (day >= 11 && day <= 13) {
    return '${day}th';
  }

  return switch (day % 10) {
    1 => '${day}st',
    2 => '${day}nd',
    3 => '${day}rd',
    _ => '${day}th',
  };
}