/// Sumele de bani rămân text în formatul API-ului (`"1234.50"`): Dart nu are `Decimal`, iar regula
/// proiectului interzice `double` pentru bani. Toate funcțiile de aici lucrează pe șiruri.
library;

final _inputPattern = RegExp(r'^(\d+)(?:[.,](\d{1,2}))?$');
final _apiPattern = RegExp(r'^(-?)(\d+)(?:\.(\d+))?$');

/// `"1234.5"` → `"1.234,50 lei"`; `"-20.00"` → `"-20,00 lei"`.
String formatAmount(String apiAmount) {
  final match = _apiPattern.firstMatch(apiAmount.trim());
  if (match == null) return '$apiAmount lei';

  final sign = match.group(1)!;
  final whole = _groupThousands(match.group(2)!);
  final fraction = (match.group(3) ?? '').padRight(2, '0').substring(0, 2);
  return '$sign$whole,$fraction lei';
}

/// Textul scris de utilizator → suma pentru API, sau `null` dacă nu e o sumă validă și pozitivă.
/// `"12,5"` → `"12.50"`; `"007"` → `"7.00"`; `"0"`, `"1,234"`, `"abc"` → `null`.
String? parseAmountInput(String input) {
  final match = _inputPattern.firstMatch(input.trim());
  if (match == null) return null;

  final whole = match.group(1)!.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final fraction = (match.group(2) ?? '').padRight(2, '0');
  if (RegExp(r'^0+$').hasMatch(whole + fraction)) return null;
  return '$whole.$fraction';
}

/// Suma din API în bani întregi, pentru comparații fără `double`: `"12.5"` → `1250`,
/// `"-3.00"` → `-300`. Aruncă `FormatException` pentru un text care nu e sumă.
int amountToCents(String apiAmount) {
  final match = _apiPattern.firstMatch(apiAmount.trim());
  if (match == null) throw FormatException('Sumă invalidă', apiAmount);
  final fraction = (match.group(3) ?? '').padRight(2, '0').substring(0, 2);
  final cents = int.parse(match.group(2)!) * 100 + int.parse(fraction);
  return match.group(1) == '-' ? -cents : cents;
}

/// Suma din API pentru câmpul de editare: `"12.50"` → `"12,50"`.
String toInputAmount(String apiAmount) => apiAmount.replaceFirst('.', ',');

/// „1 cheltuială”, „5 cheltuieli”, „20 de cheltuieli”.
String formatExpenseCount(int count) =>
    _formatCount(count, one: 'cheltuială', many: 'cheltuieli');

/// „1 venit”, „5 venituri”, „20 de venituri”.
String formatIncomeCount(int count) =>
    _formatCount(count, one: 'venit', many: 'venituri');

/// Regula românească pentru „de”, ca pe web: de la 20 în sus (și la 100, 101... doar dacă
/// ultimele două cifre sunt 00 sau 20–99) numărul se leagă de substantiv prin „de”.
String _formatCount(int count, {required String one, required String many}) {
  if (count == 1) return '1 $one';
  final lastTwo = count % 100;
  final needsDe = count >= 20 && (lastTwo == 0 || lastTwo >= 20);
  return '$count ${needsDe ? 'de ' : ''}$many';
}

String _groupThousands(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
