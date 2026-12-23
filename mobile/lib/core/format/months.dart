import 'package:intl/intl.dart';

/// O lună dintr-un an (ex. decembrie 2026), fără zi și fără oră.
class YearMonth {
  const YearMonth(this.year, this.month) : assert(month >= 1 && month <= 12);

  factory YearMonth.of(DateTime date) => YearMonth(date.year, date.month);

  factory YearMonth.current() => YearMonth.of(DateTime.now());

  final int year;
  final int month;

  /// Luna mutată cu [delta] luni (negativ = înapoi); trece corect peste schimbarea anului.
  YearMonth shift(int delta) {
    final index = year * 12 + (month - 1) + delta;
    return YearMonth(index ~/ 12, index % 12 + 1);
  }

  DateTime get firstDay => DateTime(year, month);

  /// Ziua 0 a lunii următoare este ultima zi a lunii curente.
  DateTime get lastDay => DateTime(year, month + 1, 0);

  bool contains(DateTime date) => date.year == year && date.month == month;

  @override
  bool operator ==(Object other) =>
      other is YearMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => '$year-${month.toString().padLeft(2, '0')}';
}

/// „decembrie 2026”.
String formatYearMonth(YearMonth month) =>
    DateFormat('LLLL yyyy', 'ro').format(month.firstDay);

/// „miercuri, 23 decembrie” — antetul unei zile în listă și data de pe Acasă.
String formatDayHeader(DateTime date) =>
    DateFormat('EEEE, d MMMM', 'ro').format(date);

/// „23 dec. 2026” — data scurtă, ca pe web.
String formatShortDate(DateTime date) =>
    DateFormat('d MMM yyyy', 'ro').format(date);

/// Data în formatul API-ului: `"2026-12-23"`.
String formatApiDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

/// `"2026-12-23"` → data locală, la miezul nopții.
DateTime parseApiDate(String value) {
  final date = DateTime.parse(value);
  return DateTime(date.year, date.month, date.day);
}
