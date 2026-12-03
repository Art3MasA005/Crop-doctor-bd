import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// One stored account, exactly as persisted.
class StoredAccount {
  const StoredAccount({
    required this.name,
    required this.phone,
    required this.division,
    required this.passwordRecord,
    this.photoPath,
  });

  final String name;

  /// The 10 significant digits, see `PhoneNumber.significant`.
  final String phone;
  final String division;

  /// Output of `PasswordHasher.hash`; never the password itself.
  final String passwordRecord;
  final String? photoPath;

  StoredAccount copyWith({String? name, String? phone, String? division}) => StoredAccount(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    division: division ?? this.division,
    passwordRecord: passwordRecord,
    photoPath: photoPath,
  );

  /// [path] null removes the photo, which [copyWith] cannot express.
  StoredAccount withPhoto(String? path) =>
      StoredAccount(name: name, phone: phone, division: division, passwordRecord: passwordRecord, photoPath: path);

  Map<String, Object?> toJson() => {
    'name': name,
    'phone': phone,
    'division': division,
    'password': passwordRecord,
    'photo': photoPath,
  };

  factory StoredAccount.fromJson(Map<String, Object?> json) => StoredAccount(
    name: json['name']! as String,
    phone: json['phone']! as String,
    division: json['division']! as String,
    passwordRecord: json['password']! as String,
    photoPath: json['photo'] as String?,
  );
}

/// Accounts and the signed-in phone number in SharedPreferences.
///
/// Keys are versioned so a later schema change can migrate instead of
/// misreading old data.
class AccountStore {
  const AccountStore(this._prefs);

  final SharedPreferences _prefs;

  static const _accountsKey = 'accounts.v1';
  static const _signedInKey = 'session.v1.phone';

  Map<String, StoredAccount> _readAll() {
    final raw = _prefs.getString(_accountsKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, Object?>;
    return decoded.map((phone, json) => MapEntry(phone, StoredAccount.fromJson(json! as Map<String, Object?>)));
  }

  StoredAccount? find(String phone) => _readAll()[phone];

  Future<void> save(StoredAccount account) async {
    final all = _readAll()..[account.phone] = account;
    await _writeAll(all);
  }

  /// Stores [account] and drops the record under [previousPhone] in one
  /// write, so moving an account to a new number never leaves two copies
  /// or none.
  Future<void> move(String previousPhone, StoredAccount account) async {
    final all = _readAll()
      ..remove(previousPhone)
      ..[account.phone] = account;
    await _writeAll(all);
  }

  Future<void> remove(String phone) async {
    final all = _readAll()..remove(phone);
    await _writeAll(all);
  }

  Future<void> _writeAll(Map<String, StoredAccount> all) =>
      _prefs.setString(_accountsKey, jsonEncode(all.map((phone, a) => MapEntry(phone, a.toJson()))));

  String? get signedInPhone => _prefs.getString(_signedInKey);

  Future<void> setSignedInPhone(String? phone) =>
      phone == null ? _prefs.remove(_signedInKey) : _prefs.setString(_signedInKey, phone);
}
