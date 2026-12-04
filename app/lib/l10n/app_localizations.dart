import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// Splash wordmark; Latin in both languages, followed by splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Crop Doctor'**
  String get appNameLatin;

  /// One line under the wordmark on the splash. Says only what the app does; no accuracy claims.
  ///
  /// In en, this message translates to:
  /// **'Spot crop disease early, even offline'**
  String get splashTagline;

  /// Language pill: the name of the language the tap switches to.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get otherLanguageName;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguage;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @pleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get pleaseWait;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your mobile number to keep your scan history.'**
  String get signInSubtitle;

  /// No description provided for @fieldMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get fieldMobileNumber;

  /// No description provided for @fieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get fieldPassword;

  /// No description provided for @phonePrefix.
  ///
  /// In en, this message translates to:
  /// **'+880'**
  String get phonePrefix;

  /// No description provided for @phonePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'1712 345678'**
  String get phonePlaceholder;

  /// No description provided for @passwordPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get passwordPlaceholder;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @continueWithoutAccount.
  ///
  /// In en, this message translates to:
  /// **'Continue without an account'**
  String get continueWithoutAccount;

  /// No description provided for @newToCropDoctor.
  ///
  /// In en, this message translates to:
  /// **'New to Crop Doctor?'**
  String get newToCropDoctor;

  /// No description provided for @createAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAnAccount;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpTitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It takes less than a minute.'**
  String get signUpSubtitle;

  /// No description provided for @fieldFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fieldFullName;

  /// No description provided for @namePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Abdul Karim'**
  String get namePlaceholder;

  /// No description provided for @fieldDivision.
  ///
  /// In en, this message translates to:
  /// **'Division'**
  String get fieldDivision;

  /// No description provided for @divisionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose your division'**
  String get divisionPlaceholder;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the terms of use'**
  String get acceptTerms;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @accountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get accountCreated;

  /// No description provided for @passwordWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get passwordWeak;

  /// No description provided for @passwordGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get passwordGood;

  /// No description provided for @passwordStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get passwordStrong;

  /// No description provided for @errorName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get errorName;

  /// No description provided for @errorPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Bangladeshi mobile number'**
  String get errorPhone;

  /// No description provided for @errorDivision.
  ///
  /// In en, this message translates to:
  /// **'Choose your division'**
  String get errorDivision;

  /// No description provided for @errorPassword.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters'**
  String get errorPassword;

  /// No description provided for @errorTerms.
  ///
  /// In en, this message translates to:
  /// **'Please accept the terms to continue'**
  String get errorTerms;

  /// Not in the design handoff: added for local accounts. Confirm the wording with the owner.
  ///
  /// In en, this message translates to:
  /// **'Mobile number or password is wrong'**
  String get errorWrongCredentials;

  /// Not in the design handoff: added for local accounts. Confirm the wording with the owner.
  ///
  /// In en, this message translates to:
  /// **'This number already has an account'**
  String get errorPhoneTaken;

  /// No description provided for @divisionBarishal.
  ///
  /// In en, this message translates to:
  /// **'Barishal'**
  String get divisionBarishal;

  /// No description provided for @divisionChattogram.
  ///
  /// In en, this message translates to:
  /// **'Chattogram'**
  String get divisionChattogram;

  /// No description provided for @divisionDhaka.
  ///
  /// In en, this message translates to:
  /// **'Dhaka'**
  String get divisionDhaka;

  /// No description provided for @divisionKhulna.
  ///
  /// In en, this message translates to:
  /// **'Khulna'**
  String get divisionKhulna;

  /// No description provided for @divisionMymensingh.
  ///
  /// In en, this message translates to:
  /// **'Mymensingh'**
  String get divisionMymensingh;

  /// No description provided for @divisionRajshahi.
  ///
  /// In en, this message translates to:
  /// **'Rajshahi'**
  String get divisionRajshahi;

  /// No description provided for @divisionRangpur.
  ///
  /// In en, this message translates to:
  /// **'Rangpur'**
  String get divisionRangpur;

  /// No description provided for @divisionSylhet.
  ///
  /// In en, this message translates to:
  /// **'Sylhet'**
  String get divisionSylhet;

  /// No description provided for @toastSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {phone}'**
  String toastSignedInAs(String phone);

  /// No description provided for @toastWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String toastWelcome(String name);

  /// Open sign-in with no number typed. Copy from the handoff string table.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get toastSignedIn;

  /// No description provided for @toastGuest.
  ///
  /// In en, this message translates to:
  /// **'You can sign in later from Settings'**
  String get toastGuest;

  /// No description provided for @toastPasswordReset.
  ///
  /// In en, this message translates to:
  /// **'Password reset comes in a later version'**
  String get toastPasswordReset;

  /// No description provided for @greetingUser.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String greetingUser(String name);

  /// No description provided for @greetingNameFallback.
  ///
  /// In en, this message translates to:
  /// **'there'**
  String get greetingNameFallback;

  /// No description provided for @greetingGuest.
  ///
  /// In en, this message translates to:
  /// **'Hi there'**
  String get greetingGuest;

  /// No description provided for @greetingWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get greetingWelcomeBack;

  /// No description provided for @greetingGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Using as a guest'**
  String get greetingGuestSubtitle;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Which crop today?'**
  String get homeTitle;

  /// No description provided for @chooseCrop.
  ///
  /// In en, this message translates to:
  /// **'Choose crop'**
  String get chooseCrop;

  /// No description provided for @cropAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get cropAuto;

  /// No description provided for @cropRice.
  ///
  /// In en, this message translates to:
  /// **'Rice'**
  String get cropRice;

  /// No description provided for @cropPotato.
  ///
  /// In en, this message translates to:
  /// **'Potato'**
  String get cropPotato;

  /// No description provided for @cropTomato.
  ///
  /// In en, this message translates to:
  /// **'Tomato'**
  String get cropTomato;

  /// No description provided for @cropCorn.
  ///
  /// In en, this message translates to:
  /// **'Corn'**
  String get cropCorn;

  /// No description provided for @lastScan.
  ///
  /// In en, this message translates to:
  /// **'Last scan'**
  String get lastScan;

  /// No description provided for @scanned.
  ///
  /// In en, this message translates to:
  /// **'Scanned'**
  String get scanned;

  /// No description provided for @reliabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'How reliable is this?'**
  String get reliabilityTitle;

  /// No description provided for @realFieldAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Real-field accuracy'**
  String get realFieldAccuracy;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @noScansYet.
  ///
  /// In en, this message translates to:
  /// **'No scans yet'**
  String get noScansYet;

  /// No description provided for @noScansBody.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of one leaf to get started.'**
  String get noScansBody;

  /// No description provided for @worksOn.
  ///
  /// In en, this message translates to:
  /// **'Works on: Rice · Potato · Tomato · Corn'**
  String get worksOn;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterByCrop.
  ///
  /// In en, this message translates to:
  /// **'Filter by crop'**
  String get filterByCrop;

  /// No description provided for @historyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Every leaf you check is saved here, newest first.'**
  String get historyEmptyBody;

  /// No description provided for @noScansForCrop.
  ///
  /// In en, this message translates to:
  /// **'No scans for this crop yet'**
  String get noScansForCrop;

  /// No description provided for @certaintyFairlySure.
  ///
  /// In en, this message translates to:
  /// **'Fairly sure'**
  String get certaintyFairlySure;

  /// No description provided for @certaintyLikely.
  ///
  /// In en, this message translates to:
  /// **'Likely'**
  String get certaintyLikely;

  /// No description provided for @certaintyNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get certaintyNotSure;

  /// No description provided for @refusalNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get refusalNotSure;

  /// No description provided for @refusalNotALeaf.
  ///
  /// In en, this message translates to:
  /// **'This doesn\'t look like a leaf'**
  String get refusalNotALeaf;

  /// No description provided for @refusalUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This crop isn\'t supported yet'**
  String get refusalUnsupported;

  /// No description provided for @diseaseCornCommonRust.
  ///
  /// In en, this message translates to:
  /// **'Common Rust'**
  String get diseaseCornCommonRust;

  /// No description provided for @diseaseCornGrayLeafSpot.
  ///
  /// In en, this message translates to:
  /// **'Gray Leaf Spot'**
  String get diseaseCornGrayLeafSpot;

  /// No description provided for @diseaseCornHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy corn leaf'**
  String get diseaseCornHealthy;

  /// No description provided for @diseaseCornNorthernLeafBlight.
  ///
  /// In en, this message translates to:
  /// **'Northern Leaf Blight'**
  String get diseaseCornNorthernLeafBlight;

  /// No description provided for @diseasePotatoEarlyBlight.
  ///
  /// In en, this message translates to:
  /// **'Early Blight'**
  String get diseasePotatoEarlyBlight;

  /// No description provided for @diseasePotatoHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy potato leaf'**
  String get diseasePotatoHealthy;

  /// No description provided for @diseasePotatoLateBlight.
  ///
  /// In en, this message translates to:
  /// **'Late Blight'**
  String get diseasePotatoLateBlight;

  /// No description provided for @diseaseRiceBacterialLeafBlight.
  ///
  /// In en, this message translates to:
  /// **'Bacterial Leaf Blight'**
  String get diseaseRiceBacterialLeafBlight;

  /// No description provided for @diseaseRiceBrownSpot.
  ///
  /// In en, this message translates to:
  /// **'Brown Spot'**
  String get diseaseRiceBrownSpot;

  /// No description provided for @diseaseRiceHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy rice leaf'**
  String get diseaseRiceHealthy;

  /// No description provided for @diseaseRiceTungro.
  ///
  /// In en, this message translates to:
  /// **'Tungro'**
  String get diseaseRiceTungro;

  /// No description provided for @diseaseTomatoBacterialSpot.
  ///
  /// In en, this message translates to:
  /// **'Bacterial Spot'**
  String get diseaseTomatoBacterialSpot;

  /// No description provided for @diseaseTomatoEarlyBlight.
  ///
  /// In en, this message translates to:
  /// **'Early Blight'**
  String get diseaseTomatoEarlyBlight;

  /// No description provided for @diseaseTomatoHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy tomato leaf'**
  String get diseaseTomatoHealthy;

  /// No description provided for @diseaseTomatoLateBlight.
  ///
  /// In en, this message translates to:
  /// **'Late Blight'**
  String get diseaseTomatoLateBlight;

  /// No description provided for @diseaseTomatoLeafMold.
  ///
  /// In en, this message translates to:
  /// **'Leaf Mold'**
  String get diseaseTomatoLeafMold;

  /// No description provided for @diseaseTomatoSeptoriaLeafSpot.
  ///
  /// In en, this message translates to:
  /// **'Septoria Leaf Spot'**
  String get diseaseTomatoSeptoriaLeafSpot;

  /// No description provided for @diseaseTomatoYellowLeafCurlVirus.
  ///
  /// In en, this message translates to:
  /// **'Yellow Leaf Curl Virus'**
  String get diseaseTomatoYellowLeafCurlVirus;

  /// No description provided for @cameraCaption.
  ///
  /// In en, this message translates to:
  /// **'Fill the frame with one leaf'**
  String get cameraCaption;

  /// No description provided for @cropAutoDetect.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect'**
  String get cropAutoDetect;

  /// No description provided for @closeCamera.
  ///
  /// In en, this message translates to:
  /// **'Close camera'**
  String get closeCamera;

  /// No description provided for @torch.
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get torch;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @pickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Pick from gallery'**
  String get pickFromGallery;

  /// No description provided for @livePreview.
  ///
  /// In en, this message translates to:
  /// **'Live camera preview'**
  String get livePreview;

  /// No description provided for @yourLeafPhoto.
  ///
  /// In en, this message translates to:
  /// **'Your photo of the leaf'**
  String get yourLeafPhoto;

  /// No description provided for @checkingLeaf.
  ///
  /// In en, this message translates to:
  /// **'Checking the leaf…'**
  String get checkingLeaf;

  /// No description provided for @modelCouldNotStart.
  ///
  /// In en, this message translates to:
  /// **'Model could not start'**
  String get modelCouldNotStart;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @cameraOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera is off'**
  String get cameraOffTitle;

  /// No description provided for @cameraOffBody.
  ///
  /// In en, this message translates to:
  /// **'To check a leaf, allow the camera or pick a photo from your gallery.'**
  String get cameraOffBody;

  /// No description provided for @useGallery.
  ///
  /// In en, this message translates to:
  /// **'Use gallery'**
  String get useGallery;

  /// No description provided for @allowCamera.
  ///
  /// In en, this message translates to:
  /// **'Allow camera'**
  String get allowCamera;

  /// No description provided for @statusDiseaseFound.
  ///
  /// In en, this message translates to:
  /// **'Disease found'**
  String get statusDiseaseFound;

  /// No description provided for @statusHealthyLeaf.
  ///
  /// In en, this message translates to:
  /// **'Healthy leaf'**
  String get statusHealthyLeaf;

  /// No description provided for @certaintyLabel.
  ///
  /// In en, this message translates to:
  /// **'Certainty'**
  String get certaintyLabel;

  /// No description provided for @whatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get whatToDo;

  /// No description provided for @notVerifiedYet.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet'**
  String get notVerifiedYet;

  /// No description provided for @seeTreatment.
  ///
  /// In en, this message translates to:
  /// **'See sourced treatment'**
  String get seeTreatment;

  /// No description provided for @consultOfficer.
  ///
  /// In en, this message translates to:
  /// **'Consult an officer'**
  String get consultOfficer;

  /// No description provided for @beforeYouTreat.
  ///
  /// In en, this message translates to:
  /// **'Before you treat the crop'**
  String get beforeYouTreat;

  /// No description provided for @otherPossibilities.
  ///
  /// In en, this message translates to:
  /// **'Other possibilities'**
  String get otherPossibilities;

  /// No description provided for @scanAnotherLeaf.
  ///
  /// In en, this message translates to:
  /// **'Scan another leaf'**
  String get scanAnotherLeaf;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @appNotSure.
  ///
  /// In en, this message translates to:
  /// **'The app is not sure about this'**
  String get appNotSure;

  /// No description provided for @cropMismatch.
  ///
  /// In en, this message translates to:
  /// **'This looks like {actual}, not {chosen}'**
  String cropMismatch(String actual, String chosen);

  /// No description provided for @expandSheet.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get expandSheet;

  /// No description provided for @collapseSheet.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get collapseSheet;

  /// No description provided for @toRetake.
  ///
  /// In en, this message translates to:
  /// **'To retake:'**
  String get toRetake;

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @showAnyway.
  ///
  /// In en, this message translates to:
  /// **'Show anyway'**
  String get showAnyway;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// Replaces the prototype's 'The photo looks blurry.': the model only knows its confidence is low, not why, so the app must not claim a cause.
  ///
  /// In en, this message translates to:
  /// **'The app could not recognise this leaf clearly.'**
  String get notSureReason;

  /// No description provided for @tipHoldStill.
  ///
  /// In en, this message translates to:
  /// **'Hold the leaf still'**
  String get tipHoldStill;

  /// No description provided for @tipAvoidShadow.
  ///
  /// In en, this message translates to:
  /// **'Avoid shadow on the leaf'**
  String get tipAvoidShadow;

  /// No description provided for @tipFillFrame.
  ///
  /// In en, this message translates to:
  /// **'Fill the frame with one leaf'**
  String get tipFillFrame;

  /// No description provided for @notALeafReason.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a single leaf.'**
  String get notALeafReason;

  /// No description provided for @tipOneLeaf.
  ///
  /// In en, this message translates to:
  /// **'Hold one leaf in front of the camera'**
  String get tipOneLeaf;

  /// No description provided for @tipNoSoil.
  ///
  /// In en, this message translates to:
  /// **'Keep soil and stones out of the frame'**
  String get tipNoSoil;

  /// No description provided for @unsupportedReason.
  ///
  /// In en, this message translates to:
  /// **'The app only knows these four crops:'**
  String get unsupportedReason;

  /// No description provided for @detailSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get detailSymptoms;

  /// No description provided for @detailCause.
  ///
  /// In en, this message translates to:
  /// **'Cause'**
  String get detailCause;

  /// No description provided for @treatmentType.
  ///
  /// In en, this message translates to:
  /// **'Treatment type'**
  String get treatmentType;

  /// Treatment tab for sourced field measures that use no pesticide (fertiliser, water, removing sick plants). Not called organic: none of it is an organic pesticide.
  ///
  /// In en, this message translates to:
  /// **'Without chemicals'**
  String get treatmentCultural;

  /// No description provided for @treatmentChemical.
  ///
  /// In en, this message translates to:
  /// **'Chemical'**
  String get treatmentChemical;

  /// No description provided for @sourceNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Source: not added yet'**
  String get sourceNotAdded;

  /// Under each piece of guidance: the publication and page it is quoted from.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String sourceLine(String source);

  /// Heading over the warnings a source attaches to chemical use.
  ///
  /// In en, this message translates to:
  /// **'Caution'**
  String get chemicalCaution;

  /// English mode only: the disease guidance below is a translation of the Bangla quotes; doses and product names are never re-worded.
  ///
  /// In en, this message translates to:
  /// **'Translated from Bangla publications by BRRI, BARI, BWMRI and DAE. Numbers, doses and product names are kept as printed; switch to বাংলা to read the original.'**
  String get guidanceTranslated;

  /// No description provided for @detailPrevention.
  ///
  /// In en, this message translates to:
  /// **'Prevention'**
  String get detailPrevention;

  /// No description provided for @detailWhenToConsult.
  ///
  /// In en, this message translates to:
  /// **'When to consult'**
  String get detailWhenToConsult;

  /// No description provided for @profileGuestName.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get profileGuestName;

  /// No description provided for @profileGuestMeta.
  ///
  /// In en, this message translates to:
  /// **'Using the app without an account'**
  String get profileGuestMeta;

  /// No description provided for @profileGuestBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to add your name and photo, and to keep your scan history if you change phones.'**
  String get profileGuestBody;

  /// Profile heading for someone signed in by number only. Copy from the prototype.
  ///
  /// In en, this message translates to:
  /// **'No name'**
  String get profileNoName;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @statScans.
  ///
  /// In en, this message translates to:
  /// **'Scans'**
  String get statScans;

  /// Number of scans whose result named a disease. Refusals are not counted.
  ///
  /// In en, this message translates to:
  /// **'Diseases found'**
  String get statDiseasesFound;

  /// No description provided for @statHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get statHealthy;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalDetails;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// Not in the design handoff: the owner chose to show the form with Save off for someone signed in by number only. Confirm the wording with the owner.
  ///
  /// In en, this message translates to:
  /// **'Create an account to save these details.'**
  String get profileNeedsAccount;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Profile's Language row: the language in use now.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get currentLanguageName;

  /// No description provided for @myScans.
  ///
  /// In en, this message translates to:
  /// **'My scans'**
  String get myScans;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your name, number and photo will be removed. Scans already on this phone stay here.'**
  String get deleteAccountBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @toastProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get toastProfileUpdated;

  /// No description provided for @toastPhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get toastPhotoUpdated;

  /// No description provided for @toastPhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Photo removed'**
  String get toastPhotoRemoved;

  /// No description provided for @toastNotAnImage.
  ///
  /// In en, this message translates to:
  /// **'Please choose an image'**
  String get toastNotAnImage;

  /// No description provided for @toastImageUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that image'**
  String get toastImageUnreadable;

  /// No description provided for @toastSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get toastSignedOut;

  /// No description provided for @toastAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get toastAccountDeleted;

  /// Settings account card heading for someone signed in by number only, with no name.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get settingsSignedIn;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @settingsNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account'**
  String get settingsNoAccount;

  /// No description provided for @settingsNoAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your scan history if you change phones.'**
  String get settingsNoAccountBody;

  /// Settings: line under 'How reliable is this?' on the lime card.
  ///
  /// In en, this message translates to:
  /// **'How often the app is right in real fields, and what it can\'t do.'**
  String get reliabilityCardBody;

  /// Settings language switch. Always written in English, in both locales.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNameEnglish;

  /// Settings language switch. Always written in Bangla, in both locales.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get languageNameBangla;

  /// No description provided for @modelInfo.
  ///
  /// In en, this message translates to:
  /// **'Model info'**
  String get modelInfo;

  /// Label under 'Model info': technical details for extension officers and developers.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// Settings About row.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @reliabilityIntro.
  ///
  /// In en, this message translates to:
  /// **'Measured on photos the app never learned from. Field photos come from real fields; lab photos were taken in controlled settings.'**
  String get reliabilityIntro;

  /// No description provided for @reliabilityFieldAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Field accuracy'**
  String get reliabilityFieldAccuracy;

  /// No description provided for @reliabilityLabAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Lab accuracy'**
  String get reliabilityLabAccuracy;

  /// No description provided for @reliabilityGap.
  ///
  /// In en, this message translates to:
  /// **'Lab → field gap'**
  String get reliabilityGap;

  /// No description provided for @reliabilityGapBody.
  ///
  /// In en, this message translates to:
  /// **'How much less often it is right outdoors'**
  String get reliabilityGapBody;

  /// Lab accuracy minus field accuracy, in percentage points. Digits already localised.
  ///
  /// In en, this message translates to:
  /// **'{points} points lower'**
  String reliabilityGapValue(String points);

  /// No description provided for @reliabilityByCrop.
  ///
  /// In en, this message translates to:
  /// **'By crop'**
  String get reliabilityByCrop;

  /// No description provided for @reliabilitySayingNo.
  ///
  /// In en, this message translates to:
  /// **'Saying no correctly'**
  String get reliabilitySayingNo;

  /// No description provided for @reliabilitySayingNoBody.
  ///
  /// In en, this message translates to:
  /// **'Rejection recall: how often it turns down photos that are not a supported leaf'**
  String get reliabilitySayingNoBody;

  /// Reliability: recall of the not_a_leaf class. Kept apart from the unsupported-crop row because the two prompt different actions.
  ///
  /// In en, this message translates to:
  /// **'Photos that are not a leaf'**
  String get reliabilityRejectNotALeaf;

  /// Reliability: recall of the other_plant class.
  ///
  /// In en, this message translates to:
  /// **'Leaves of crops it doesn\'t know'**
  String get reliabilityRejectUnsupported;

  /// Under a rejection number that has no field measurement (model card: other_plant is validated on lab images only).
  ///
  /// In en, this message translates to:
  /// **'Measured on lab photos only. On real field photos it is likely lower.'**
  String get reliabilityLabOnlyNote;

  /// No description provided for @reliabilityNotMeasured.
  ///
  /// In en, this message translates to:
  /// **'Not measured yet'**
  String get reliabilityNotMeasured;

  /// An accuracy or recall on the Reliability screen. Digits already localised.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String reliabilityPercent(String value);

  /// How many test photos a number was measured on, beside its split tag. Digits already localised.
  ///
  /// In en, this message translates to:
  /// **'{count} photos'**
  String reliabilityPhotoCount(String count);

  /// No description provided for @reliabilityLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'What the app can\'t do'**
  String get reliabilityLimitsTitle;

  /// No description provided for @reliabilityLimitCrops.
  ///
  /// In en, this message translates to:
  /// **'Only rice, potato, tomato and corn'**
  String get reliabilityLimitCrops;

  /// No description provided for @reliabilityLimitOneLeaf.
  ///
  /// In en, this message translates to:
  /// **'One leaf per photo'**
  String get reliabilityLimitOneLeaf;

  /// Model card limitation: single-disease assumption.
  ///
  /// In en, this message translates to:
  /// **'It names one disease, even when a leaf has two'**
  String get reliabilityLimitOneDisease;

  /// Model card limitation: early-stage lesions.
  ///
  /// In en, this message translates to:
  /// **'Small, early spots are the hardest to catch'**
  String get reliabilityLimitEarly;

  /// Model card limitation: severity is not estimated.
  ///
  /// In en, this message translates to:
  /// **'It does not say how bad the disease is'**
  String get reliabilityLimitSeverity;

  /// Model card limitation: fine-grained tomato confusions.
  ///
  /// In en, this message translates to:
  /// **'Tomato spots that look alike are often mixed up'**
  String get reliabilityLimitTomato;

  /// Model card limitation: field data is scarce.
  ///
  /// In en, this message translates to:
  /// **'Tested on photos from few districts and phones'**
  String get reliabilityLimitFieldData;

  /// No description provided for @reliabilityLimitOfficer.
  ///
  /// In en, this message translates to:
  /// **'It does not replace an agriculture officer'**
  String get reliabilityLimitOfficer;

  /// No description provided for @modelInfoIntro.
  ///
  /// In en, this message translates to:
  /// **'Advanced: technical details for extension officers and developers.'**
  String get modelInfoIntro;

  /// No description provided for @modelInfoVariant.
  ///
  /// In en, this message translates to:
  /// **'Model variant'**
  String get modelInfoVariant;

  /// e.g. 'INT8 TFLite'. The variant name is technical and never translated.
  ///
  /// In en, this message translates to:
  /// **'{variant} TFLite'**
  String modelInfoVariantValue(String variant);

  /// No description provided for @modelInfoInputSize.
  ///
  /// In en, this message translates to:
  /// **'Input size'**
  String get modelInfoInputSize;

  /// Square model input. Digits already localised.
  ///
  /// In en, this message translates to:
  /// **'{size} × {size} px'**
  String modelInfoInputSizeValue(String size);

  /// No description provided for @modelInfoLastInference.
  ///
  /// In en, this message translates to:
  /// **'Last inference'**
  String get modelInfoLastInference;

  /// Inference time in milliseconds. Digits already localised.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms'**
  String modelInfoLatencyValue(String ms);

  /// No description provided for @modelInfoTopConfidence.
  ///
  /// In en, this message translates to:
  /// **'Top-1 confidence, raw'**
  String get modelInfoTopConfidence;

  /// The only raw percentage in the app (Model info only). Digits already localised.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String modelInfoConfidenceValue(String value);

  /// Model info: no leaf has been checked since the app opened.
  ///
  /// In en, this message translates to:
  /// **'No scan yet'**
  String get modelInfoNoScanYet;

  /// No description provided for @modelInfoSessionNote.
  ///
  /// In en, this message translates to:
  /// **'Last inference and confidence are from the newest scan since the app opened.'**
  String get modelInfoSessionNote;

  /// No description provided for @modelInfoPercentNote.
  ///
  /// In en, this message translates to:
  /// **'This is the only screen in the app that shows a raw percentage.'**
  String get modelInfoPercentNote;

  /// Result photo toggle (screen-reader label), off: lays a Grad-CAM spotlight over the photo.
  ///
  /// In en, this message translates to:
  /// **'Show where the app looked'**
  String get attentionShow;

  /// Same toggle, on.
  ///
  /// In en, this message translates to:
  /// **'Hide where the app looked'**
  String get attentionHide;

  /// No description provided for @attentionLoading.
  ///
  /// In en, this message translates to:
  /// **'Finding where the app looked…'**
  String get attentionLoading;

  /// Under the toggle while the spotlight is on: lit areas are what the model relied on.
  ///
  /// In en, this message translates to:
  /// **'The bright parts are where the app looked'**
  String get attentionShown;

  /// The Grad-CAM map was all zero: nothing to draw.
  ///
  /// In en, this message translates to:
  /// **'No part of the photo stood out'**
  String get attentionNothing;

  /// No description provided for @attentionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t show this for this photo'**
  String get attentionFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
