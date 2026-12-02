import '../../../core/api/json.dart';
import '../../catalogue/data/species.dart';

/// Server-side scan lifecycle (doc 07 §5).
enum ScanStatus {
  queued,
  waitingCapacity,
  processing,
  completed,
  failed,
  timedOut,
  rejected,
  unknown;

  static ScanStatus parse(String? v) => switch (v) {
    'queued' => queued,
    'waiting_capacity' => waitingCapacity,
    'processing' => processing,
    'completed' => completed,
    'failed' => failed,
    'timed_out' => timedOut,
    'rejected' => rejected,
    _ => unknown,
  };

  /// Still moving: keep polling.
  bool get isActive => this == queued || this == processing;
}

/// What the AI concluded once a scan completed.
enum ScanOutcome {
  identified,
  notInCatalogue,
  noFish,
  unknown;

  static ScanOutcome? parse(String? v) => switch (v) {
    null => null,
    'identified' => identified,
    'not_in_catalogue' => notInCatalogue,
    'no_fish' => noFish,
    _ => unknown,
  };
}

/// Backend composite confidence band; the AI's own number is never shown raw.
enum ConfidenceBand {
  high,
  medium,
  low;

  static ConfidenceBand? parse(String? v) => switch (v) {
    'high' => high,
    'medium' => medium,
    'low' => low,
    _ => null,
  };
}

class SignedUrl {
  const SignedUrl(this.url, this.expiresAt);
  final String url;
  final DateTime? expiresAt;

  static SignedUrl? fromJson(Json? j) => j == null || j.strOrNull('url') == null ? null : SignedUrl(j.str('url'), j.date('expires_at'));
}

class ScanCandidate {
  const ScanCandidate({required this.rank, required this.species, required this.confidence, required this.reasons, this.lookalikeHint});

  final int rank;
  final SpeciesSummary species;
  final double confidence;
  final List<String> reasons;
  final String? lookalikeHint;

  factory ScanCandidate.fromJson(Json j) => ScanCandidate(
    rank: j.integer('rank'),
    species: SpeciesSummary.fromJson(j.obj('species') ?? const {}),
    confidence: j.dbl('confidence') ?? 0,
    reasons: j.strList('reasons'),
    lookalikeHint: j.strOrNull('lookalike_hint'),
  );
}

class ScanResult {
  const ScanResult({
    required this.id,
    required this.status,
    required this.candidates,
    required this.flags,
    this.outcome,
    this.band,
    this.preselectedSpeciesId,
    this.expectedAfter,
    this.pollAfterMs,
    this.errorCode,
    this.encounterId,
    this.capturedAt,
    this.createdAt,
    this.thumb,
    this.photo,
  });

  final String id;
  final ScanStatus status;
  final ScanOutcome? outcome;
  final ConfidenceBand? band;
  final List<ScanCandidate> candidates;
  final String? preselectedSpeciesId;
  final List<String> flags;
  final DateTime? expectedAfter;
  final int? pollAfterMs;
  final String? errorCode;

  /// Set once the user has confirmed this scan.
  final String? encounterId;
  final DateTime? capturedAt;
  final DateTime? createdAt;
  final SignedUrl? thumb;
  final SignedUrl? photo;

  bool get isConfirmed => encounterId != null;

  /// The single species the backend is confident about (high band only).
  ScanCandidate? get preselected =>
      preselectedSpeciesId == null ? null : candidates.where((c) => c.species.id == preselectedSpeciesId).firstOrNull;

  factory ScanResult.fromJson(Json j) {
    final image = j.obj('image');
    return ScanResult(
      id: j.str('scan_id'),
      status: ScanStatus.parse(j.strOrNull('status')),
      outcome: ScanOutcome.parse(j.strOrNull('outcome')),
      band: ConfidenceBand.parse(j.strOrNull('confidence_band')),
      candidates: j.objList('candidates').map(ScanCandidate.fromJson).toList(),
      preselectedSpeciesId: j.strOrNull('preselected_species_id'),
      flags: j.strList('flags'),
      expectedAfter: j.date('expected_after'),
      pollAfterMs: j['poll_after_ms'] == null ? null : j.integer('poll_after_ms'),
      errorCode: j.strOrNull('error_code'),
      encounterId: j.strOrNull('encounter_id'),
      capturedAt: j.date('captured_at'),
      createdAt: j.date('created_at'),
      thumb: SignedUrl.fromJson(image?.obj('thumb')),
      photo: SignedUrl.fromJson(image?.obj('card')),
    );
  }
}

/// Shown when the species is protected in the user's country.
class ProtectionNotice {
  const ProtectionNotice(this.protection, this.message);
  final String protection;
  final String message;

  static ProtectionNotice? fromJson(Json? j) => j == null ? null : ProtectionNotice(j.str('protection'), j.str('message'));
}

/// A logged fish (journal entry). Only the fields the scan flow needs.
class Encounter {
  const Encounter({
    required this.id,
    required this.status,
    required this.decision,
    required this.collectEligible,
    required this.identificationSource,
    this.encounterType = 'catch',
    this.caughtAt,
    this.species,
    this.photo,
    this.legalNotice,
  });

  final String id;

  /// `catch` or `observation` (a fish only seen).
  final String encounterType;

  /// confirmed | unidentified | …
  final String status;

  /// undecided | collect | release
  final String decision;
  final bool collectEligible;
  final String identificationSource;
  final DateTime? caughtAt;
  final SpeciesSummary? species;
  final SignedUrl? photo;
  final ProtectionNotice? legalNotice;

  bool get isDecided => decision != 'undecided';

  factory Encounter.fromJson(Json j) {
    final species = j.obj('species');
    return Encounter(
      id: j.str('id'),
      status: j.str('status'),
      decision: j.str('decision', 'undecided'),
      collectEligible: j.boolean('collect_eligible'),
      identificationSource: j.str('identification_source'),
      encounterType: j.str('encounter_type', 'catch'),
      caughtAt: j.date('caught_at'),
      species: species == null ? null : SpeciesSummary.fromJson(species),
      photo: SignedUrl.fromJson(j.obj('photo')?.obj('card')) ?? SignedUrl.fromJson(j.obj('photo')?.obj('thumb')),
      legalNotice: ProtectionNotice.fromJson(j.obj('legal_notice')),
    );
  }
}

class ConfirmationResult {
  const ConfirmationResult({required this.encounter, required this.collectEligible, this.legalNotice});

  final Encounter encounter;
  final bool collectEligible;
  final ProtectionNotice? legalNotice;

  factory ConfirmationResult.fromJson(Json j) => ConfirmationResult(
    encounter: Encounter.fromJson(j.obj('encounter') ?? const {}),
    collectEligible: j.boolean('collect_eligible'),
    legalNotice: ProtectionNotice.fromJson(j.obj('legal_notice')),
  );
}

class CardReveal {
  const CardReveal({required this.rarity, this.card});
  final Rarity? rarity;
  final CardInfo? card;

  static CardReveal? fromJson(Json? j) =>
      j == null ? null : CardReveal(rarity: Rarity.fromJson(j.obj('rarity')), card: CardInfo.fromJson(j.obj('card')));
}

class DecisionResult {
  const DecisionResult({
    required this.encounter,
    required this.collectionState,
    required this.collectedCount,
    required this.isNewSpecies,
    required this.isPersonalBest,
    this.reveal,
  });

  final Encounter encounter;
  final UserSpeciesState collectionState;
  final int collectedCount;
  final bool isNewSpecies;
  final bool isPersonalBest;

  /// Present only when the fish was collected.
  final CardReveal? reveal;

  factory DecisionResult.fromJson(Json j) {
    final entry = j.obj('collection_entry') ?? const {};
    return DecisionResult(
      encounter: Encounter.fromJson(j.obj('encounter') ?? const {}),
      collectionState: UserSpeciesState.parse(entry.strOrNull('state')),
      collectedCount: entry.integer('collected_count'),
      isNewSpecies: j.boolean('is_new_species'),
      isPersonalBest: j.boolean('is_personal_best'),
      reveal: CardReveal.fromJson(j.obj('reveal')),
    );
  }
}

/// User's answer on the result screen.
sealed class ScanChoice {
  const ScanChoice();
  Map<String, dynamic> toJson();
}

class ChooseSpecies extends ScanChoice {
  const ChooseSpecies(this.speciesId);
  final String speciesId;
  @override
  Map<String, dynamic> toJson() => {'choice': 'species', 'species_id': speciesId};
}

class NotListed extends ScanChoice {
  const NotListed();
  @override
  Map<String, dynamic> toJson() => {'choice': 'not_listed'};
}

class Unsure extends ScanChoice {
  const Unsure();
  @override
  Map<String, dynamic> toJson() => {'choice': 'unsure'};
}
