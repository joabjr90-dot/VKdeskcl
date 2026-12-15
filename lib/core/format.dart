/// Formatea un monto como `$1,234.50`.
String formatMoney(num value) {
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final digits = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  final sign = value < 0 ? '-' : '';
  return '$sign\$$buffer.${parts[1]}';
}

/// Convierte texto escrito por una persona a número.
/// Acepta `12.5`, `12,5` y `1,250.50`. Devuelve null si no es un número.
double? parseMoney(String input) {
  var text = input.trim().replaceAll(RegExp(r'[\s\$]'), '');
  if (text.isEmpty) return null;
  if (text.contains(',') && text.contains('.')) {
    text = text.replaceAll(',', '');
  } else {
    text = text.replaceAll(',', '.');
  }
  return double.tryParse(text);
}

const _months = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

/// `14 dic 2026`
String formatDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';

/// `14 dic · 18:27`
String formatDateTime(DateTime date) {
  final hh = date.hour.toString().padLeft(2, '0');
  final mm = date.minute.toString().padLeft(2, '0');
  return '${date.day} ${_months[date.month - 1]} · $hh:$mm';
}
