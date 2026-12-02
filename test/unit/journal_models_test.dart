import 'package:fishdex/features/journal/data/journal_models.dart';
import 'package:fishdex/features/journal/presentation/journal_format.dart';
import 'package:fishdex/features/scan/data/pending_scan.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  test('timeline entries parse catches and sightings', () {
    final items = (fixture('encounter_list')['data'] as List).cast<Map<String, dynamic>>().map(JournalEntry.fromJson).toList();

    final caught = items[0];
    expect(caught.isCatch, isTrue);
    expect(caught.dayPart, DayPart.evening);
    expect(caught.weightKg, 4.25);
    expect(caught.lengthCm, 71);
    expect(caught.locationName, 'Tasik Kenyir');
    expect(caught.species?.names.en, 'Giant snakehead');
    expect(caught.photo, isNull); // "photo": [] when there is none
    expect(caught.detailed, isFalse);

    final seen = items[1];
    expect(seen.isCatch, isFalse);
    expect(seen.dayPart, DayPart.morning);
    expect(seen.locationName, 'Jeti Pulau Tuba');
    expect(seen.weightKg, isNull);
  });

  test('detail includes gear and notes', () {
    final e = JournalEntry.fromJson(fixture('encounter_detail')['data'] as Map<String, dynamic>);
    expect(e.detailed, isTrue);
    expect(e.gear.rod, 'Zodias');
    expect(e.gear.reel, 'Tatula');
    expect(e.gear.lure, 'Toman Crank 7cm');
    expect(e.notes, 'Hit at the weed edge');
    expect(e.pin, isNull);
    expect(e.hasDetails, isTrue);
  });

  test('photos parse from the scan encounter shape', () {
    final json = (fixture('decision_release')['data'] as Map)['encounter'] as Map<String, dynamic>;
    final e = JournalEntry.fromJson(json);
    expect(e.photo?.thumb?.url, contains('thumb.webp'));
    expect(e.photo?.best?.url, contains('card.webp'));
    expect(e.photos, hasLength(1));
  });

  test('gear suggestions', () {
    final g = GearSuggestions.fromJson(fixture('encounter_gear')['data'] as Map<String, dynamic>);
    expect(g.rod, ['Zodias']);
    expect(g.lure, ['Toman Crank 7cm']);
  });

  test('queued scans remember catch vs sighting', () {
    final scan = PendingScan(
      clientUuid: 'c',
      idempotencyKey: 'k',
      photoPath: '/x.jpg',
      capturedAt: DateTime.utc(2026, 12, 1),
      encounterType: 'observation',
    );
    expect(PendingScan.fromJson(scan.toJson()).encounterType, 'observation');
    expect(PendingScan.fromJson(scan.toJson()..remove('encounter_type')).encounterType, 'catch'); // older queue files
    expect(scan.failed('offline').encounterType, 'observation');
  });

  test('numbers drop trailing zeros', () {
    expect(trimNumber(4.25), '4.25');
    expect(trimNumber(4.0), '4');
    expect(trimNumber(71), '71');
    expect(trimNumber(0.5), '0.5');
  });
}
