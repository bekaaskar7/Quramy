bool isEmail(String v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);

bool isPassword(String v) => v.length >= 6;

/// EAN-8, UPC, EAN-13: от 8 до 14 цифр, последняя — контрольная.
bool isBarcode(String v) {
  if (!RegExp(r'^\d{8,14}$').hasMatch(v)) return false;
  var sum = 0;
  for (var i = 0; i < v.length - 1; i++) {
    // Справа налево веса чередуются: 3, 1, 3, 1…
    final weight = (v.length - i).isEven ? 3 : 1;
    sum += int.parse(v[i]) * weight;
  }
  return (10 - sum % 10) % 10 == int.parse(v[v.length - 1]);
}
