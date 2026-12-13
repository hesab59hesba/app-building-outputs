/// Formats an amount as a plain USD string, e.g. `12.50`.
String formatMoney(double amount) => '\$${amount.toStringAsFixed(2)}';

/// Formats a date as `yyyy-MM-dd`.
String formatDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
