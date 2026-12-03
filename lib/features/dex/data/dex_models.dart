import '../../../core/api/json.dart';
import '../../catalogue/data/species.dart';
import '../../journal/data/journal_models.dart';

/// The angler's record for one species: how often, how big, since when.
class CollectionSummary {
  const CollectionSummary({
    required this.state,
    this.encounterCount = 0,
    this.collectedCount = 0,
    this.releasedCount = 0,
    this.firstSeenAt,
    this.firstCollectedAt,
    this.bestLengthCm,
    this.bestWeightKg,
    this.isFavorite = false,
    this.rarityAtCollection,
    this.cover,
  });

  final UserSpeciesState state;
  final int encounterCount;
  final int collectedCount;
  final int releasedCount;
  final DateTime? firstSeenAt;
  final DateTime? firstCollectedAt;
  final double? bestLengthCm;
  final double? bestWeightKg;
  final bool isFavorite;
  final Rarity? rarityAtCollection;
  final EntryPhoto? cover;

  static CollectionSummary? fromJson(Json? j) => j == null
      ? null
      : CollectionSummary(
          state: UserSpeciesState.parse(j.strOrNull('state')),
          encounterCount: j.integer('encounter_count'),
          collectedCount: j.integer('collected_count'),
          releasedCount: j.integer('released_count'),
          firstSeenAt: j.date('first_seen_at'),
          firstCollectedAt: j.date('first_collected_at'),
          bestLengthCm: j.dbl('best_length_cm'),
          bestWeightKg: j.dbl('best_weight_kg'),
          isFavorite: j['is_favorite'] == true,
          rarityAtCollection: Rarity.fromJson(j.obj('rarity_at_collection')),
          cover: EntryPhoto.fromJson(j.obj('cover')),
        );

  CollectionSummary withFavorite(bool v) => CollectionSummary(
    state: state,
    encounterCount: encounterCount,
    collectedCount: collectedCount,
    releasedCount: releasedCount,
    firstSeenAt: firstSeenAt,
    firstCollectedAt: firstCollectedAt,
    bestLengthCm: bestLengthCm,
    bestWeightKg: bestWeightKg,
    isFavorite: v,
    rarityAtCollection: rarityAtCollection,
    cover: cover,
  );
}

/// One slot in the binder. Unseen slots carry only the number, rarity frame and family.
class DexItem {
  const DexItem({required this.card, required this.state, required this.speciesId, this.rarity, this.family, this.species, this.summary});

  final CardInfo card;
  final UserSpeciesState state;
  final String speciesId;
  final Rarity? rarity;
  final String? family;

  /// Null while unseen.
  final SpeciesSummary? species;
  final CollectionSummary? summary;

  bool get collected => state == UserSpeciesState.collected;
  bool get seen => state == UserSpeciesState.seen;
  bool get unseen => state == UserSpeciesState.unseen;

  /// Card art first, then the species reference photo.
  String? get artUrl => card.artUrl ?? species?.card?.artUrl ?? species?.thumbnailUrl;

  factory DexItem.fromJson(Json j) {
    final s = j.obj('species') ?? const {};
    final known = s.containsKey('names');
    return DexItem(
      card: CardInfo.fromJson(j.obj('card'))!,
      state: UserSpeciesState.parse(j.strOrNull('state')),
      speciesId: s.str('id'),
      rarity: Rarity.fromJson(j.obj('rarity')),
      family: s.strOrNull('family'),
      species: known ? SpeciesSummary.fromJson(s) : null,
      summary: CollectionSummary.fromJson(j.obj('collection')),
    );
  }
}

class DexPage {
  const DexPage({
    required this.items,
    required this.setName,
    required this.setCode,
    required this.total,
    required this.collected,
    required this.seen,
  });

  final List<DexItem> items;
  final String setName;
  final String setCode;
  final int total;
  final int collected;
  final int seen;

  factory DexPage.fromJson(Json body) {
    final meta = body.obj('meta') ?? const {};
    final set = meta.obj('set') ?? const {};
    return DexPage(
      items: body.objList('data').map(DexItem.fromJson).toList(),
      setName: set.str('name'),
      setCode: set.str('code'),
      total: meta.integer('total'),
      collected: meta.integer('collected'),
      seen: meta.integer('seen'),
    );
  }
}

/// A card opened from the binder, with every confirmed encounter of that species.
class DexCardDetail {
  const DexCardDetail({required this.species, required this.summary, this.card, this.encounters = const []});

  final SpeciesSummary species;
  final CardInfo? card;
  final CollectionSummary summary;
  final List<JournalEntry> encounters;

  String? get artUrl => card?.artUrl ?? species.card?.artUrl ?? species.thumbnailUrl;

  factory DexCardDetail.fromJson(Json j) => DexCardDetail(
    species: SpeciesSummary.fromJson(j.obj('species')!),
    card: CardInfo.fromJson(j.obj('card')),
    summary: CollectionSummary.fromJson(j.obj('collection'))!,
    encounters: j.objList('encounters').map(JournalEntry.fromJson).toList(),
  );
}
