import '../../../core/api/json.dart';
import '../../catalogue/data/species.dart';
import '../../scan/data/scan_models.dart' show SignedUrl;

/// Rough time of day for an entry. The server fills it from the catch time; the angler can change it.
enum DayPart {
  dawn,
  morning,
  afternoon,
  evening,
  night;

  static DayPart? parse(String? v) => DayPart.values.where((d) => d.name == v).firstOrNull;
}

/// Catch-only: how the fish was caught (server enum, minus `observation`).
const catchMethods = ['casting_lure', 'bait', 'fly', 'jigging', 'trolling', 'net', 'handline', 'other'];

class Gear {
  const Gear({this.rod, this.reel, this.lure});
  final String? rod;
  final String? reel;
  final String? lure;

  bool get isEmpty => rod == null && reel == null && lure == null;

  factory Gear.fromJson(Json? j) => Gear(rod: j?.strOrNull('rod'), reel: j?.strOrNull('reel'), lure: j?.strOrNull('lure'));
}

/// Private GPS pin (owner only).
class GeoPin {
  const GeoPin(this.lat, this.lng, [this.accuracyM]);
  final double lat;
  final double lng;
  final double? accuracyM;

  static GeoPin? fromJson(Json? j) {
    final lat = j?.dbl('lat');
    final lng = j?.dbl('lng');
    return lat == null || lng == null ? null : GeoPin(lat, lng, j!.dbl('accuracy_m'));
  }
}

class EntryPhoto {
  const EntryPhoto({this.thumb, this.card});
  final SignedUrl? thumb;
  final SignedUrl? card;

  /// Biggest available version.
  SignedUrl? get best => card ?? thumb;

  static EntryPhoto? fromJson(Json? j) {
    if (j == null) return null;
    final p = EntryPhoto(thumb: SignedUrl.fromJson(j.obj('thumb')), card: SignedUrl.fromJson(j.obj('card')));
    return p.best == null ? null : p;
  }
}

/// One journal entry: a fish caught or a fish seen.
class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.status,
    required this.encounterType,
    required this.decision,
    required this.identificationSource,
    this.species,
    this.caughtAt,
    this.dayPart,
    this.locationName,
    this.lengthCm,
    this.weightKg,
    this.method,
    this.photo,
    this.detailed = false,
    this.gear = const Gear(),
    this.notes,
    this.pin,
    this.photos = const [],
  });

  final String id;
  final String status;

  /// `catch` or `observation`.
  final String encounterType;
  final String decision;
  final String identificationSource;
  final SpeciesSummary? species;
  final DateTime? caughtAt;
  final DayPart? dayPart;
  final String? locationName;
  final double? lengthCm;
  final double? weightKg;
  final String? method;
  final EntryPhoto? photo;

  /// True when loaded from the detail endpoint (gear, notes, pin, photos present).
  final bool detailed;
  final Gear gear;
  final String? notes;
  final GeoPin? pin;
  final List<EntryPhoto> photos;

  bool get isCatch => encounterType != 'observation';

  /// Something besides the fish itself has been logged.
  bool get hasDetails =>
      locationName != null ||
      weightKg != null ||
      lengthCm != null ||
      (method != null && method != 'observation') ||
      !gear.isEmpty ||
      notes != null ||
      pin != null;

  factory JournalEntry.fromJson(Json j) {
    final species = j.obj('species');
    return JournalEntry(
      id: j.str('id'),
      status: j.str('status'),
      encounterType: j.str('encounter_type', 'catch'),
      decision: j.str('decision', 'undecided'),
      identificationSource: j.str('identification_source'),
      species: species == null ? null : SpeciesSummary.fromJson(species),
      caughtAt: j.date('caught_at'),
      dayPart: DayPart.parse(j.strOrNull('time_of_day')),
      locationName: j.strOrNull('location_name'),
      lengthCm: j.dbl('length_cm'),
      weightKg: j.dbl('weight_kg'),
      method: j.strOrNull('method'),
      photo: EntryPhoto.fromJson(j.obj('photo')),
      detailed: j.containsKey('gear'),
      gear: Gear.fromJson(j.obj('gear')),
      notes: j.strOrNull('notes'),
      pin: GeoPin.fromJson(j.obj('location')),
      photos: j.objList('photos').map(EntryPhoto.fromJson).whereType<EntryPhoto>().toList(),
    );
  }
}

/// The angler's own past rods/reels/lures, most used first.
class GearSuggestions {
  const GearSuggestions({this.rod = const [], this.reel = const [], this.lure = const []});
  final List<String> rod;
  final List<String> reel;
  final List<String> lure;

  factory GearSuggestions.fromJson(Json j) => GearSuggestions(rod: j.strList('rod'), reel: j.strList('reel'), lure: j.strList('lure'));
}

/// Journal list filter.
enum JournalFilter {
  all(null),
  catches('catch'),
  sightings('observation');

  const JournalFilter(this.apiType);
  final String? apiType;
}
