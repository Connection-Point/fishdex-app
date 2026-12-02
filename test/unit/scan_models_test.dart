import 'dart:io';

import 'package:fishdex/core/api/api_exception.dart';
import 'package:fishdex/features/catalogue/data/species.dart';
import 'package:fishdex/features/scan/data/pending_scan.dart';
import 'package:fishdex/features/scan/data/scan_models.dart';
import 'package:fishdex/features/scan/presentation/scan_keys.dart';
import 'package:fishdex/features/scan/scan_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

ScanResult scan(String name) => ScanResult.fromJson(fixture(name)['data'] as Map<String, dynamic>);

/// Parses real backend scan responses (captured in inline/serverless mode).
void main() {
  test('upload response is queued and tells the app when to poll', () {
    final s = scan('scan_accepted');
    expect(s.id, hasLength(26));
    expect(s.status, ScanStatus.queued);
    expect(s.status.isActive, isTrue);
    expect(s.pollAfterMs, 1500);
    expect(s.photo?.url, isNotEmpty);
  });

  test('high band preselects one species with backend rarity', () {
    final s = scan('scan_high');
    expect(s.status, ScanStatus.completed);
    expect(s.outcome, ScanOutcome.identified);
    expect(s.band, ConfidenceBand.high);
    expect(s.preselected!.species.scientificName, 'Channa micropeltes');
    expect(s.preselected!.species.names.primary('ms'), 'Toman');
    expect(s.preselected!.species.rarity!.code, 'rare');
    expect(s.candidates, hasLength(2));
  });

  test('medium band has candidates but no preselection', () {
    final s = scan('scan_medium');
    expect(s.band, ConfidenceBand.medium);
    expect(s.preselected, isNull);
    expect(s.candidates.map((c) => c.species.scientificName), contains('Hampala macrolepidota'));
  });

  test('no fish, not in catalogue and waiting capacity outcomes', () {
    expect(scan('scan_no_fish').outcome, ScanOutcome.noFish);
    expect(scan('scan_not_in_catalogue').outcome, ScanOutcome.notInCatalogue);
    expect(scan('scan_not_in_catalogue').candidates, isEmpty);

    final waiting = scan('scan_waiting_capacity');
    expect(waiting.status, ScanStatus.waitingCapacity);
    expect(waiting.status.isActive, isFalse, reason: 'stop polling; result comes after the AI quota resets');
    expect(waiting.expectedAfter, isNotNull);
  });

  test('confirmation and decisions', () {
    final c = ConfirmationResult.fromJson(fixture('confirmation')['data'] as Map<String, dynamic>);
    expect(c.collectEligible, isTrue);
    expect(c.encounter.identificationSource, 'ai_confirmed');
    expect(c.encounter.decision, 'undecided');
    expect(c.encounter.species!.names.en, 'Giant snakehead');
    expect(c.encounter.photo, isNotNull);

    final unsure = ConfirmationResult.fromJson(fixture('confirmation_unsure')['data'] as Map<String, dynamic>);
    expect(unsure.collectEligible, isFalse);
    expect(unsure.encounter.status, 'unidentified');

    final collect = DecisionResult.fromJson(fixture('decision_collect')['data'] as Map<String, dynamic>);
    expect(collect.isNewSpecies, isTrue);
    expect(collect.collectionState, UserSpeciesState.collected);
    expect(collect.reveal!.rarity!.code, 'rare');
    expect(collect.reveal!.card!.set, 'MY-S1');

    final release = DecisionResult.fromJson(fixture('decision_release')['data'] as Map<String, dynamic>);
    expect(release.reveal, isNull);
    expect(release.encounter.decision, 'release');
  });

  test('recent scans list parses', () {
    final list = (fixture('scans_list')['data'] as List).cast<Map<String, dynamic>>().map(ScanResult.fromJson).toList();
    expect(list, isNotEmpty);
  });

  test('quota and kill-switch problems keep the photo for later; bad photos do not', () {
    final quota = ApiException.fromProblem(429, fixture('error_scan_quota'));
    expect(quota.code, 'scan_quota_exceeded');
    expect((quota.extra['quota'] as Map)['resets_at'], isNotNull);
    expect(isRetryable(quota), isTrue);

    expect(isRetryable(ApiException.fromProblem(503, fixture('error_kill_switch'))), isTrue);
    expect(isRetryable(ApiException(status: 0, code: 'network_error', message: '')), isTrue);
    expect(isRetryable(ApiException(status: 422, code: 'image_rejected', message: '')), isFalse);
  });

  test('idempotency keys are stable per action and differ between actions', () {
    final keys = IdempotencyKeys();
    expect(keys.forAction('decide:collect'), keys.forAction('decide:collect'));
    expect(keys.forAction('decide:collect'), isNot(keys.forAction('decide:release')));
  });

  test('file queue survives restarts and deletes the photo once uploaded', () async {
    final dir = await Directory.systemTemp.createTemp('fishdex_queue');
    addTearDown(() => dir.delete(recursive: true));
    final photo = await File('${dir.path}/p.jpg').writeAsBytes([1, 2, 3]);

    final store = FilePendingScanStore(directory: () async => dir);
    final p = PendingScan(clientUuid: 'c1', idempotencyKey: 'k1', photoPath: photo.path, capturedAt: DateTime.utc(2026, 11, 27, 8));
    await store.put(p);
    await store.put(p.failed('network_error'));

    final reloaded = await FilePendingScanStore(directory: () async => dir).all();
    expect(reloaded, hasLength(1));
    expect(reloaded.single.idempotencyKey, 'k1', reason: 'same key on every retry');
    expect(reloaded.single.attempts, 1);
    expect(reloaded.single.lastErrorCode, 'network_error');

    await store.remove('c1');
    expect(await store.all(), isEmpty);
    expect(await photo.exists(), isFalse);
  });
}
