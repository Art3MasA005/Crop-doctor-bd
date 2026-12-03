import '../validation/phone_number.dart';
import 'division.dart';

/// A person with an account on this phone.
class AppUser {
  const AppUser({required this.name, required this.phone, this.division, this.photoPath});

  final String name;
  final PhoneNumber phone;

  /// Null for someone who signed in without an account (open sign-in).
  final Division? division;

  /// Local file path of the profile photo, if one was added.
  final String? photoPath;

  /// Whether a stored account stands behind this user. Someone let in by the
  /// open sign-in (`SignInPolicy.acceptAny`) has only a number: Profile shows
  /// their details but cannot save them until they create an account.
  bool get hasAccount => division != null;

  /// "Hi, Rahima" uses the first word of the name.
  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  /// The avatar falls back to this when there is no photo. One rune is enough:
  /// a Bangla initial is a single consonant code point.
  String get initial {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '';
    return String.fromCharCode(trimmed.runes.first).toUpperCase();
  }

  AppUser copyWith({String? name, PhoneNumber? phone, Division? division}) => AppUser(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    division: division ?? this.division,
    photoPath: photoPath,
  );

  /// [path] null removes the photo, which [copyWith] cannot express.
  AppUser withPhoto(String? path) => AppUser(name: name, phone: phone, division: division, photoPath: path);
}
