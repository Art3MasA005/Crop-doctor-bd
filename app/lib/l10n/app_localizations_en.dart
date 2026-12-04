// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appNameLatin => 'Crop Doctor';

  @override
  String get splashTagline => 'Spot crop disease early, even offline';

  @override
  String get otherLanguageName => 'বাংলা';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get back => 'Back';

  @override
  String get pleaseWait => 'Please wait';

  @override
  String get signInTitle => 'Welcome back';

  @override
  String get signInSubtitle =>
      'Sign in with your mobile number to keep your scan history.';

  @override
  String get fieldMobileNumber => 'Mobile number';

  @override
  String get fieldPassword => 'Password';

  @override
  String get phonePrefix => '+880';

  @override
  String get phonePlaceholder => '1712 345678';

  @override
  String get passwordPlaceholder => 'At least 6 characters';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get signIn => 'Sign in';

  @override
  String get or => 'or';

  @override
  String get continueWithoutAccount => 'Continue without an account';

  @override
  String get newToCropDoctor => 'New to Crop Doctor?';

  @override
  String get createAnAccount => 'Create an account';

  @override
  String get signUpTitle => 'Create account';

  @override
  String get signUpSubtitle => 'It takes less than a minute.';

  @override
  String get fieldFullName => 'Full name';

  @override
  String get namePlaceholder => 'e.g. Abdul Karim';

  @override
  String get fieldDivision => 'Division';

  @override
  String get divisionPlaceholder => 'Choose your division';

  @override
  String get acceptTerms => 'I agree to the terms of use';

  @override
  String get createAccount => 'Create account';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get accountCreated => 'Account created';

  @override
  String get passwordWeak => 'Weak';

  @override
  String get passwordGood => 'Good';

  @override
  String get passwordStrong => 'Strong';

  @override
  String get errorName => 'Enter your name';

  @override
  String get errorPhone => 'Enter a valid Bangladeshi mobile number';

  @override
  String get errorDivision => 'Choose your division';

  @override
  String get errorPassword => 'Use at least 6 characters';

  @override
  String get errorTerms => 'Please accept the terms to continue';

  @override
  String get errorWrongCredentials => 'Mobile number or password is wrong';

  @override
  String get errorPhoneTaken => 'This number already has an account';

  @override
  String get divisionBarishal => 'Barishal';

  @override
  String get divisionChattogram => 'Chattogram';

  @override
  String get divisionDhaka => 'Dhaka';

  @override
  String get divisionKhulna => 'Khulna';

  @override
  String get divisionMymensingh => 'Mymensingh';

  @override
  String get divisionRajshahi => 'Rajshahi';

  @override
  String get divisionRangpur => 'Rangpur';

  @override
  String get divisionSylhet => 'Sylhet';

  @override
  String toastSignedInAs(String phone) {
    return 'Signed in as $phone';
  }

  @override
  String toastWelcome(String name) {
    return 'Welcome, $name';
  }

  @override
  String get toastSignedIn => 'Signed in';

  @override
  String get toastGuest => 'You can sign in later from Settings';

  @override
  String get toastPasswordReset => 'Password reset comes in a later version';

  @override
  String greetingUser(String name) {
    return 'Hi, $name';
  }

  @override
  String get greetingNameFallback => 'there';

  @override
  String get greetingGuest => 'Hi there';

  @override
  String get greetingWelcomeBack => 'Welcome back';

  @override
  String get greetingGuestSubtitle => 'Using as a guest';

  @override
  String get openProfile => 'Open profile';

  @override
  String get settings => 'Settings';

  @override
  String get homeTitle => 'Which crop today?';

  @override
  String get chooseCrop => 'Choose crop';

  @override
  String get cropAuto => 'Auto';

  @override
  String get cropRice => 'Rice';

  @override
  String get cropPotato => 'Potato';

  @override
  String get cropTomato => 'Tomato';

  @override
  String get cropCorn => 'Corn';

  @override
  String get lastScan => 'Last scan';

  @override
  String get scanned => 'Scanned';

  @override
  String get reliabilityTitle => 'How reliable is this?';

  @override
  String get realFieldAccuracy => 'Real-field accuracy';

  @override
  String get recent => 'Recent';

  @override
  String get seeAll => 'See all';

  @override
  String get noScansYet => 'No scans yet';

  @override
  String get noScansBody => 'Take a photo of one leaf to get started.';

  @override
  String get worksOn => 'Works on: Rice · Potato · Tomato · Corn';

  @override
  String get navHome => 'Home';

  @override
  String get navScan => 'Scan';

  @override
  String get navHistory => 'History';

  @override
  String get historyTitle => 'History';

  @override
  String get filterAll => 'All';

  @override
  String get filterByCrop => 'Filter by crop';

  @override
  String get historyEmptyBody =>
      'Every leaf you check is saved here, newest first.';

  @override
  String get noScansForCrop => 'No scans for this crop yet';

  @override
  String get certaintyFairlySure => 'Fairly sure';

  @override
  String get certaintyLikely => 'Likely';

  @override
  String get certaintyNotSure => 'Not sure';

  @override
  String get refusalNotSure => 'Not sure';

  @override
  String get refusalNotALeaf => 'This doesn\'t look like a leaf';

  @override
  String get refusalUnsupported => 'This crop isn\'t supported yet';

  @override
  String get diseaseCornCommonRust => 'Common Rust';

  @override
  String get diseaseCornGrayLeafSpot => 'Gray Leaf Spot';

  @override
  String get diseaseCornHealthy => 'Healthy corn leaf';

  @override
  String get diseaseCornNorthernLeafBlight => 'Northern Leaf Blight';

  @override
  String get diseasePotatoEarlyBlight => 'Early Blight';

  @override
  String get diseasePotatoHealthy => 'Healthy potato leaf';

  @override
  String get diseasePotatoLateBlight => 'Late Blight';

  @override
  String get diseaseRiceBacterialLeafBlight => 'Bacterial Leaf Blight';

  @override
  String get diseaseRiceBrownSpot => 'Brown Spot';

  @override
  String get diseaseRiceHealthy => 'Healthy rice leaf';

  @override
  String get diseaseRiceTungro => 'Tungro';

  @override
  String get diseaseTomatoBacterialSpot => 'Bacterial Spot';

  @override
  String get diseaseTomatoEarlyBlight => 'Early Blight';

  @override
  String get diseaseTomatoHealthy => 'Healthy tomato leaf';

  @override
  String get diseaseTomatoLateBlight => 'Late Blight';

  @override
  String get diseaseTomatoLeafMold => 'Leaf Mold';

  @override
  String get diseaseTomatoSeptoriaLeafSpot => 'Septoria Leaf Spot';

  @override
  String get diseaseTomatoYellowLeafCurlVirus => 'Yellow Leaf Curl Virus';

  @override
  String get cameraCaption => 'Fill the frame with one leaf';

  @override
  String get cropAutoDetect => 'Auto-detect';

  @override
  String get closeCamera => 'Close camera';

  @override
  String get torch => 'Torch';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get gallery => 'Gallery';

  @override
  String get pickFromGallery => 'Pick from gallery';

  @override
  String get livePreview => 'Live camera preview';

  @override
  String get yourLeafPhoto => 'Your photo of the leaf';

  @override
  String get checkingLeaf => 'Checking the leaf…';

  @override
  String get modelCouldNotStart => 'Model could not start';

  @override
  String get tryAgain => 'Try again';

  @override
  String get cameraOffTitle => 'Camera is off';

  @override
  String get cameraOffBody =>
      'To check a leaf, allow the camera or pick a photo from your gallery.';

  @override
  String get useGallery => 'Use gallery';

  @override
  String get allowCamera => 'Allow camera';

  @override
  String get statusDiseaseFound => 'Disease found';

  @override
  String get statusHealthyLeaf => 'Healthy leaf';

  @override
  String get certaintyLabel => 'Certainty';

  @override
  String get whatToDo => 'What to do';

  @override
  String get notVerifiedYet => 'Not verified yet';

  @override
  String get seeTreatment => 'See sourced treatment';

  @override
  String get consultOfficer => 'Consult an officer';

  @override
  String get beforeYouTreat => 'Before you treat the crop';

  @override
  String get otherPossibilities => 'Other possibilities';

  @override
  String get scanAnotherLeaf => 'Scan another leaf';

  @override
  String get viewDetails => 'View details';

  @override
  String get appNotSure => 'The app is not sure about this';

  @override
  String cropMismatch(String actual, String chosen) {
    return 'This looks like $actual, not $chosen';
  }

  @override
  String get expandSheet => 'Expand';

  @override
  String get collapseSheet => 'Collapse';

  @override
  String get toRetake => 'To retake:';

  @override
  String get retake => 'Retake';

  @override
  String get showAnyway => 'Show anyway';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get notSureReason => 'The app could not recognise this leaf clearly.';

  @override
  String get tipHoldStill => 'Hold the leaf still';

  @override
  String get tipAvoidShadow => 'Avoid shadow on the leaf';

  @override
  String get tipFillFrame => 'Fill the frame with one leaf';

  @override
  String get notALeafReason => 'Point the camera at a single leaf.';

  @override
  String get tipOneLeaf => 'Hold one leaf in front of the camera';

  @override
  String get tipNoSoil => 'Keep soil and stones out of the frame';

  @override
  String get unsupportedReason => 'The app only knows these four crops:';

  @override
  String get detailSymptoms => 'Symptoms';

  @override
  String get detailCause => 'Cause';

  @override
  String get treatmentType => 'Treatment type';

  @override
  String get treatmentCultural => 'Without chemicals';

  @override
  String get treatmentChemical => 'Chemical';

  @override
  String get sourceNotAdded => 'Source: not added yet';

  @override
  String sourceLine(String source) {
    return 'Source: $source';
  }

  @override
  String get chemicalCaution => 'Caution';

  @override
  String get guidanceTranslated =>
      'Translated from Bangla publications by BRRI, BARI, BWMRI and DAE. Numbers, doses and product names are kept as printed; switch to বাংলা to read the original.';

  @override
  String get detailPrevention => 'Prevention';

  @override
  String get detailWhenToConsult => 'When to consult';

  @override
  String get profileGuestName => 'Guest';

  @override
  String get profileGuestMeta => 'Using the app without an account';

  @override
  String get profileGuestBody =>
      'Sign in to add your name and photo, and to keep your scan history if you change phones.';

  @override
  String get profileNoName => 'No name';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get statScans => 'Scans';

  @override
  String get statDiseasesFound => 'Diseases found';

  @override
  String get statHealthy => 'Healthy';

  @override
  String get personalDetails => 'Personal details';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get profileNeedsAccount => 'Create an account to save these details.';

  @override
  String get language => 'Language';

  @override
  String get currentLanguageName => 'English';

  @override
  String get myScans => 'My scans';

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'Your name, number and photo will be removed. Scans already on this phone stay here.';

  @override
  String get cancel => 'Cancel';

  @override
  String get toastProfileUpdated => 'Profile updated';

  @override
  String get toastPhotoUpdated => 'Profile photo updated';

  @override
  String get toastPhotoRemoved => 'Photo removed';

  @override
  String get toastNotAnImage => 'Please choose an image';

  @override
  String get toastImageUnreadable => 'Couldn\'t open that image';

  @override
  String get toastSignedOut => 'Signed out';

  @override
  String get toastAccountDeleted => 'Account deleted';

  @override
  String get settingsSignedIn => 'Signed in';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get settingsNoAccount => 'No account';

  @override
  String get settingsNoAccountBody =>
      'Sign in to keep your scan history if you change phones.';

  @override
  String get reliabilityCardBody =>
      'How often the app is right in real fields, and what it can\'t do.';

  @override
  String get languageNameEnglish => 'English';

  @override
  String get languageNameBangla => 'বাংলা';

  @override
  String get modelInfo => 'Model info';

  @override
  String get advanced => 'Advanced';

  @override
  String get about => 'About';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get reliabilityIntro =>
      'Measured on photos the app never learned from. Field photos come from real fields; lab photos were taken in controlled settings.';

  @override
  String get reliabilityFieldAccuracy => 'Field accuracy';

  @override
  String get reliabilityLabAccuracy => 'Lab accuracy';

  @override
  String get reliabilityGap => 'Lab → field gap';

  @override
  String get reliabilityGapBody => 'How much less often it is right outdoors';

  @override
  String reliabilityGapValue(String points) {
    return '$points points lower';
  }

  @override
  String get reliabilityByCrop => 'By crop';

  @override
  String get reliabilitySayingNo => 'Saying no correctly';

  @override
  String get reliabilitySayingNoBody =>
      'Rejection recall: how often it turns down photos that are not a supported leaf';

  @override
  String get reliabilityRejectNotALeaf => 'Photos that are not a leaf';

  @override
  String get reliabilityRejectUnsupported => 'Leaves of crops it doesn\'t know';

  @override
  String get reliabilityLabOnlyNote =>
      'Measured on lab photos only. On real field photos it is likely lower.';

  @override
  String get reliabilityNotMeasured => 'Not measured yet';

  @override
  String reliabilityPercent(String value) {
    return '$value%';
  }

  @override
  String reliabilityPhotoCount(String count) {
    return '$count photos';
  }

  @override
  String get reliabilityLimitsTitle => 'What the app can\'t do';

  @override
  String get reliabilityLimitCrops => 'Only rice, potato, tomato and corn';

  @override
  String get reliabilityLimitOneLeaf => 'One leaf per photo';

  @override
  String get reliabilityLimitOneDisease =>
      'It names one disease, even when a leaf has two';

  @override
  String get reliabilityLimitEarly =>
      'Small, early spots are the hardest to catch';

  @override
  String get reliabilityLimitSeverity =>
      'It does not say how bad the disease is';

  @override
  String get reliabilityLimitTomato =>
      'Tomato spots that look alike are often mixed up';

  @override
  String get reliabilityLimitFieldData =>
      'Tested on photos from few districts and phones';

  @override
  String get reliabilityLimitOfficer =>
      'It does not replace an agriculture officer';

  @override
  String get modelInfoIntro =>
      'Advanced: technical details for extension officers and developers.';

  @override
  String get modelInfoVariant => 'Model variant';

  @override
  String modelInfoVariantValue(String variant) {
    return '$variant TFLite';
  }

  @override
  String get modelInfoInputSize => 'Input size';

  @override
  String modelInfoInputSizeValue(String size) {
    return '$size × $size px';
  }

  @override
  String get modelInfoLastInference => 'Last inference';

  @override
  String modelInfoLatencyValue(String ms) {
    return '$ms ms';
  }

  @override
  String get modelInfoTopConfidence => 'Top-1 confidence, raw';

  @override
  String modelInfoConfidenceValue(String value) {
    return '$value%';
  }

  @override
  String get modelInfoNoScanYet => 'No scan yet';

  @override
  String get modelInfoSessionNote =>
      'Last inference and confidence are from the newest scan since the app opened.';

  @override
  String get modelInfoPercentNote =>
      'This is the only screen in the app that shows a raw percentage.';

  @override
  String get attentionShow => 'Show where the app looked';

  @override
  String get attentionHide => 'Hide where the app looked';

  @override
  String get attentionLoading => 'Finding where the app looked…';

  @override
  String get attentionShown => 'The bright parts are where the app looked';

  @override
  String get attentionNothing => 'No part of the photo stood out';

  @override
  String get attentionFailed => 'Couldn\'t show this for this photo';
}
