/// Prima literă mare, pentru titluri: „decembrie 2026” → „Decembrie 2026”.
String capitalize(String text) =>
    text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';
