const _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

/// Writes a number with the digits of the language: 12 → "১২" in Bangla.
String localizedNumber(int number, String languageCode) {
  final digits = number.toString();
  if (languageCode != 'bn') return digits;
  return digits.split('').map((d) => _bnDigits[int.parse(d)]).join();
}
