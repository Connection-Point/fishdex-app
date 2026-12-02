import 'package:material_ui/material_ui.dart';

import '../catalogue/data/species.dart';
import '../journal/data/journal_models.dart';

/// Instagram Story (9:16) or feed post (4:5). Sizes are logical pixels; exported at 3× (1080 wide).
enum ShareFormat {
  story(Size(360, 640)),
  post(Size(360, 450));

  const ShareFormat(this.size);
  final Size size;

  static const exportScale = 3.0;
}

/// What the picture is built around.
enum ShareStyle {
  /// The collectible card.
  card,

  /// The angler's own photo.
  photo,
}

/// Which details to print on the picture. Place is off by default: anglers guard their spots.
class ShareOptions {
  const ShareOptions({this.showPlace = false, this.showSize = true, this.showGear = true, this.showDate = true});

  final bool showPlace;
  final bool showSize;
  final bool showGear;
  final bool showDate;

  ShareOptions copyWith({bool? showPlace, bool? showSize, bool? showGear, bool? showDate}) => ShareOptions(
    showPlace: showPlace ?? this.showPlace,
    showSize: showSize ?? this.showSize,
    showGear: showGear ?? this.showGear,
    showDate: showDate ?? this.showDate,
  );
}

/// Everything a share picture can show. Built from a card reveal or a journal entry.
class ShareContent {
  const ShareContent({
    required this.scientificName,
    required this.primaryName,
    this.secondaryName,
    this.rarity,
    this.card,
    this.cardArtUrl,
    this.photoUrl,
    this.isCatch = true,
    this.collected = false,
    this.isNewSpecies = false,
    this.caughtAt,
    this.dayPart,
    this.place,
    this.weightKg,
    this.lengthCm,
    this.lure,
  });

  final String scientificName;
  final String primaryName;
  final String? secondaryName;
  final Rarity? rarity;
  final CardInfo? card;
  final String? cardArtUrl;

  /// The angler's own photo (biggest rendition).
  final String? photoUrl;
  final bool isCatch;

  /// The card is in the angler's FishDex, so the card style is allowed.
  final bool collected;
  final bool isNewSpecies;
  final DateTime? caughtAt;
  final DayPart? dayPart;
  final String? place;
  final double? weightKg;
  final double? lengthCm;
  final String? lure;

  List<ShareStyle> get styles => [if (collected) ShareStyle.card, if (photoUrl != null || !collected) ShareStyle.photo];

  bool get hasPlace => place != null;
  bool get hasSize => weightKg != null || lengthCm != null;
  bool get hasGear => lure != null;

  factory ShareContent.fromEntry(JournalEntry e, {required String locale}) {
    final s = e.species;
    return ShareContent(
      scientificName: s?.scientificName ?? '',
      primaryName: s?.names.primary(locale) ?? '',
      secondaryName: s?.names.secondary(locale),
      rarity: s?.rarity,
      card: s?.card,
      cardArtUrl: s?.card?.artUrl ?? s?.thumbnailUrl,
      photoUrl: (e.photos.isNotEmpty ? e.photos.first : e.photo)?.best?.url,
      isCatch: e.isCatch,
      collected: e.decision == 'collect' && s != null,
      caughtAt: e.caughtAt,
      dayPart: e.dayPart,
      place: e.locationName,
      weightKg: e.isCatch ? e.weightKg : null,
      lengthCm: e.isCatch ? e.lengthCm : null,
      lure: e.isCatch ? e.gear.lure : null,
    );
  }
}
