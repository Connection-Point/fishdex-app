import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ms.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('ms')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FishDex'**
  String get appTitle;

  /// No description provided for @navDex.
  ///
  /// In en, this message translates to:
  /// **'FishDex'**
  String get navDex;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get navScan;

  /// No description provided for @navJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get navJournal;

  /// No description provided for @navCatalogue.
  ///
  /// In en, this message translates to:
  /// **'Catalogue'**
  String get navCatalogue;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, angler'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Catch it. Scan it. Collect it.'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New to FishDex?'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Start your FishDex'**
  String get registerTitle;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @handle.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get handle;

  /// No description provided for @handleHelp.
  ///
  /// In en, this message translates to:
  /// **'Letters, numbers and _ only. Others will see this.'**
  String get handleHelp;

  /// No description provided for @passwordHelp.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters.'**
  String get passwordHelp;

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for that email, a reset link is on its way.'**
  String get resetSent;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @invalidHandle.
  ///
  /// In en, this message translates to:
  /// **'3–30 letters, numbers or _'**
  String get invalidHandle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search toman, haruan, Channa…'**
  String get searchHint;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @freshwater.
  ///
  /// In en, this message translates to:
  /// **'Freshwater'**
  String get freshwater;

  /// No description provided for @brackish.
  ///
  /// In en, this message translates to:
  /// **'Brackish'**
  String get brackish;

  /// No description provided for @marine.
  ///
  /// In en, this message translates to:
  /// **'Marine'**
  String get marine;

  /// No description provided for @native.
  ///
  /// In en, this message translates to:
  /// **'Native'**
  String get native;

  /// No description provided for @endemic.
  ///
  /// In en, this message translates to:
  /// **'Endemic'**
  String get endemic;

  /// No description provided for @introduced.
  ///
  /// In en, this message translates to:
  /// **'Introduced'**
  String get introduced;

  /// No description provided for @invasive.
  ///
  /// In en, this message translates to:
  /// **'Invasive'**
  String get invasive;

  /// No description provided for @uncertain.
  ///
  /// In en, this message translates to:
  /// **'Uncertain'**
  String get uncertain;

  /// No description provided for @noSpeciesFound.
  ///
  /// In en, this message translates to:
  /// **'No fish match that search.'**
  String get noSpeciesFound;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load. Check your connection.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @stateUnseen.
  ///
  /// In en, this message translates to:
  /// **'Not yet found'**
  String get stateUnseen;

  /// No description provided for @stateSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get stateSeen;

  /// No description provided for @stateCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get stateCollected;

  /// No description provided for @identification.
  ///
  /// In en, this message translates to:
  /// **'How to identify'**
  String get identification;

  /// No description provided for @habitat.
  ///
  /// In en, this message translates to:
  /// **'Habitat'**
  String get habitat;

  /// No description provided for @distribution.
  ///
  /// In en, this message translates to:
  /// **'Where it\'s found'**
  String get distribution;

  /// No description provided for @origin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get origin;

  /// No description provided for @conservation.
  ///
  /// In en, this message translates to:
  /// **'Conservation status'**
  String get conservation;

  /// No description provided for @conservationNone.
  ///
  /// In en, this message translates to:
  /// **'No assessment recorded yet.'**
  String get conservationNone;

  /// No description provided for @lookalikes.
  ///
  /// In en, this message translates to:
  /// **'Often confused with'**
  String get lookalikes;

  /// No description provided for @alsoKnownAs.
  ///
  /// In en, this message translates to:
  /// **'Also known as'**
  String get alsoKnownAs;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @maxLength.
  ///
  /// In en, this message translates to:
  /// **'Max length'**
  String get maxLength;

  /// No description provided for @protectedSpecies.
  ///
  /// In en, this message translates to:
  /// **'Protected species'**
  String get protectedSpecies;

  /// No description provided for @rarityNote.
  ///
  /// In en, this message translates to:
  /// **'Rarity shows how hard a fish is to find — not how endangered it is.'**
  String get rarityNote;

  /// No description provided for @allStates.
  ///
  /// In en, this message translates to:
  /// **'Recorded across Malaysia'**
  String get allStates;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before your first scan'**
  String get consentTitle;

  /// No description provided for @consentBody.
  ///
  /// In en, this message translates to:
  /// **'FishDex is in closed beta. Fish photos you scan are sent to Google\'s Gemini AI on its free tier, where Google may use them to improve its products and people may review them.'**
  String get consentBody;

  /// No description provided for @consentPoint1.
  ///
  /// In en, this message translates to:
  /// **'Photograph the fish — avoid faces, car plates and documents.'**
  String get consentPoint1;

  /// No description provided for @consentPoint2.
  ///
  /// In en, this message translates to:
  /// **'We never send your name, email or exact location to the AI.'**
  String get consentPoint2;

  /// No description provided for @consentPoint3.
  ///
  /// In en, this message translates to:
  /// **'You can delete your account and photos at any time.'**
  String get consentPoint3;

  /// No description provided for @consentAccept.
  ///
  /// In en, this message translates to:
  /// **'I understand — enable scanning'**
  String get consentAccept;

  /// No description provided for @consentLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get consentLater;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming in the next beta build'**
  String get comingSoon;

  /// No description provided for @scanIntro.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at a fish to identify it and add it to your FishDex.'**
  String get scanIntro;

  /// No description provided for @enableScanning.
  ///
  /// In en, this message translates to:
  /// **'Enable AI scanning'**
  String get enableScanning;

  /// No description provided for @scanningEnabled.
  ///
  /// In en, this message translates to:
  /// **'AI scanning is enabled'**
  String get scanningEnabled;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @scansToday.
  ///
  /// In en, this message translates to:
  /// **'Scans today'**
  String get scansToday;

  /// No description provided for @scansLeft.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {limit} left'**
  String scansLeft(int remaining, int limit);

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

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your account, photos and collection will be permanently deleted after 30 days. Signing in again before then cancels the deletion.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @betaBadge.
  ///
  /// In en, this message translates to:
  /// **'Closed beta'**
  String get betaBadge;

  /// No description provided for @scanTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get scanTakePhoto;

  /// No description provided for @scanFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get scanFromGallery;

  /// No description provided for @scanTips.
  ///
  /// In en, this message translates to:
  /// **'Lay the fish flat and shoot it side-on, with the whole body and tail in the frame.'**
  String get scanTips;

  /// No description provided for @scanPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing photo…'**
  String get scanPreparing;

  /// No description provided for @scanUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get scanUploading;

  /// No description provided for @scanIdentifying.
  ///
  /// In en, this message translates to:
  /// **'Identifying your fish…'**
  String get scanIdentifying;

  /// No description provided for @scanIdentifyingHint.
  ///
  /// In en, this message translates to:
  /// **'This can take up to a minute.'**
  String get scanIdentifyingHint;

  /// No description provided for @scanPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting to upload'**
  String get scanPendingTitle;

  /// No description provided for @scanPendingHint.
  ///
  /// In en, this message translates to:
  /// **'Saved on your phone. They upload when you\'re back online.'**
  String get scanPendingHint;

  /// No description provided for @scanRetryUploads.
  ///
  /// In en, this message translates to:
  /// **'Upload now'**
  String get scanRetryUploads;

  /// No description provided for @scanRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent scans'**
  String get scanRecentTitle;

  /// No description provided for @scanQueuedOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Your photo is saved and will upload later.'**
  String get scanQueuedOffline;

  /// No description provided for @scanQuotaReached.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used today\'s scans. Your photo is saved — try again after {time}.'**
  String scanQuotaReached(String time);

  /// No description provided for @statusWaitingCapacity.
  ///
  /// In en, this message translates to:
  /// **'Our AI has reached today\'s free limit. Your result will be ready after {time}.'**
  String statusWaitingCapacity(String time);

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t identify this photo. Please try another one.'**
  String get statusFailed;

  /// No description provided for @statusTimedOut.
  ///
  /// In en, this message translates to:
  /// **'This scan took too long. Please try again.'**
  String get statusTimedOut;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'This photo can\'t be used. Please take another one.'**
  String get statusRejected;

  /// No description provided for @statusQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusQueued;

  /// No description provided for @statusIdentified.
  ///
  /// In en, this message translates to:
  /// **'Identified'**
  String get statusIdentified;

  /// No description provided for @statusNeedsAnswer.
  ///
  /// In en, this message translates to:
  /// **'Needs your answer'**
  String get statusNeedsAnswer;

  /// No description provided for @outcomeNoFish.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find a fish in this photo.'**
  String get outcomeNoFish;

  /// No description provided for @outcomeNoFishHint.
  ///
  /// In en, this message translates to:
  /// **'Try again with the whole fish in view.'**
  String get outcomeNoFishHint;

  /// No description provided for @outcomeNotInCatalogue.
  ///
  /// In en, this message translates to:
  /// **'This fish isn\'t in the FishDex catalogue yet.'**
  String get outcomeNotInCatalogue;

  /// No description provided for @outcomeNotInCatalogueHint.
  ///
  /// In en, this message translates to:
  /// **'If you know what it is, search the catalogue. Otherwise it\'s saved to your journal as unidentified.'**
  String get outcomeNotInCatalogueHint;

  /// No description provided for @resultHighQuestion.
  ///
  /// In en, this message translates to:
  /// **'Is this your fish?'**
  String get resultHighQuestion;

  /// No description provided for @resultYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, that\'s it'**
  String get resultYes;

  /// No description provided for @resultNo.
  ///
  /// In en, this message translates to:
  /// **'No, it\'s something else'**
  String get resultNo;

  /// No description provided for @resultPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Which one is it?'**
  String get resultPickTitle;

  /// No description provided for @resultPickHint.
  ///
  /// In en, this message translates to:
  /// **'Compare with your photo and pick the best match.'**
  String get resultPickHint;

  /// No description provided for @resultSearchCatalogue.
  ///
  /// In en, this message translates to:
  /// **'Search the catalogue'**
  String get resultSearchCatalogue;

  /// No description provided for @resultNotSure.
  ///
  /// In en, this message translates to:
  /// **'I\'m not sure'**
  String get resultNotSure;

  /// No description provided for @resultNotListed.
  ///
  /// In en, this message translates to:
  /// **'It\'s not listed'**
  String get resultNotListed;

  /// No description provided for @resultAlreadyConfirmed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve already answered this scan.'**
  String get resultAlreadyConfirmed;

  /// No description provided for @resultContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get resultContinue;

  /// No description provided for @bandHigh.
  ///
  /// In en, this message translates to:
  /// **'Strong match'**
  String get bandHigh;

  /// No description provided for @bandMedium.
  ///
  /// In en, this message translates to:
  /// **'Possible match'**
  String get bandMedium;

  /// No description provided for @bandLow.
  ///
  /// In en, this message translates to:
  /// **'Uncertain'**
  String get bandLow;

  /// No description provided for @scanAnother.
  ///
  /// In en, this message translates to:
  /// **'Scan another fish'**
  String get scanAnother;

  /// No description provided for @decisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep it in your FishDex?'**
  String get decisionTitle;

  /// No description provided for @decisionCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get decisionCollect;

  /// No description provided for @decisionCollectHint.
  ///
  /// In en, this message translates to:
  /// **'Add the card to your FishDex.'**
  String get decisionCollectHint;

  /// No description provided for @decisionRelease.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get decisionRelease;

  /// No description provided for @decisionReleaseHint.
  ///
  /// In en, this message translates to:
  /// **'Log it as seen. You can still collect it later.'**
  String get decisionReleaseHint;

  /// No description provided for @decisionNotEligible.
  ///
  /// In en, this message translates to:
  /// **'Saved to your journal.'**
  String get decisionNotEligible;

  /// No description provided for @decisionNotEligibleHint.
  ///
  /// In en, this message translates to:
  /// **'Only fish confirmed from a real photo can be collected.'**
  String get decisionNotEligibleHint;

  /// No description provided for @decisionReleased.
  ///
  /// In en, this message translates to:
  /// **'Released! It\'s marked as seen in your FishDex.'**
  String get decisionReleased;

  /// No description provided for @revealNewSpecies.
  ///
  /// In en, this message translates to:
  /// **'New species!'**
  String get revealNewSpecies;

  /// No description provided for @revealCollectedTimes.
  ///
  /// In en, this message translates to:
  /// **'Collected ×{count}'**
  String revealCollectedTimes(int count);

  /// No description provided for @revealTapToFlip.
  ///
  /// In en, this message translates to:
  /// **'Tap the card'**
  String get revealTapToFlip;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// No description provided for @journalFilterCatches.
  ///
  /// In en, this message translates to:
  /// **'Catches'**
  String get journalFilterCatches;

  /// No description provided for @journalFilterSightings.
  ///
  /// In en, this message translates to:
  /// **'Sightings'**
  String get journalFilterSightings;

  /// No description provided for @journalEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your timeline is empty. Scan a fish to log your first catch.'**
  String get journalEmpty;

  /// No description provided for @journalEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get journalEmptyFiltered;

  /// No description provided for @typeCaught.
  ///
  /// In en, this message translates to:
  /// **'Caught'**
  String get typeCaught;

  /// No description provided for @typeSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get typeSeen;

  /// No description provided for @unidentifiedFish.
  ///
  /// In en, this message translates to:
  /// **'Unidentified fish'**
  String get unidentifiedFish;

  /// No description provided for @dayPartDawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn'**
  String get dayPartDawn;

  /// No description provided for @dayPartMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get dayPartMorning;

  /// No description provided for @dayPartAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get dayPartAfternoon;

  /// No description provided for @dayPartEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get dayPartEvening;

  /// No description provided for @dayPartNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get dayPartNight;

  /// No description provided for @catchDetails.
  ///
  /// In en, this message translates to:
  /// **'Catch details'**
  String get catchDetails;

  /// No description provided for @sightingDetails.
  ///
  /// In en, this message translates to:
  /// **'Sighting details'**
  String get sightingDetails;

  /// No description provided for @entryTypeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Did you catch it or just see it?'**
  String get entryTypeQuestion;

  /// No description provided for @fieldWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get fieldWhen;

  /// No description provided for @fieldTimeOfDay.
  ///
  /// In en, this message translates to:
  /// **'Time of day'**
  String get fieldTimeOfDay;

  /// No description provided for @fieldPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get fieldPlace;

  /// No description provided for @fieldSightedAt.
  ///
  /// In en, this message translates to:
  /// **'Sighted at'**
  String get fieldSightedAt;

  /// No description provided for @fieldPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tasik Kenyir, Jeti Pulau Tuba'**
  String get fieldPlaceHint;

  /// No description provided for @fieldWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get fieldWeight;

  /// No description provided for @fieldWeightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get fieldWeightKg;

  /// No description provided for @fieldLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get fieldLength;

  /// No description provided for @fieldLengthCm.
  ///
  /// In en, this message translates to:
  /// **'Length (cm)'**
  String get fieldLengthCm;

  /// No description provided for @fieldMethod.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get fieldMethod;

  /// No description provided for @fieldRod.
  ///
  /// In en, this message translates to:
  /// **'Rod'**
  String get fieldRod;

  /// No description provided for @fieldReel.
  ///
  /// In en, this message translates to:
  /// **'Reel'**
  String get fieldReel;

  /// No description provided for @fieldLure.
  ///
  /// In en, this message translates to:
  /// **'Lure / bait'**
  String get fieldLure;

  /// No description provided for @fieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get fieldNotes;

  /// No description provided for @gearTitle.
  ///
  /// In en, this message translates to:
  /// **'Gear'**
  String get gearTitle;

  /// No description provided for @methodCastingLure.
  ///
  /// In en, this message translates to:
  /// **'Lure casting'**
  String get methodCastingLure;

  /// No description provided for @methodBait.
  ///
  /// In en, this message translates to:
  /// **'Bait'**
  String get methodBait;

  /// No description provided for @methodFly.
  ///
  /// In en, this message translates to:
  /// **'Fly'**
  String get methodFly;

  /// No description provided for @methodJigging.
  ///
  /// In en, this message translates to:
  /// **'Jigging'**
  String get methodJigging;

  /// No description provided for @methodTrolling.
  ///
  /// In en, this message translates to:
  /// **'Trolling'**
  String get methodTrolling;

  /// No description provided for @methodNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get methodNet;

  /// No description provided for @methodHandline.
  ///
  /// In en, this message translates to:
  /// **'Handline'**
  String get methodHandline;

  /// No description provided for @methodOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get methodOther;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Pin my current location'**
  String get useMyLocation;

  /// No description provided for @locationPinned.
  ///
  /// In en, this message translates to:
  /// **'GPS pin saved · only you can see it'**
  String get locationPinned;

  /// No description provided for @locationRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove pin'**
  String get locationRemove;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied.'**
  String get locationDenied;

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to pin this spot.'**
  String get locationOff;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Try again outside.'**
  String get locationFailed;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get invalidNumber;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @addDetails.
  ///
  /// In en, this message translates to:
  /// **'Add details'**
  String get addDetails;

  /// No description provided for @noDetailsYet.
  ///
  /// In en, this message translates to:
  /// **'No details yet. Add the place, time and gear you used.'**
  String get noDetailsYet;

  /// No description provided for @scanTypeCaught.
  ///
  /// In en, this message translates to:
  /// **'I caught it'**
  String get scanTypeCaught;

  /// No description provided for @scanTypeSeen.
  ///
  /// In en, this message translates to:
  /// **'I saw it'**
  String get scanTypeSeen;

  /// No description provided for @photoNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'No photo for this entry'**
  String get photoNotAvailable;

  /// No description provided for @shareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareTitle;

  /// No description provided for @shareButton.
  ///
  /// In en, this message translates to:
  /// **'Share to Instagram & more'**
  String get shareButton;

  /// No description provided for @shareStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get shareStory;

  /// No description provided for @sharePost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get sharePost;

  /// No description provided for @shareStyleCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get shareStyleCard;

  /// No description provided for @shareStylePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get shareStylePhoto;

  /// No description provided for @shareNewSpecies.
  ///
  /// In en, this message translates to:
  /// **'NEW SPECIES!'**
  String get shareNewSpecies;

  /// No description provided for @shareCollected.
  ///
  /// In en, this message translates to:
  /// **'COLLECTED'**
  String get shareCollected;

  /// No description provided for @shareFooter.
  ///
  /// In en, this message translates to:
  /// **'Logged with FishDex'**
  String get shareFooter;

  /// No description provided for @shareCaption.
  ///
  /// In en, this message translates to:
  /// **'My {name} on FishDex 🎣 #FishDex #MancingMalaysia'**
  String shareCaption(String name);

  /// No description provided for @sharePlaceHidden.
  ///
  /// In en, this message translates to:
  /// **'Your fishing spot is hidden. Tap Place to show it.'**
  String get sharePlaceHidden;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the picture. Try again.'**
  String get shareFailed;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @dexCollectedOf.
  ///
  /// In en, this message translates to:
  /// **'{collected} / {total} collected'**
  String dexCollectedOf(int collected, int total);

  /// No description provided for @dexProgressDetail.
  ///
  /// In en, this message translates to:
  /// **'{seen} seen · {missing} still to find'**
  String dexProgressDetail(int seen, int missing);

  /// No description provided for @dexFilterCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get dexFilterCollected;

  /// No description provided for @dexFilterSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get dexFilterSeen;

  /// No description provided for @dexFilterMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get dexFilterMissing;

  /// No description provided for @dexNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get dexNew;

  /// No description provided for @dexEmptyFilter.
  ///
  /// In en, this message translates to:
  /// **'No cards here yet.'**
  String get dexEmptyFilter;

  /// No description provided for @dexUnseenHint.
  ///
  /// In en, this message translates to:
  /// **'Card #{number} is still a mystery. It\'s a fish from the {family} family. Keep fishing!'**
  String dexUnseenHint(String number, String family);

  /// No description provided for @dexUnseenHintNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Card #{number} is still a mystery. Keep fishing!'**
  String dexUnseenHintNoFamily(String number);

  /// No description provided for @dexSeenHint.
  ///
  /// In en, this message translates to:
  /// **'You\'ve met this fish but released it. Catch one and choose Collect to get the card.'**
  String get dexSeenHint;

  /// No description provided for @dexPersonalBest.
  ///
  /// In en, this message translates to:
  /// **'Personal best'**
  String get dexPersonalBest;

  /// No description provided for @dexHeaviest.
  ///
  /// In en, this message translates to:
  /// **'Heaviest'**
  String get dexHeaviest;

  /// No description provided for @dexLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get dexLongest;

  /// No description provided for @dexTimesCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get dexTimesCollected;

  /// No description provided for @dexTimesReleased.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get dexTimesReleased;

  /// No description provided for @dexTimesTotal.
  ///
  /// In en, this message translates to:
  /// **'Encounters'**
  String get dexTimesTotal;

  /// No description provided for @dexFirstCollected.
  ///
  /// In en, this message translates to:
  /// **'First collected'**
  String get dexFirstCollected;

  /// No description provided for @dexFirstSeen.
  ///
  /// In en, this message translates to:
  /// **'First seen'**
  String get dexFirstSeen;

  /// No description provided for @dexYourCatches.
  ///
  /// In en, this message translates to:
  /// **'Your catches'**
  String get dexYourCatches;

  /// No description provided for @dexViewInCatalogue.
  ///
  /// In en, this message translates to:
  /// **'Species info'**
  String get dexViewInCatalogue;

  /// No description provided for @dexFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get dexFavorite;

  /// No description provided for @dexUnfavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove favourite'**
  String get dexUnfavorite;

  /// No description provided for @dexTiltHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the card to tilt it'**
  String get dexTiltHint;

  /// No description provided for @dexNoBestYet.
  ///
  /// In en, this message translates to:
  /// **'Add weight or length in the journal to track your personal best.'**
  String get dexNoBestYet;

  /// No description provided for @planFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get planFree;

  /// No description provided for @planPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get planPremium;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'FishDex Premium'**
  String get premiumTitle;

  /// No description provided for @premiumMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly plan'**
  String get premiumMonthly;

  /// No description provided for @premiumYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly plan'**
  String get premiumYearly;

  /// No description provided for @premiumRenews.
  ///
  /// In en, this message translates to:
  /// **'Renews on {date}'**
  String premiumRenews(String date);

  /// No description provided for @premiumEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}'**
  String premiumEnds(String date);

  /// No description provided for @premiumFromWeb.
  ///
  /// In en, this message translates to:
  /// **'Subscribed on the FishDex website. Manage it there.'**
  String get premiumFromWeb;

  /// No description provided for @premiumFromPlay.
  ///
  /// In en, this message translates to:
  /// **'Subscribed with Google Play. Manage it in the Play Store.'**
  String get premiumFromPlay;

  /// No description provided for @premiumGranted.
  ///
  /// In en, this message translates to:
  /// **'Premium for beta testers'**
  String get premiumGranted;

  /// No description provided for @premiumPaymentProblem.
  ///
  /// In en, this message translates to:
  /// **'Your last payment didn\'t go through. Please update your payment method where you subscribed.'**
  String get premiumPaymentProblem;

  /// No description provided for @scansLeftToday.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {limit} scans left today'**
  String scansLeftToday(int remaining, int limit);

  /// No description provided for @goPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Get FishDex Premium'**
  String get goPremiumTitle;

  /// No description provided for @goPremiumBody.
  ///
  /// In en, this message translates to:
  /// **'More fish scans every day. Opens the FishDex website.'**
  String get goPremiumBody;

  /// No description provided for @premiumOpenWeb.
  ///
  /// In en, this message translates to:
  /// **'Tap to manage on the FishDex website.'**
  String get premiumOpenWeb;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the browser.'**
  String get linkOpenFailed;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ms'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ms':
      return AppLocalizationsMs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
