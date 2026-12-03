import 'dart:typed_data';

import 'package:crop_disease_detector/data/sample/sample_scans.dart';
import 'package:crop_disease_detector/domain/entities/app_user.dart';
import 'package:crop_disease_detector/domain/entities/certainty.dart';
import 'package:crop_disease_detector/domain/entities/crop.dart';
import 'package:crop_disease_detector/domain/entities/division.dart';
import 'package:crop_disease_detector/domain/entities/scan_record.dart';
import 'package:crop_disease_detector/domain/repositories/profile_photo_store.dart';
import 'package:crop_disease_detector/domain/usecases/account_submission.dart';
import 'package:crop_disease_detector/domain/usecases/profile_photo.dart';
import 'package:crop_disease_detector/domain/usecases/tally_scans.dart';
import 'package:crop_disease_detector/domain/usecases/update_profile.dart';
import 'package:crop_disease_detector/domain/validation/auth_form_validator.dart';
import 'package:crop_disease_detector/domain/validation/phone_number.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

/// Records the order of file operations, to check the account never points
/// at a deleted photo.
class _LoggingStore implements ProfilePhotoStore {
  _LoggingStore(this.log, {this.reject});

  final List<String> log;
  final PhotoRejection? reject;

  @override
  Future<String> saveSquare(Uint8List picked) async {
    if (reject != null) throw ProfilePhotoRejected(reject!);
    log.add('save');
    return '/new.jpg';
  }

  @override
  Future<void> delete(String path) async => log.add('delete $path');
}

class _LoggingAuth extends FakeAuthRepository {
  _LoggingAuth(this.log, AppUser user) : super(signedIn: user);

  final List<String> log;

  @override
  Future<AppUser> setPhoto(PhoneNumber phone, String? photoPath) {
    log.add('point at $photoPath');
    return super.setPhoto(phone, photoPath);
  }
}

void main() {
  final rahima = FakeAuthRepository.rahima.withPhoto('/old.jpg');

  group('ScanTally', () {
    test("the sample history gives the prototype's counts: 5 scans, 2 diseases, 1 healthy", () {
      final tally = ScanTally.of(sampleScans());
      expect((tally.scans, tally.diseases, tally.healthy), (5, 2, 1));
    });

    test('a refused scan counts as a scan but never as a disease, even with a best guess', () {
      final tally = ScanTally.of([
        ScanRecord(
          id: 'not-sure',
          scannedAt: DateTime(2026),
          outcome: const Refusal(
            RefusalReason.notSure,
            bestGuess: Diagnosis(classId: 'rice___blast', crop: Crop.rice, certainty: Certainty.notSure),
          ),
          image: const IllustrationScanImage('x'),
        ),
      ]);
      expect((tally.scans, tally.diseases, tally.healthy), (1, 0, 0));
    });
  });

  group('UpdateProfile', () {
    test('checks name, number and division before saving anything', () async {
      final auth = FakeAuthRepository(signedIn: rahima);
      final result = await UpdateProfile(auth)(user: rahima, name: 'R', phone: '12', division: null);
      expect((result as SubmissionInvalid).fields, {AuthField.name, AuthField.phone, AuthField.division});
      expect(auth.signedIn, same(rahima));
    });

    test('saves trimmed details and keeps the photo', () async {
      final auth = FakeAuthRepository(signedIn: rahima);
      final result = await UpdateProfile(auth)(
        user: rahima,
        name: '  Rahima B  ',
        phone: '01811223344',
        division: Division.rangpur,
      );
      final user = (result as SubmissionAccepted).user;
      expect(
        (user.name, user.phone.display, user.division, user.photoPath),
        ('Rahima B', '01811-223344', Division.rangpur, '/old.jpg'),
      );
    });

    test('refuses a user without an account: the screen must not offer Save', () {
      final numberOnly = AppUser(name: '', phone: PhoneNumber.tryParse('01911000000')!);
      expect(
        () => UpdateProfile(FakeAuthRepository())(
          user: numberOnly,
          name: 'A B',
          phone: '01911000000',
          division: Division.dhaka,
        ),
        throwsStateError,
      );
    });
  });

  group('ProfilePhoto', () {
    test('a new photo is saved and pointed at before the old file is deleted', () async {
      final log = <String>[];
      final user = await ProfilePhoto(_LoggingAuth(log, rahima), _LoggingStore(log)).change(rahima, Uint8List(1));
      expect(log, ['save', 'point at /new.jpg', 'delete /old.jpg']);
      expect(user.photoPath, '/new.jpg');
    });

    test('a rejected picture changes nothing', () async {
      final log = <String>[];
      final photo = ProfilePhoto(_LoggingAuth(log, rahima), _LoggingStore(log, reject: PhotoRejection.notAnImage));
      await expectLater(photo.change(rahima, Uint8List(1)), throwsA(isA<ProfilePhotoRejected>()));
      expect(log, isEmpty);
    });

    test('remove unlinks the photo, then deletes the file', () async {
      final log = <String>[];
      final user = await ProfilePhoto(_LoggingAuth(log, rahima), _LoggingStore(log)).remove(rahima);
      expect(log, ['point at null', 'delete /old.jpg']);
      expect(user.photoPath, isNull);
    });

    test('deleting the account also deletes its photo file', () async {
      final log = <String>[];
      final auth = _LoggingAuth(log, rahima);
      await DeleteAccount(auth, _LoggingStore(log))(rahima);
      expect(auth.deleted, isTrue);
      expect(log, ['delete /old.jpg']);
    });
  });
}
