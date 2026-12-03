/// Strength shown by the meter under the sign-up password field.
enum PasswordStrength {
  none,
  weak,
  good,
  strong;

  /// Formula from the design handoff: 0 if empty, 1 if under 6 characters,
  /// otherwise 1 + (has a letter and a digit) + (length >= 10 or has a symbol).
  static PasswordStrength of(String password) {
    if (password.isEmpty) return none;
    if (password.length < 6) return weak;
    final hasLetterAndDigit =
        RegExp(r'\d').hasMatch(password) && RegExp(r'[a-z]', caseSensitive: false).hasMatch(password);
    final isLongOrHasSymbol = password.length >= 10 || RegExp(r'[^a-z0-9]', caseSensitive: false).hasMatch(password);
    return values[1 + (hasLetterAndDigit ? 1 : 0) + (isLongOrHasSymbol ? 1 : 0)];
  }

  /// Filled segments of the three-segment meter.
  int get segments => index;
}
