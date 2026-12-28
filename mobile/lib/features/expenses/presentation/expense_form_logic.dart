/// Validarea formularului de cheltuială și împărțirea erorilor serverului, ca funcții pure
/// (testabile fără ecran). Mesajele sunt aceleași ca ale backend-ului.
library;

import '../../../core/api/api_exception.dart';
import '../../../core/format/money.dart';

const emptyFieldMessage = 'Acest câmp nu poate fi gol.';
const invalidAmountMessage =
    'Introdu o sumă mai mare decât 0, cu cel mult 2 zecimale (ex. 12,50).';
const invalidLinkMessage = 'Linkul trebuie să înceapă cu http:// sau https://.';

/// Câmpurile care au un loc pe ecran; erorile lor apar sub câmp.
const formFields = {
  'date',
  'category',
  'subcategory',
  'person',
  'store',
  'note',
  'link',
  'amount',
};

String? validateRequiredText(String? value) =>
    (value == null || value.trim().isEmpty) ? emptyFieldMessage : null;

String? validateRequiredChoice(String? value) =>
    (value == null || value.isEmpty) ? emptyFieldMessage : null;

String? validateAmount(String? value) {
  if (value == null || value.trim().isEmpty) return emptyFieldMessage;
  return parseAmountInput(value) == null ? invalidAmountMessage : null;
}

String? validateLink(String? value) {
  final link = value?.trim() ?? '';
  if (link.isEmpty) return null;
  final lower = link.toLowerCase();
  return (lower.startsWith('http://') || lower.startsWith('https://'))
      ? null
      : invalidLinkMessage;
}

/// Eroarea serverului pentru un câmp de pe ecran (afișată sub el), dacă există.
String? serverFieldError(ApiException? error, String field) =>
    error?.fieldErrors[field]?.first;

/// Mesajul pentru banda de deasupra formularului: erorile generale (`non_field_errors`, rețea,
/// server) și cele pe câmpuri care nu există pe ecran (ex. `debts` — suma sub totalul
/// datoriilor deschise). `null` dacă toate erorile au deja un loc sub câmpurile lor.
String? bannerMessage(ApiException? error) {
  if (error == null) return null;
  if (error.fieldErrors.isEmpty) return error.message;
  for (final entry in error.fieldErrors.entries) {
    if (!formFields.contains(entry.key) && entry.value.isNotEmpty) {
      return entry.value.first;
    }
  }
  return null;
}
