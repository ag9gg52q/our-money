import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:our_money/core/format/months.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ro'));

  test('prima și ultima zi a lunii', () {
    const december = YearMonth(2026, 12);
    expect(december.firstDay, DateTime(2026, 12, 1));
    expect(december.lastDay, DateTime(2026, 12, 31));
    expect(const YearMonth(2027, 2).lastDay, DateTime(2027, 2, 28));
    expect(const YearMonth(2028, 2).lastDay, DateTime(2028, 2, 29));
  });

  test('shift trece peste schimbarea anului', () {
    expect(const YearMonth(2026, 12).shift(1), const YearMonth(2027, 1));
    expect(const YearMonth(2027, 1).shift(-1), const YearMonth(2026, 12));
    expect(const YearMonth(2026, 5).shift(-17), const YearMonth(2024, 12));
  });

  test('contains și egalitatea', () {
    expect(const YearMonth(2026, 12).contains(DateTime(2026, 12, 23)), isTrue);
    expect(const YearMonth(2026, 12).contains(DateTime(2027, 12, 23)), isFalse);
    expect(YearMonth.of(DateTime(2026, 12, 23)), const YearMonth(2026, 12));
  });

  test('formatări în română', () {
    expect(formatYearMonth(const YearMonth(2026, 12)), 'decembrie 2026');
    expect(formatDayHeader(DateTime(2026, 12, 23)), 'miercuri, 23 decembrie');
    expect(formatShortDate(DateTime(2026, 12, 23)), '23 dec. 2026');
  });

  test('data API-ului, dus-întors', () {
    expect(formatApiDate(DateTime(2026, 3, 5)), '2026-03-05');
    expect(parseApiDate('2026-03-05'), DateTime(2026, 3, 5));
  });
}
