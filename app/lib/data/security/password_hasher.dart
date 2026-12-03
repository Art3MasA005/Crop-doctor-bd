import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Salted PBKDF2-HMAC-SHA256 for passwords kept on the phone.
///
/// Accounts are local until the owner picks a backend, but a plain password in
/// SharedPreferences would still be readable on a rooted or backed-up phone,
/// and farmers reuse PINs. The work runs in a short-lived isolate so the
/// sign-in button's pulsing dots never stutter.
class PasswordHasher {
  const PasswordHasher({this.iterations = defaultIterations});

  /// Chosen so one hash takes a few hundred milliseconds on a low-end phone:
  /// slow enough to make guessing expensive, fast enough to hide inside the
  /// 1000 ms the submit button already shows its loading dots for.
  static const defaultIterations = 20000;
  static const _saltBytes = 16;
  static const _keyBytes = 32;
  static const _scheme = 'pbkdf2-sha256';

  final int iterations;

  /// Returns a self-describing record: `scheme$iterations$salt$hash`.
  Future<String> hash(String password) async {
    final salt = _randomSalt();
    final key = await _derive(password, salt, iterations);
    return [_scheme, iterations, base64Encode(salt), base64Encode(key)].join(r'$');
  }

  Future<bool> verify(String password, String record) async {
    final parts = record.split(r'$');
    if (parts.length != 4 || parts[0] != _scheme) return false;
    final rounds = int.tryParse(parts[1]);
    if (rounds == null) return false;
    final key = await _derive(password, base64Decode(parts[2]), rounds);
    return _constantTimeEquals(key, base64Decode(parts[3]));
  }

  static Uint8List _randomSalt() {
    final random = Random.secure();
    return Uint8List.fromList(List<int>.generate(_saltBytes, (_) => random.nextInt(256)));
  }

  static Future<Uint8List> _derive(String password, List<int> salt, int rounds) {
    final passwordBytes = utf8.encode(password);
    return Isolate.run(() => pbkdf2(passwordBytes, salt, rounds, _keyBytes));
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}

/// RFC 8018 PBKDF2 with HMAC-SHA256. Public for the RFC test vectors.
Uint8List pbkdf2(List<int> password, List<int> salt, int rounds, int length) {
  final hmac = Hmac(sha256, password);
  final out = BytesBuilder();
  for (var block = 1; out.length < length; block++) {
    final blockIndex = [block >> 24, block >> 16, block >> 8, block].map((b) => b & 0xff);
    var u = hmac.convert([...salt, ...blockIndex]).bytes;
    final t = List<int>.of(u);
    for (var i = 1; i < rounds; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < t.length; j++) {
        t[j] ^= u[j];
      }
    }
    out.add(t);
  }
  return Uint8List.sublistView(out.toBytes(), 0, length);
}
