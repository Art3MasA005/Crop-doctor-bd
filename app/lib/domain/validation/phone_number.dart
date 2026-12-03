/// A Bangladeshi mobile number, stored as its 10 significant digits
/// (`1XXXXXXXXX`), without the `+880` country code or the leading 0.
class PhoneNumber {
  const PhoneNumber._(this.significant);

  /// Rule from the design handoff: digits only, strip a leading 880 or 0,
  /// then match `^1[3-9]\d{8}$` (operator prefixes 013-019).
  static final _pattern = RegExp(r'^1[3-9]\d{8}$');

  final String significant;

  /// Returns null when [input] is not a valid Bangladeshi mobile number.
  static PhoneNumber? tryParse(String input) {
    final digits = normalise(input);
    return _pattern.hasMatch(digits) ? PhoneNumber._(digits) : null;
  }

  /// Whatever digits were typed, without checking them. Only for the
  /// temporary open sign-in (see `SignInPolicy.acceptAny`).
  factory PhoneNumber.unverified(String input) => PhoneNumber._(normalise(input));

  /// Rebuilds a stored number. Numbers saved by the open sign-in may not be
  /// valid, so this keeps them as they are.
  factory PhoneNumber.fromStorage(String significant) => tryParse(significant) ?? PhoneNumber._(significant);

  bool get isValid => _pattern.hasMatch(significant);

  static String normalise(String input) =>
      input.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^880'), '').replaceFirst(RegExp(r'^0'), '');

  /// The local display form used in toasts and the profile: `01712-345678`.
  /// An unverified number is shown exactly as typed.
  String get display {
    if (!isValid) return significant;
    final local = '0$significant';
    return '${local.substring(0, 5)}-${local.substring(5)}';
  }

  @override
  bool operator ==(Object other) => other is PhoneNumber && other.significant == significant;

  @override
  int get hashCode => significant.hashCode;

  @override
  String toString() => display;
}
