/// Prices use dots for thousands and a comma for decimals: 1.250,50.
final _priceFormat = RegExp(r'^(\d+|\d{1,3}(\.\d{3})+)(,\d{1,2})?$');

/// Longer values cannot be displayed reliably.
const _maxPrice = 999999999.99;

/// Returns null when the text is not a valid price.
double? parsePrice(String text) {
  final value = text.trim();
  if (!_priceFormat.hasMatch(value)) return null;
  final price = double.parse(value.replaceAll('.', '').replaceAll(',', '.'));
  return price > _maxPrice ? null : price;
}

String formatPrice(double price) {
  final parts = price.toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => '.',
  );
  return parts[1] == '00' ? whole : '$whole,${parts[1]}';
}
