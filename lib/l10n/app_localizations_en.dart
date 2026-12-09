// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FishDex';

  @override
  String get navDex => 'FishDex';

  @override
  String get navScan => 'Scan';

  @override
  String get navJournal => 'Journal';

  @override
  String get navCatalogue => 'Catalogue';

  @override
  String get navProfile => 'Profile';

  @override
  String get loginTitle => 'Welcome back, angler';

  @override
  String get loginSubtitle => 'Catch it. Scan it. Collect it.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get noAccount => 'New to FishDex?';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get or => 'or';

  @override
  String get registerTitle => 'Start your FishDex';

  @override
  String get displayName => 'Display name';

  @override
  String get handle => 'Username';

  @override
  String get handleHelp => 'Letters, numbers and _ only. Others will see this.';

  @override
  String get passwordHelp => 'At least 8 characters.';

  @override
  String get resetSent => 'If an account exists for that email, a reset link is on its way.';

  @override
  String get required => 'Required';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get passwordTooShort => 'At least 8 characters';

  @override
  String get invalidHandle => '3–30 letters, numbers or _';

  @override
  String get searchHint => 'Search toman, haruan, Channa…';

  @override
  String get filterAll => 'All';

  @override
  String get freshwater => 'Freshwater';

  @override
  String get brackish => 'Brackish';

  @override
  String get marine => 'Marine';

  @override
  String get native => 'Native';

  @override
  String get endemic => 'Endemic';

  @override
  String get introduced => 'Introduced';

  @override
  String get invasive => 'Invasive';

  @override
  String get uncertain => 'Uncertain';

  @override
  String get noSpeciesFound => 'No fish match that search.';

  @override
  String get loadError => 'Couldn\'t load. Check your connection.';

  @override
  String get retry => 'Retry';

  @override
  String get stateUnseen => 'Not yet found';

  @override
  String get stateSeen => 'Seen';

  @override
  String get stateCollected => 'Collected';

  @override
  String get identification => 'How to identify';

  @override
  String get habitat => 'Habitat';

  @override
  String get distribution => 'Where it\'s found';

  @override
  String get origin => 'Origin';

  @override
  String get conservation => 'Conservation status';

  @override
  String get conservationNone => 'No assessment recorded yet.';

  @override
  String get lookalikes => 'Often confused with';

  @override
  String get alsoKnownAs => 'Also known as';

  @override
  String get family => 'Family';

  @override
  String get maxLength => 'Max length';

  @override
  String get protectedSpecies => 'Protected species';

  @override
  String get rarityNote => 'Rarity shows how hard a fish is to find — not how endangered it is.';

  @override
  String get allStates => 'Recorded across Malaysia';

  @override
  String get consentTitle => 'Before your first scan';

  @override
  String get consentBody =>
      'FishDex is in closed beta. Fish photos you scan are sent to Google\'s Gemini AI on its free tier, where Google may use them to improve its products and people may review them.';

  @override
  String get consentPoint1 => 'Photograph the fish — avoid faces, car plates and documents.';

  @override
  String get consentPoint2 => 'We never send your name, email or exact location to the AI.';

  @override
  String get consentPoint3 => 'You can delete your account and photos at any time.';

  @override
  String get consentAccept => 'I understand — enable scanning';

  @override
  String get consentLater => 'Not now';

  @override
  String get comingSoon => 'Coming in the next beta build';

  @override
  String get scanIntro => 'Point your camera at a fish to identify it and add it to your FishDex.';

  @override
  String get enableScanning => 'Enable AI scanning';

  @override
  String get scanningEnabled => 'AI scanning is enabled';

  @override
  String get language => 'Language';

  @override
  String get scansToday => 'Scans today';

  @override
  String scansLeft(int remaining, int limit) {
    return '$remaining of $limit left';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountBody =>
      'Your account, photos and collection will be permanently deleted after 30 days. Signing in again before then cancels the deletion.';

  @override
  String get deleteAccountConfirm => 'Delete my account';

  @override
  String get cancel => 'Cancel';

  @override
  String get betaBadge => 'Closed beta';

  @override
  String get scanTakePhoto => 'Take a photo';

  @override
  String get scanFromGallery => 'Choose from gallery';

  @override
  String get scanTips => 'Lay the fish flat and shoot it side-on, with the whole body and tail in the frame.';

  @override
  String get scanPreparing => 'Preparing photo…';

  @override
  String get scanUploading => 'Uploading…';

  @override
  String get scanIdentifying => 'Identifying your fish…';

  @override
  String get scanIdentifyingHint => 'This can take up to a minute.';

  @override
  String get scanPendingTitle => 'Waiting to upload';

  @override
  String get scanPendingHint => 'Saved on your phone. They upload when you\'re back online.';

  @override
  String get scanRetryUploads => 'Upload now';

  @override
  String get scanRecentTitle => 'Recent scans';

  @override
  String get scanQueuedOffline => 'No connection. Your photo is saved and will upload later.';

  @override
  String scanQuotaReached(String time) {
    return 'You\'ve used today\'s scans. Your photo is saved — try again after $time.';
  }

  @override
  String statusWaitingCapacity(String time) {
    return 'Our AI has reached today\'s free limit. Your result will be ready after $time.';
  }

  @override
  String get statusFailed => 'We couldn\'t identify this photo. Please try another one.';

  @override
  String get statusTimedOut => 'This scan took too long. Please try again.';

  @override
  String get statusRejected => 'This photo can\'t be used. Please take another one.';

  @override
  String get statusQueued => 'Waiting';

  @override
  String get statusIdentified => 'Identified';

  @override
  String get statusNeedsAnswer => 'Needs your answer';

  @override
  String get outcomeNoFish => 'We couldn\'t find a fish in this photo.';

  @override
  String get outcomeNoFishHint => 'Try again with the whole fish in view.';

  @override
  String get outcomeNotInCatalogue => 'This fish isn\'t in the FishDex catalogue yet.';

  @override
  String get outcomeNotInCatalogueHint =>
      'If you know what it is, search the catalogue. Otherwise it\'s saved to your journal as unidentified.';

  @override
  String get resultHighQuestion => 'Is this your fish?';

  @override
  String get resultYes => 'Yes, that\'s it';

  @override
  String get resultNo => 'No, it\'s something else';

  @override
  String get resultPickTitle => 'Which one is it?';

  @override
  String get resultPickHint => 'Compare with your photo and pick the best match.';

  @override
  String get resultSearchCatalogue => 'Search the catalogue';

  @override
  String get resultNotSure => 'I\'m not sure';

  @override
  String get resultNotListed => 'It\'s not listed';

  @override
  String get resultAlreadyConfirmed => 'You\'ve already answered this scan.';

  @override
  String get resultContinue => 'Continue';

  @override
  String get bandHigh => 'Strong match';

  @override
  String get bandMedium => 'Possible match';

  @override
  String get bandLow => 'Uncertain';

  @override
  String get scanAnother => 'Scan another fish';

  @override
  String get decisionTitle => 'Keep it in your FishDex?';

  @override
  String get decisionCollect => 'Collect';

  @override
  String get decisionCollectHint => 'Add the card to your FishDex.';

  @override
  String get decisionRelease => 'Release';

  @override
  String get decisionReleaseHint => 'Log it as seen. You can still collect it later.';

  @override
  String get decisionNotEligible => 'Saved to your journal.';

  @override
  String get decisionNotEligibleHint => 'Only fish confirmed from a real photo can be collected.';

  @override
  String get decisionReleased => 'Released! It\'s marked as seen in your FishDex.';

  @override
  String get revealNewSpecies => 'New species!';

  @override
  String revealCollectedTimes(int count) {
    return 'Collected ×$count';
  }

  @override
  String get revealTapToFlip => 'Tap the card';

  @override
  String get done => 'Done';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get journalFilterCatches => 'Catches';

  @override
  String get journalFilterSightings => 'Sightings';

  @override
  String get journalEmpty => 'Your timeline is empty. Scan a fish to log your first catch.';

  @override
  String get journalEmptyFiltered => 'Nothing here yet.';

  @override
  String get typeCaught => 'Caught';

  @override
  String get typeSeen => 'Seen';

  @override
  String get unidentifiedFish => 'Unidentified fish';

  @override
  String get dayPartDawn => 'Dawn';

  @override
  String get dayPartMorning => 'Morning';

  @override
  String get dayPartAfternoon => 'Afternoon';

  @override
  String get dayPartEvening => 'Evening';

  @override
  String get dayPartNight => 'Night';

  @override
  String get catchDetails => 'Catch details';

  @override
  String get sightingDetails => 'Sighting details';

  @override
  String get entryTypeQuestion => 'Did you catch it or just see it?';

  @override
  String get fieldWhen => 'When';

  @override
  String get fieldTimeOfDay => 'Time of day';

  @override
  String get fieldPlace => 'Place';

  @override
  String get fieldSightedAt => 'Sighted at';

  @override
  String get fieldPlaceHint => 'e.g. Tasik Kenyir, Jeti Pulau Tuba';

  @override
  String get fieldWeight => 'Weight';

  @override
  String get fieldWeightKg => 'Weight (kg)';

  @override
  String get fieldLength => 'Length';

  @override
  String get fieldLengthCm => 'Length (cm)';

  @override
  String get fieldMethod => 'Method';

  @override
  String get fieldRod => 'Rod';

  @override
  String get fieldReel => 'Reel';

  @override
  String get fieldLure => 'Lure / bait';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get gearTitle => 'Gear';

  @override
  String get methodCastingLure => 'Lure casting';

  @override
  String get methodBait => 'Bait';

  @override
  String get methodFly => 'Fly';

  @override
  String get methodJigging => 'Jigging';

  @override
  String get methodTrolling => 'Trolling';

  @override
  String get methodNet => 'Net';

  @override
  String get methodHandline => 'Handline';

  @override
  String get methodOther => 'Other';

  @override
  String get useMyLocation => 'Pin my current location';

  @override
  String get locationPinned => 'GPS pin saved · only you can see it';

  @override
  String get locationRemove => 'Remove pin';

  @override
  String get locationDenied => 'Location permission was denied.';

  @override
  String get locationOff => 'Turn on location to pin this spot.';

  @override
  String get locationFailed => 'Couldn\'t get your location. Try again outside.';

  @override
  String get invalidNumber => 'Enter a number';

  @override
  String get edit => 'Edit';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get addDetails => 'Add details';

  @override
  String get noDetailsYet => 'No details yet. Add the place, time and gear you used.';

  @override
  String get scanTypeCaught => 'I caught it';

  @override
  String get scanTypeSeen => 'I saw it';

  @override
  String get photoNotAvailable => 'No photo for this entry';

  @override
  String get shareTitle => 'Share';

  @override
  String get shareButton => 'Share to Instagram & more';

  @override
  String get shareStory => 'Story';

  @override
  String get sharePost => 'Post';

  @override
  String get shareStyleCard => 'Card';

  @override
  String get shareStylePhoto => 'Photo';

  @override
  String get shareNewSpecies => 'NEW SPECIES!';

  @override
  String get shareCollected => 'COLLECTED';

  @override
  String get shareFooter => 'Logged with FishDex';

  @override
  String shareCaption(String name) {
    return 'My $name on FishDex 🎣 #FishDex #MancingMalaysia';
  }

  @override
  String get sharePlaceHidden => 'Your fishing spot is hidden. Tap Place to show it.';

  @override
  String get shareFailed => 'Couldn\'t create the picture. Try again.';

  @override
  String get share => 'Share';

  @override
  String dexCollectedOf(int collected, int total) {
    return '$collected / $total collected';
  }

  @override
  String dexProgressDetail(int seen, int missing) {
    return '$seen seen · $missing still to find';
  }

  @override
  String get dexFilterCollected => 'Collected';

  @override
  String get dexFilterSeen => 'Seen';

  @override
  String get dexFilterMissing => 'Missing';

  @override
  String get dexNew => 'NEW';

  @override
  String get dexEmptyFilter => 'No cards here yet.';

  @override
  String dexUnseenHint(String number, String family) {
    return 'Card #$number is still a mystery. It\'s a fish from the $family family. Keep fishing!';
  }

  @override
  String dexUnseenHintNoFamily(String number) {
    return 'Card #$number is still a mystery. Keep fishing!';
  }

  @override
  String get dexSeenHint => 'You\'ve met this fish but released it. Catch one and choose Collect to get the card.';

  @override
  String get dexPersonalBest => 'Personal best';

  @override
  String get dexHeaviest => 'Heaviest';

  @override
  String get dexLongest => 'Longest';

  @override
  String get dexTimesCollected => 'Collected';

  @override
  String get dexTimesReleased => 'Released';

  @override
  String get dexTimesTotal => 'Encounters';

  @override
  String get dexFirstCollected => 'First collected';

  @override
  String get dexFirstSeen => 'First seen';

  @override
  String get dexYourCatches => 'Your catches';

  @override
  String get dexViewInCatalogue => 'Species info';

  @override
  String get dexFavorite => 'Favourite';

  @override
  String get dexUnfavorite => 'Remove favourite';

  @override
  String get dexTiltHint => 'Drag the card to tilt it';

  @override
  String get dexNoBestYet => 'Add weight or length in the journal to track your personal best.';

  @override
  String get planFree => 'Free';

  @override
  String get planPremium => 'Premium';

  @override
  String get premiumTitle => 'FishDex Premium';

  @override
  String get premiumMonthly => 'Monthly plan';

  @override
  String get premiumYearly => 'Yearly plan';

  @override
  String premiumRenews(String date) {
    return 'Renews on $date';
  }

  @override
  String premiumEnds(String date) {
    return 'Ends on $date';
  }

  @override
  String get premiumFromWeb => 'Subscribed on the FishDex website. Manage it there.';

  @override
  String get premiumFromPlay => 'Subscribed with Google Play. Manage it in the Play Store.';

  @override
  String get premiumGranted => 'Premium for beta testers';

  @override
  String get premiumPaymentProblem => 'Your last payment didn\'t go through. Please update your payment method where you subscribed.';

  @override
  String scansLeftToday(int remaining, int limit) {
    return '$remaining of $limit scans left today';
  }

  @override
  String get goPremiumTitle => 'Get FishDex Premium';

  @override
  String get goPremiumBody => 'More fish scans every day. Opens the FishDex website.';

  @override
  String get premiumOpenWeb => 'Tap to manage on the FishDex website.';

  @override
  String get linkOpenFailed => 'Couldn\'t open the browser.';
}
