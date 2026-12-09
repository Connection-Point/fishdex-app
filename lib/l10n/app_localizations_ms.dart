// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get appTitle => 'FishDex';

  @override
  String get navDex => 'FishDex';

  @override
  String get navScan => 'Imbas';

  @override
  String get navJournal => 'Jurnal';

  @override
  String get navCatalogue => 'Katalog';

  @override
  String get navProfile => 'Profil';

  @override
  String get loginTitle => 'Selamat kembali, kaki pancing';

  @override
  String get loginSubtitle => 'Tangkap. Imbas. Kumpul.';

  @override
  String get email => 'E-mel';

  @override
  String get password => 'Kata laluan';

  @override
  String get signIn => 'Log masuk';

  @override
  String get createAccount => 'Daftar akaun';

  @override
  String get noAccount => 'Baru di FishDex?';

  @override
  String get haveAccount => 'Sudah ada akaun?';

  @override
  String get forgotPassword => 'Lupa kata laluan?';

  @override
  String get continueWithGoogle => 'Teruskan dengan Google';

  @override
  String get or => 'atau';

  @override
  String get registerTitle => 'Mulakan FishDex anda';

  @override
  String get displayName => 'Nama paparan';

  @override
  String get handle => 'Nama pengguna';

  @override
  String get handleHelp => 'Huruf, nombor dan _ sahaja. Akan dilihat oleh orang lain.';

  @override
  String get passwordHelp => 'Sekurang-kurangnya 8 aksara.';

  @override
  String get resetSent => 'Jika akaun wujud untuk e-mel itu, pautan tetapan semula sedang dihantar.';

  @override
  String get required => 'Wajib diisi';

  @override
  String get invalidEmail => 'Masukkan e-mel yang sah';

  @override
  String get passwordTooShort => 'Sekurang-kurangnya 8 aksara';

  @override
  String get invalidHandle => '3–30 huruf, nombor atau _';

  @override
  String get searchHint => 'Cari toman, haruan, Channa…';

  @override
  String get filterAll => 'Semua';

  @override
  String get freshwater => 'Air tawar';

  @override
  String get brackish => 'Air payau';

  @override
  String get marine => 'Laut';

  @override
  String get native => 'Asli';

  @override
  String get endemic => 'Endemik';

  @override
  String get introduced => 'Diperkenalkan';

  @override
  String get invasive => 'Invasif';

  @override
  String get uncertain => 'Tidak pasti';

  @override
  String get noSpeciesFound => 'Tiada ikan sepadan dengan carian itu.';

  @override
  String get loadError => 'Gagal dimuatkan. Semak sambungan anda.';

  @override
  String get retry => 'Cuba lagi';

  @override
  String get stateUnseen => 'Belum dijumpai';

  @override
  String get stateSeen => 'Pernah dilihat';

  @override
  String get stateCollected => 'Dikumpul';

  @override
  String get identification => 'Cara mengenal pasti';

  @override
  String get habitat => 'Habitat';

  @override
  String get distribution => 'Taburan';

  @override
  String get origin => 'Asal usul';

  @override
  String get conservation => 'Status pemuliharaan';

  @override
  String get conservationNone => 'Belum ada penilaian direkodkan.';

  @override
  String get lookalikes => 'Sering disalah anggap sebagai';

  @override
  String get alsoKnownAs => 'Juga dikenali sebagai';

  @override
  String get family => 'Famili';

  @override
  String get maxLength => 'Panjang maksimum';

  @override
  String get protectedSpecies => 'Spesies dilindungi';

  @override
  String get rarityNote => 'Kejarangan menunjukkan betapa sukar ikan ini dijumpai — bukan tahap keterancamannya.';

  @override
  String get allStates => 'Direkodkan di seluruh Malaysia';

  @override
  String get consentTitle => 'Sebelum imbasan pertama anda';

  @override
  String get consentBody =>
      'FishDex dalam beta tertutup. Gambar ikan yang anda imbas dihantar ke AI Gemini Google pada peringkat percuma, di mana Google boleh menggunakannya untuk menambah baik produknya dan manusia mungkin menyemaknya.';

  @override
  String get consentPoint1 => 'Ambil gambar ikan sahaja — elakkan wajah, nombor plat dan dokumen.';

  @override
  String get consentPoint2 => 'Kami tidak sekali-kali menghantar nama, e-mel atau lokasi tepat anda kepada AI.';

  @override
  String get consentPoint3 => 'Anda boleh memadam akaun dan gambar anda pada bila-bila masa.';

  @override
  String get consentAccept => 'Saya faham — aktifkan imbasan';

  @override
  String get consentLater => 'Bukan sekarang';

  @override
  String get comingSoon => 'Akan datang dalam binaan beta seterusnya';

  @override
  String get scanIntro => 'Halakan kamera ke arah ikan untuk mengenal pastinya dan menambahnya ke FishDex anda.';

  @override
  String get enableScanning => 'Aktifkan imbasan AI';

  @override
  String get scanningEnabled => 'Imbasan AI telah diaktifkan';

  @override
  String get language => 'Bahasa';

  @override
  String get scansToday => 'Imbasan hari ini';

  @override
  String scansLeft(int remaining, int limit) {
    return '$remaining daripada $limit berbaki';
  }

  @override
  String get signOut => 'Log keluar';

  @override
  String get deleteAccount => 'Padam akaun';

  @override
  String get deleteAccountBody =>
      'Akaun, gambar dan koleksi anda akan dipadam secara kekal selepas 30 hari. Log masuk semula sebelum itu akan membatalkan pemadaman.';

  @override
  String get deleteAccountConfirm => 'Padam akaun saya';

  @override
  String get cancel => 'Batal';

  @override
  String get betaBadge => 'Beta tertutup';

  @override
  String get scanTakePhoto => 'Ambil gambar';

  @override
  String get scanFromGallery => 'Pilih dari galeri';

  @override
  String get scanTips => 'Letakkan ikan mendatar dan ambil dari sisi, dengan seluruh badan dan ekor dalam bingkai.';

  @override
  String get scanPreparing => 'Menyediakan gambar…';

  @override
  String get scanUploading => 'Memuat naik…';

  @override
  String get scanIdentifying => 'Mengenal pasti ikan anda…';

  @override
  String get scanIdentifyingHint => 'Ini boleh mengambil masa sehingga seminit.';

  @override
  String get scanPendingTitle => 'Menunggu untuk dimuat naik';

  @override
  String get scanPendingHint => 'Disimpan dalam telefon anda. Gambar akan dimuat naik apabila anda kembali dalam talian.';

  @override
  String get scanRetryUploads => 'Muat naik sekarang';

  @override
  String get scanRecentTitle => 'Imbasan terkini';

  @override
  String get scanQueuedOffline => 'Tiada sambungan. Gambar anda disimpan dan akan dimuat naik kemudian.';

  @override
  String scanQuotaReached(String time) {
    return 'Anda telah menggunakan semua imbasan hari ini. Gambar anda disimpan — cuba lagi selepas $time.';
  }

  @override
  String statusWaitingCapacity(String time) {
    return 'AI kami telah mencapai had percuma hari ini. Keputusan anda akan siap selepas $time.';
  }

  @override
  String get statusFailed => 'Kami tidak dapat mengenal pasti gambar ini. Sila cuba gambar lain.';

  @override
  String get statusTimedOut => 'Imbasan ini mengambil masa terlalu lama. Sila cuba lagi.';

  @override
  String get statusRejected => 'Gambar ini tidak boleh digunakan. Sila ambil gambar lain.';

  @override
  String get statusQueued => 'Menunggu';

  @override
  String get statusIdentified => 'Dikenal pasti';

  @override
  String get statusNeedsAnswer => 'Perlukan jawapan anda';

  @override
  String get outcomeNoFish => 'Kami tidak menjumpai ikan dalam gambar ini.';

  @override
  String get outcomeNoFishHint => 'Cuba lagi dengan seluruh ikan kelihatan.';

  @override
  String get outcomeNotInCatalogue => 'Ikan ini belum ada dalam katalog FishDex.';

  @override
  String get outcomeNotInCatalogueHint =>
      'Jika anda tahu ikan apa, cari dalam katalog. Jika tidak, ia disimpan dalam jurnal anda sebagai tidak dikenal pasti.';

  @override
  String get resultHighQuestion => 'Adakah ini ikan anda?';

  @override
  String get resultYes => 'Ya, betul';

  @override
  String get resultNo => 'Bukan, ikan lain';

  @override
  String get resultPickTitle => 'Yang mana satu?';

  @override
  String get resultPickHint => 'Bandingkan dengan gambar anda dan pilih yang paling sepadan.';

  @override
  String get resultSearchCatalogue => 'Cari dalam katalog';

  @override
  String get resultNotSure => 'Saya tidak pasti';

  @override
  String get resultNotListed => 'Tiada dalam senarai';

  @override
  String get resultAlreadyConfirmed => 'Anda sudah menjawab imbasan ini.';

  @override
  String get resultContinue => 'Teruskan';

  @override
  String get bandHigh => 'Padanan kuat';

  @override
  String get bandMedium => 'Mungkin padan';

  @override
  String get bandLow => 'Tidak pasti';

  @override
  String get scanAnother => 'Imbas ikan lain';

  @override
  String get decisionTitle => 'Simpan dalam FishDex anda?';

  @override
  String get decisionCollect => 'Kumpul';

  @override
  String get decisionCollectHint => 'Tambah kad ke FishDex anda.';

  @override
  String get decisionRelease => 'Lepaskan';

  @override
  String get decisionReleaseHint => 'Rekod sebagai dilihat. Anda masih boleh mengumpulnya kemudian.';

  @override
  String get decisionNotEligible => 'Disimpan dalam jurnal anda.';

  @override
  String get decisionNotEligibleHint => 'Hanya ikan yang disahkan daripada gambar sebenar boleh dikumpul.';

  @override
  String get decisionReleased => 'Dilepaskan! Ia ditanda sebagai dilihat dalam FishDex anda.';

  @override
  String get revealNewSpecies => 'Spesies baharu!';

  @override
  String revealCollectedTimes(int count) {
    return 'Dikumpul ×$count';
  }

  @override
  String get revealTapToFlip => 'Ketik kad';

  @override
  String get done => 'Selesai';

  @override
  String get pressBackAgainToExit => 'Tekan kembali sekali lagi untuk keluar';

  @override
  String get journalFilterCatches => 'Tangkapan';

  @override
  String get journalFilterSightings => 'Dilihat';

  @override
  String get journalEmpty => 'Garis masa anda masih kosong. Imbas ikan untuk merekod tangkapan pertama.';

  @override
  String get journalEmptyFiltered => 'Belum ada apa-apa di sini.';

  @override
  String get typeCaught => 'Ditangkap';

  @override
  String get typeSeen => 'Dilihat';

  @override
  String get unidentifiedFish => 'Ikan belum dikenal pasti';

  @override
  String get dayPartDawn => 'Subuh';

  @override
  String get dayPartMorning => 'Pagi';

  @override
  String get dayPartAfternoon => 'Tengah hari';

  @override
  String get dayPartEvening => 'Petang';

  @override
  String get dayPartNight => 'Malam';

  @override
  String get catchDetails => 'Butiran tangkapan';

  @override
  String get sightingDetails => 'Butiran penampakan';

  @override
  String get entryTypeQuestion => 'Anda tangkap atau sekadar nampak?';

  @override
  String get fieldWhen => 'Bila';

  @override
  String get fieldTimeOfDay => 'Waktu';

  @override
  String get fieldPlace => 'Lokasi';

  @override
  String get fieldSightedAt => 'Dilihat di';

  @override
  String get fieldPlaceHint => 'cth. Tasik Kenyir, Jeti Pulau Tuba';

  @override
  String get fieldWeight => 'Berat';

  @override
  String get fieldWeightKg => 'Berat (kg)';

  @override
  String get fieldLength => 'Panjang';

  @override
  String get fieldLengthCm => 'Panjang (cm)';

  @override
  String get fieldMethod => 'Kaedah';

  @override
  String get fieldRod => 'Joran';

  @override
  String get fieldReel => 'Kekili';

  @override
  String get fieldLure => 'Gewang / umpan';

  @override
  String get fieldNotes => 'Catatan';

  @override
  String get gearTitle => 'Peralatan';

  @override
  String get methodCastingLure => 'Casting gewang';

  @override
  String get methodBait => 'Umpan';

  @override
  String get methodFly => 'Fly';

  @override
  String get methodJigging => 'Jigging';

  @override
  String get methodTrolling => 'Tunda';

  @override
  String get methodNet => 'Jaring';

  @override
  String get methodHandline => 'Tangan';

  @override
  String get methodOther => 'Lain-lain';

  @override
  String get useMyLocation => 'Pin lokasi semasa saya';

  @override
  String get locationPinned => 'Pin GPS disimpan · hanya anda boleh lihat';

  @override
  String get locationRemove => 'Buang pin';

  @override
  String get locationDenied => 'Kebenaran lokasi ditolak.';

  @override
  String get locationOff => 'Hidupkan lokasi untuk pin tempat ini.';

  @override
  String get locationFailed => 'Tidak dapat lokasi anda. Cuba lagi di kawasan terbuka.';

  @override
  String get invalidNumber => 'Masukkan nombor';

  @override
  String get edit => 'Sunting';

  @override
  String get save => 'Simpan';

  @override
  String get saved => 'Disimpan';

  @override
  String get addDetails => 'Tambah butiran';

  @override
  String get noDetailsYet => 'Belum ada butiran. Tambah lokasi, waktu dan peralatan yang digunakan.';

  @override
  String get scanTypeCaught => 'Saya tangkap';

  @override
  String get scanTypeSeen => 'Saya nampak';

  @override
  String get photoNotAvailable => 'Tiada gambar untuk rekod ini';

  @override
  String get shareTitle => 'Kongsi';

  @override
  String get shareButton => 'Kongsi ke Instagram & lain-lain';

  @override
  String get shareStory => 'Story';

  @override
  String get sharePost => 'Post';

  @override
  String get shareStyleCard => 'Kad';

  @override
  String get shareStylePhoto => 'Gambar';

  @override
  String get shareNewSpecies => 'SPESIES BARU!';

  @override
  String get shareCollected => 'DIKUMPUL';

  @override
  String get shareFooter => 'Direkod dengan FishDex';

  @override
  String shareCaption(String name) {
    return '$name saya di FishDex 🎣 #FishDex #MancingMalaysia';
  }

  @override
  String get sharePlaceHidden => 'Lokasi port anda disembunyikan. Tekan Lokasi untuk tunjuk.';

  @override
  String get shareFailed => 'Gagal hasilkan gambar. Cuba lagi.';

  @override
  String get share => 'Kongsi';

  @override
  String dexCollectedOf(int collected, int total) {
    return '$collected / $total dikumpul';
  }

  @override
  String dexProgressDetail(int seen, int missing) {
    return '$seen dilihat · $missing belum dijumpai';
  }

  @override
  String get dexFilterCollected => 'Dikumpul';

  @override
  String get dexFilterSeen => 'Dilihat';

  @override
  String get dexFilterMissing => 'Belum jumpa';

  @override
  String get dexNew => 'BARU';

  @override
  String get dexEmptyFilter => 'Belum ada kad di sini.';

  @override
  String dexUnseenHint(String number, String family) {
    return 'Kad #$number masih misteri. Ia ikan daripada famili $family. Teruskan memancing!';
  }

  @override
  String dexUnseenHintNoFamily(String number) {
    return 'Kad #$number masih misteri. Teruskan memancing!';
  }

  @override
  String get dexSeenHint => 'Anda pernah jumpa ikan ini tetapi melepaskannya. Tangkap seekor dan pilih Kumpul untuk dapatkan kad.';

  @override
  String get dexPersonalBest => 'Rekod peribadi';

  @override
  String get dexHeaviest => 'Paling berat';

  @override
  String get dexLongest => 'Paling panjang';

  @override
  String get dexTimesCollected => 'Dikumpul';

  @override
  String get dexTimesReleased => 'Dilepaskan';

  @override
  String get dexTimesTotal => 'Pertemuan';

  @override
  String get dexFirstCollected => 'Pertama dikumpul';

  @override
  String get dexFirstSeen => 'Pertama dilihat';

  @override
  String get dexYourCatches => 'Tangkapan anda';

  @override
  String get dexViewInCatalogue => 'Info spesies';

  @override
  String get dexFavorite => 'Kegemaran';

  @override
  String get dexUnfavorite => 'Buang kegemaran';

  @override
  String get dexTiltHint => 'Seret kad untuk condongkannya';

  @override
  String get dexNoBestYet => 'Tambah berat atau panjang dalam jurnal untuk menjejak rekod peribadi.';

  @override
  String get planFree => 'Percuma';

  @override
  String get planPremium => 'Premium';

  @override
  String get premiumTitle => 'FishDex Premium';

  @override
  String get premiumMonthly => 'Pelan bulanan';

  @override
  String get premiumYearly => 'Pelan tahunan';

  @override
  String premiumRenews(String date) {
    return 'Diperbaharui pada $date';
  }

  @override
  String premiumEnds(String date) {
    return 'Tamat pada $date';
  }

  @override
  String get premiumFromWeb => 'Dilanggan di laman web FishDex. Urus di sana.';

  @override
  String get premiumFromPlay => 'Dilanggan melalui Google Play. Urus di Play Store.';

  @override
  String get premiumGranted => 'Premium untuk penguji beta';

  @override
  String get premiumPaymentProblem => 'Bayaran terakhir anda tidak berjaya. Sila kemas kini kaedah pembayaran di tempat anda melanggan.';

  @override
  String scansLeftToday(int remaining, int limit) {
    return '$remaining daripada $limit imbasan lagi hari ini';
  }

  @override
  String get goPremiumTitle => 'Dapatkan FishDex Premium';

  @override
  String get goPremiumBody => 'Lebih banyak imbasan ikan setiap hari. Membuka laman web FishDex.';

  @override
  String get premiumOpenWeb => 'Tekan untuk urus di laman web FishDex.';

  @override
  String get linkOpenFailed => 'Tidak dapat membuka pelayar.';
}
