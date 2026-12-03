import 'dart:typed_data';

import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../repositories/profile_photo_store.dart';

/// Adds, replaces and removes the profile photo, keeping the account and the
/// files in step: the old file is deleted only once the account no longer
/// points at it, so a failure never leaves the account on a missing file.
class ProfilePhoto {
  const ProfilePhoto(this._repository, this._store);

  final AuthRepository _repository;
  final ProfilePhotoStore _store;

  /// Throws [ProfilePhotoRejected] if [picked] is not a usable picture.
  Future<AppUser> change(AppUser user, Uint8List picked) async {
    final path = await _store.saveSquare(picked);
    final updated = await _repository.setPhoto(user.phone, path);
    await _deleteOld(user.photoPath);
    return updated;
  }

  Future<AppUser> remove(AppUser user) async {
    final updated = await _repository.setPhoto(user.phone, null);
    await _deleteOld(user.photoPath);
    return updated;
  }

  Future<void> _deleteOld(String? path) async {
    if (path != null) await _store.delete(path);
  }
}

/// Deletes the account and its photo file. Scans stay on the phone.
class DeleteAccount {
  const DeleteAccount(this._repository, this._store);

  final AuthRepository _repository;
  final ProfilePhotoStore _store;

  Future<void> call(AppUser user) async {
    await _repository.deleteAccount(user.phone);
    final photo = user.photoPath;
    if (photo != null) await _store.delete(photo);
  }
}
