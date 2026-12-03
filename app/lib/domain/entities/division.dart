/// The eight administrative divisions of Bangladesh, in the order the sign-up
/// form lists them.
enum Division {
  barishal,
  chattogram,
  dhaka,
  khulna,
  mymensingh,
  rajshahi,
  rangpur,
  sylhet;

  static Division? fromName(String? value) {
    for (final division in Division.values) {
      if (division.name == value) return division;
    }
    return null;
  }
}
