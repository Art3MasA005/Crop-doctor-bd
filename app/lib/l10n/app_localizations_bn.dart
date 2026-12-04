// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appNameLatin => 'Crop Doctor';

  @override
  String get splashTagline => 'আগেভাগে ফসলের রোগ চিনুন, অফলাইনেও';

  @override
  String get otherLanguageName => 'English';

  @override
  String get changeLanguage => 'ভাষা বদলান';

  @override
  String get back => 'ফিরে যান';

  @override
  String get pleaseWait => 'অপেক্ষা করুন';

  @override
  String get signInTitle => 'আবার স্বাগতম';

  @override
  String get signInSubtitle =>
      'স্ক্যানের ইতিহাস রাখতে মোবাইল নম্বর দিয়ে সাইন ইন করুন।';

  @override
  String get fieldMobileNumber => 'মোবাইল নম্বর';

  @override
  String get fieldPassword => 'পাসওয়ার্ড';

  @override
  String get phonePrefix => '+880';

  @override
  String get phonePlaceholder => '1712 345678';

  @override
  String get passwordPlaceholder => 'কমপক্ষে ৬ অক্ষর';

  @override
  String get showPassword => 'পাসওয়ার্ড দেখুন';

  @override
  String get hidePassword => 'পাসওয়ার্ড লুকান';

  @override
  String get forgotPassword => 'পাসওয়ার্ড ভুলে গেছেন?';

  @override
  String get signIn => 'সাইন ইন';

  @override
  String get or => 'অথবা';

  @override
  String get continueWithoutAccount => 'অ্যাকাউন্ট ছাড়াই চালিয়ে যান';

  @override
  String get newToCropDoctor => 'নতুন ব্যবহারকারী?';

  @override
  String get createAnAccount => 'অ্যাকাউন্ট খুলুন';

  @override
  String get signUpTitle => 'অ্যাকাউন্ট খুলুন';

  @override
  String get signUpSubtitle => 'এক মিনিটও লাগবে না।';

  @override
  String get fieldFullName => 'পুরো নাম';

  @override
  String get namePlaceholder => 'যেমন: আব্দুল করিম';

  @override
  String get fieldDivision => 'বিভাগ';

  @override
  String get divisionPlaceholder => 'আপনার বিভাগ বাছুন';

  @override
  String get acceptTerms => 'আমি ব্যবহারের শর্তে রাজি আছি';

  @override
  String get createAccount => 'অ্যাকাউন্ট খুলুন';

  @override
  String get alreadyHaveAccount => 'আগে থেকেই অ্যাকাউন্ট আছে?';

  @override
  String get accountCreated => 'অ্যাকাউন্ট তৈরি হয়েছে';

  @override
  String get passwordWeak => 'দুর্বল';

  @override
  String get passwordGood => 'ভালো';

  @override
  String get passwordStrong => 'শক্ত';

  @override
  String get errorName => 'আপনার নাম লিখুন';

  @override
  String get errorPhone => 'সঠিক বাংলাদেশি মোবাইল নম্বর দিন';

  @override
  String get errorDivision => 'আপনার বিভাগ বাছুন';

  @override
  String get errorPassword => 'কমপক্ষে ৬ অক্ষর দিন';

  @override
  String get errorTerms => 'চালিয়ে যেতে শর্তে রাজি হন';

  @override
  String get errorWrongCredentials => 'মোবাইল নম্বর বা পাসওয়ার্ড ভুল';

  @override
  String get errorPhoneTaken => 'এই নম্বরে আগে থেকেই অ্যাকাউন্ট আছে';

  @override
  String get divisionBarishal => 'বরিশাল';

  @override
  String get divisionChattogram => 'চট্টগ্রাম';

  @override
  String get divisionDhaka => 'ঢাকা';

  @override
  String get divisionKhulna => 'খুলনা';

  @override
  String get divisionMymensingh => 'ময়মনসিংহ';

  @override
  String get divisionRajshahi => 'রাজশাহী';

  @override
  String get divisionRangpur => 'রংপুর';

  @override
  String get divisionSylhet => 'সিলেট';

  @override
  String toastSignedInAs(String phone) {
    return '$phone দিয়ে সাইন ইন হয়েছে';
  }

  @override
  String toastWelcome(String name) {
    return 'স্বাগতম, $name';
  }

  @override
  String get toastSignedIn => 'সাইন ইন করা আছে';

  @override
  String get toastGuest => 'পরে সেটিংস থেকে সাইন ইন করতে পারবেন';

  @override
  String get toastPasswordReset => 'পাসওয়ার্ড রিসেট পরের ভার্সনে আসবে';

  @override
  String greetingUser(String name) {
    return 'হ্যালো, $name';
  }

  @override
  String get greetingNameFallback => 'বন্ধু';

  @override
  String get greetingGuest => 'স্বাগতম';

  @override
  String get greetingWelcomeBack => 'আবার স্বাগতম';

  @override
  String get greetingGuestSubtitle => 'অতিথি হিসেবে ব্যবহার করছেন';

  @override
  String get openProfile => 'প্রোফাইল খুলুন';

  @override
  String get settings => 'সেটিংস';

  @override
  String get homeTitle => 'আজ কোন ফসল দেখবেন?';

  @override
  String get chooseCrop => 'ফসল বাছুন';

  @override
  String get cropAuto => 'স্বয়ংক্রিয়';

  @override
  String get cropRice => 'ধান';

  @override
  String get cropPotato => 'আলু';

  @override
  String get cropTomato => 'টমেটো';

  @override
  String get cropCorn => 'ভুট্টা';

  @override
  String get lastScan => 'শেষ স্ক্যান';

  @override
  String get scanned => 'স্ক্যানের দিন';

  @override
  String get reliabilityTitle => 'কতটা নির্ভরযোগ্য?';

  @override
  String get realFieldAccuracy => 'মাঠের নির্ভুলতা';

  @override
  String get recent => 'সাম্প্রতিক';

  @override
  String get seeAll => 'সব দেখুন';

  @override
  String get noScansYet => 'এখনো কোনো স্ক্যান নেই';

  @override
  String get noScansBody => 'শুরু করতে একটি পাতার ছবি তুলুন।';

  @override
  String get worksOn => 'যেসব ফসলে কাজ করে: ধান · আলু · টমেটো · ভুট্টা';

  @override
  String get navHome => 'হোম';

  @override
  String get navScan => 'স্ক্যান';

  @override
  String get navHistory => 'ইতিহাস';

  @override
  String get historyTitle => 'ইতিহাস';

  @override
  String get filterAll => 'সব';

  @override
  String get filterByCrop => 'ফসল অনুযায়ী বাছাই';

  @override
  String get historyEmptyBody =>
      'আপনি যে পাতাই পরীক্ষা করবেন, তা এখানে জমা থাকবে। নতুনটি সবার ওপরে।';

  @override
  String get noScansForCrop => 'এই ফসলের কোনো স্ক্যান এখনো নেই';

  @override
  String get certaintyFairlySure => 'অনেকটা নিশ্চিত';

  @override
  String get certaintyLikely => 'সম্ভাব্য';

  @override
  String get certaintyNotSure => 'অনিশ্চিত';

  @override
  String get refusalNotSure => 'নিশ্চিত হতে পারছি না';

  @override
  String get refusalNotALeaf => 'এটি পাতা মনে হচ্ছে না';

  @override
  String get refusalUnsupported => 'এই ফসল এখনো শেখানো হয়নি';

  @override
  String get diseaseCornCommonRust => 'কমন রাস্ট';

  @override
  String get diseaseCornGrayLeafSpot => 'গ্রে লিফ স্পট';

  @override
  String get diseaseCornHealthy => 'সুস্থ ভুট্টা পাতা';

  @override
  String get diseaseCornNorthernLeafBlight => 'নর্দার্ন লিফ ব্লাইট';

  @override
  String get diseasePotatoEarlyBlight => 'আর্লি ব্লাইট';

  @override
  String get diseasePotatoHealthy => 'সুস্থ আলু পাতা';

  @override
  String get diseasePotatoLateBlight => 'লেট ব্লাইট';

  @override
  String get diseaseRiceBacterialLeafBlight => 'ব্যাকটেরিয়াল লিফ ব্লাইট';

  @override
  String get diseaseRiceBrownSpot => 'বাদামি দাগ রোগ';

  @override
  String get diseaseRiceHealthy => 'সুস্থ ধান পাতা';

  @override
  String get diseaseRiceTungro => 'টুংরো ভাইরাস';

  @override
  String get diseaseTomatoBacterialSpot => 'ব্যাকটেরিয়াল স্পট';

  @override
  String get diseaseTomatoEarlyBlight => 'আর্লি ব্লাইট';

  @override
  String get diseaseTomatoHealthy => 'সুস্থ টমেটো পাতা';

  @override
  String get diseaseTomatoLateBlight => 'লেট ব্লাইট';

  @override
  String get diseaseTomatoLeafMold => 'লিফ মোল্ড';

  @override
  String get diseaseTomatoSeptoriaLeafSpot => 'সেপ্টোরিয়া দাগ';

  @override
  String get diseaseTomatoYellowLeafCurlVirus => 'ইয়েলো লিফ কার্ল ভাইরাস';

  @override
  String get cameraCaption => 'একটি পাতা ফ্রেমে ভরে ধরুন';

  @override
  String get cropAutoDetect => 'স্বয়ংক্রিয়';

  @override
  String get closeCamera => 'ক্যামেরা বন্ধ করুন';

  @override
  String get torch => 'টর্চ';

  @override
  String get takePhoto => 'ছবি তুলুন';

  @override
  String get gallery => 'গ্যালারি';

  @override
  String get pickFromGallery => 'গ্যালারি থেকে নিন';

  @override
  String get livePreview => 'ক্যামেরার লাইভ ছবি';

  @override
  String get yourLeafPhoto => 'আপনার তোলা পাতার ছবি';

  @override
  String get checkingLeaf => 'পাতাটি পরীক্ষা করা হচ্ছে…';

  @override
  String get modelCouldNotStart => 'মডেল চালু করা যায়নি';

  @override
  String get tryAgain => 'আবার চেষ্টা করুন';

  @override
  String get cameraOffTitle => 'ক্যামেরা বন্ধ আছে';

  @override
  String get cameraOffBody =>
      'পাতা পরীক্ষা করতে ক্যামেরা চালু করুন, অথবা গ্যালারি থেকে ছবি নিন।';

  @override
  String get useGallery => 'গ্যালারি থেকে নিন';

  @override
  String get allowCamera => 'ক্যামেরা চালু করুন';

  @override
  String get statusDiseaseFound => 'রোগ পাওয়া গেছে';

  @override
  String get statusHealthyLeaf => 'সুস্থ পাতা';

  @override
  String get certaintyLabel => 'নিশ্চয়তা';

  @override
  String get whatToDo => 'করণীয়';

  @override
  String get notVerifiedYet => 'তথ্য যাচাই করা হয়নি';

  @override
  String get seeTreatment => 'সূত্রসহ চিকিৎসা দেখুন';

  @override
  String get consultOfficer => 'কৃষি কর্মকর্তার পরামর্শ নিন';

  @override
  String get beforeYouTreat => 'ফসলে কিছু দেওয়ার আগে';

  @override
  String get otherPossibilities => 'অন্য সম্ভাবনা';

  @override
  String get scanAnotherLeaf => 'আরেকটি পাতা স্ক্যান করুন';

  @override
  String get viewDetails => 'বিস্তারিত দেখুন';

  @override
  String get appNotSure => 'অ্যাপটি এ বিষয়ে নিশ্চিত নয়';

  @override
  String cropMismatch(String actual, String chosen) {
    return 'এটি $chosen নয়, $actual মনে হচ্ছে';
  }

  @override
  String get expandSheet => 'বড় করুন';

  @override
  String get collapseSheet => 'ছোট করুন';

  @override
  String get toRetake => 'আবার তুলতে:';

  @override
  String get retake => 'আবার তুলুন';

  @override
  String get showAnyway => 'তবুও ফলাফল দেখুন';

  @override
  String get backToHome => 'হোমে ফিরে যান';

  @override
  String get notSureReason => 'অ্যাপটি পাতাটি পরিষ্কারভাবে চিনতে পারেনি।';

  @override
  String get tipHoldStill => 'পাতাটি স্থির রাখুন';

  @override
  String get tipAvoidShadow => 'পাতার ওপর ছায়া এড়িয়ে চলুন';

  @override
  String get tipFillFrame => 'একটি পাতা দিয়ে ফ্রেম ভরুন';

  @override
  String get notALeafReason => 'ক্যামেরাটি একটি পাতার দিকে ধরুন।';

  @override
  String get tipOneLeaf => 'একটি পাতা ক্যামেরার সামনে ধরুন';

  @override
  String get tipNoSoil => 'মাটি ও পাথর ফ্রেমের বাইরে রাখুন';

  @override
  String get unsupportedReason => 'অ্যাপটি শুধু এই চারটি ফসল চেনে:';

  @override
  String get detailSymptoms => 'লক্ষণ';

  @override
  String get detailCause => 'কারণ';

  @override
  String get treatmentType => 'চিকিৎসার ধরন';

  @override
  String get treatmentCultural => 'রাসায়নিক ছাড়া';

  @override
  String get treatmentChemical => 'রাসায়নিক';

  @override
  String get sourceNotAdded => 'উৎস: এখনো যোগ করা হয়নি';

  @override
  String sourceLine(String source) {
    return 'উৎস: $source';
  }

  @override
  String get chemicalCaution => 'সতর্কতা';

  @override
  String get guidanceTranslated =>
      'নির্দেশনা BRRI, BARI, BWMRI ও DAE-এর বাংলা প্রকাশনা থেকে হুবহু নেওয়া।';

  @override
  String get detailPrevention => 'প্রতিরোধ';

  @override
  String get detailWhenToConsult => 'কখন পরামর্শ নেবেন';

  @override
  String get profileGuestName => 'অতিথি';

  @override
  String get profileGuestMeta => 'অ্যাকাউন্ট ছাড়া অ্যাপ ব্যবহার করছেন';

  @override
  String get profileGuestBody =>
      'নাম ও ছবি যোগ করতে এবং ফোন বদলালেও স্ক্যানের ইতিহাস রাখতে সাইন ইন করুন।';

  @override
  String get profileNoName => 'নাম নেই';

  @override
  String get addPhoto => 'ছবি যোগ করুন';

  @override
  String get changePhoto => 'ছবি বদলান';

  @override
  String get removePhoto => 'ছবি সরান';

  @override
  String get statScans => 'স্ক্যান';

  @override
  String get statDiseasesFound => 'রোগ পাওয়া গেছে';

  @override
  String get statHealthy => 'সুস্থ';

  @override
  String get personalDetails => 'ব্যক্তিগত তথ্য';

  @override
  String get saveChanges => 'পরিবর্তন সংরক্ষণ করুন';

  @override
  String get profileNeedsAccount =>
      'এই তথ্য সংরক্ষণ করতে আগে একটি অ্যাকাউন্ট খুলুন।';

  @override
  String get language => 'ভাষা';

  @override
  String get currentLanguageName => 'বাংলা';

  @override
  String get myScans => 'আমার স্ক্যান';

  @override
  String get signOut => 'সাইন আউট';

  @override
  String get deleteAccount => 'অ্যাকাউন্ট মুছে ফেলুন';

  @override
  String get deleteAccountTitle => 'অ্যাকাউন্ট মুছে ফেলবেন?';

  @override
  String get deleteAccountBody =>
      'আপনার নাম, নম্বর ও ছবি মুছে যাবে। এই ফোনে থাকা স্ক্যানগুলো থেকে যাবে।';

  @override
  String get cancel => 'বাতিল';

  @override
  String get toastProfileUpdated => 'প্রোফাইল আপডেট হয়েছে';

  @override
  String get toastPhotoUpdated => 'প্রোফাইল ছবি বদলানো হয়েছে';

  @override
  String get toastPhotoRemoved => 'ছবি সরানো হয়েছে';

  @override
  String get toastNotAnImage => 'একটি ছবি বাছুন';

  @override
  String get toastImageUnreadable => 'ছবিটি খোলা যায়নি';

  @override
  String get toastSignedOut => 'সাইন আউট হয়েছে';

  @override
  String get toastAccountDeleted => 'অ্যাকাউন্ট মুছে ফেলা হয়েছে';

  @override
  String get settingsSignedIn => 'সাইন ইন করা আছে';

  @override
  String get editProfile => 'প্রোফাইল সম্পাদনা';

  @override
  String get settingsNoAccount => 'কোনো অ্যাকাউন্ট নেই';

  @override
  String get settingsNoAccountBody => 'ফোন বদলালেও ইতিহাস রাখতে সাইন ইন করুন।';

  @override
  String get reliabilityCardBody =>
      'আসল মাঠে অ্যাপ কতবার ঠিক বলে, আর কী পারে না।';

  @override
  String get languageNameEnglish => 'English';

  @override
  String get languageNameBangla => 'বাংলা';

  @override
  String get modelInfo => 'মডেলের তথ্য';

  @override
  String get advanced => 'অ্যাডভান্সড';

  @override
  String get about => 'অ্যাপ সম্পর্কে';

  @override
  String aboutVersion(String version) {
    return 'সংস্করণ $version';
  }

  @override
  String get reliabilityIntro =>
      'অ্যাপ যেসব ছবি থেকে শেখেনি, সেগুলোতে মাপা হয়েছে। মাঠের ছবি আসল মাঠ থেকে, ল্যাবের ছবি নিয়ন্ত্রিত পরিবেশে তোলা।';

  @override
  String get reliabilityFieldAccuracy => 'মাঠে নির্ভুলতা';

  @override
  String get reliabilityLabAccuracy => 'ল্যাবে নির্ভুলতা';

  @override
  String get reliabilityGap => 'ল্যাব ও মাঠের পার্থক্য';

  @override
  String get reliabilityGapBody => 'ল্যাবের তুলনায় মাঠে কতটা কম ঠিক বলে';

  @override
  String reliabilityGapValue(String points) {
    return '$points পয়েন্ট কম';
  }

  @override
  String get reliabilityByCrop => 'ফসল অনুযায়ী';

  @override
  String get reliabilitySayingNo => 'ঠিকভাবে না বলা';

  @override
  String get reliabilitySayingNoBody =>
      'সমর্থিত পাতা নয় এমন ছবি কতবার ঠিকভাবে ফিরিয়ে দেয়';

  @override
  String get reliabilityRejectNotALeaf => 'পাতা নয় এমন ছবি';

  @override
  String get reliabilityRejectUnsupported => 'অজানা ফসলের পাতা';

  @override
  String get reliabilityLabOnlyNote =>
      'শুধু ল্যাবের ছবিতে মাপা। আসল মাঠের ছবিতে সম্ভবত কম।';

  @override
  String get reliabilityNotMeasured => 'এখনো মাপা হয়নি';

  @override
  String reliabilityPercent(String value) {
    return '$value%';
  }

  @override
  String reliabilityPhotoCount(String count) {
    return '$countটি ছবি';
  }

  @override
  String get reliabilityLimitsTitle => 'অ্যাপ যা পারে না';

  @override
  String get reliabilityLimitCrops => 'শুধু ধান, আলু, টমেটো ও ভুট্টা';

  @override
  String get reliabilityLimitOneLeaf => 'প্রতি ছবিতে একটি পাতা';

  @override
  String get reliabilityLimitOneDisease =>
      'একটি পাতায় দুটি রোগ থাকলেও এটি একটির নাম বলে';

  @override
  String get reliabilityLimitEarly => 'শুরুর দিকের ছোট দাগ ধরা সবচেয়ে কঠিন';

  @override
  String get reliabilityLimitSeverity => 'রোগ কতটা গুরুতর, তা বলে না';

  @override
  String get reliabilityLimitTomato =>
      'টমেটোর একই রকম দেখতে দাগ প্রায়ই গুলিয়ে ফেলে';

  @override
  String get reliabilityLimitFieldData =>
      'অল্প কয়েকটি জেলা ও ফোনের ছবিতে পরীক্ষা করা';

  @override
  String get reliabilityLimitOfficer => 'এটি কৃষি কর্মকর্তার বিকল্প নয়';

  @override
  String get modelInfoIntro =>
      'অ্যাডভান্সড: কৃষি কর্মকর্তা ও ডেভেলপারদের জন্য কারিগরি তথ্য।';

  @override
  String get modelInfoVariant => 'মডেলের ধরন';

  @override
  String modelInfoVariantValue(String variant) {
    return '$variant TFLite';
  }

  @override
  String get modelInfoInputSize => 'ইনপুটের আকার';

  @override
  String modelInfoInputSizeValue(String size) {
    return '$size × $size পিক্সেল';
  }

  @override
  String get modelInfoLastInference => 'শেষ বিশ্লেষণের সময়';

  @override
  String modelInfoLatencyValue(String ms) {
    return '$ms মি.সে.';
  }

  @override
  String get modelInfoTopConfidence => 'শীর্ষ ফলাফলের আস্থা, কাঁচা';

  @override
  String modelInfoConfidenceValue(String value) {
    return '$value%';
  }

  @override
  String get modelInfoNoScanYet => 'এখনো স্ক্যান হয়নি';

  @override
  String get modelInfoSessionNote =>
      'শেষ বিশ্লেষণ ও আস্থা: অ্যাপ খোলার পর সবশেষ স্ক্যানের।';

  @override
  String get modelInfoPercentNote =>
      'অ্যাপে শুধু এই স্ক্রিনেই কাঁচা শতাংশ দেখানো হয়।';

  @override
  String get attentionShow => 'অ্যাপ ছবির কোথায় দেখেছে, দেখান';

  @override
  String get attentionHide => 'অ্যাপ ছবির কোথায় দেখেছে, লুকান';

  @override
  String get attentionLoading => 'অ্যাপ কোথায় দেখেছে, খোঁজা হচ্ছে…';

  @override
  String get attentionShown => 'উজ্জ্বল অংশগুলোই অ্যাপ দেখেছে';

  @override
  String get attentionNothing => 'ছবির কোনো অংশ আলাদা করে ধরা পড়েনি';

  @override
  String get attentionFailed => 'এই ছবির জন্য এটি দেখানো গেল না';
}
