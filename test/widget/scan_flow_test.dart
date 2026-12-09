import 'package:fishdex/core/api/api_exception.dart';
import 'package:fishdex/features/scan/data/pending_scan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

Future<void> openScanTab(
  WidgetTester tester, {
  required FakeScanRepository scans,
  PendingScanStore? pending,
  FakePhotoSource? photos,
}) async {
  await pumpApp(
    tester,
    auth: FakeAuthRepository(restored: fixtureUser(consented: true)),
    scans: scans,
    pending: pending,
    photos: photos,
  );
  await tester.tap(find.text('Scan'));
  await tester.pumpAndSettle();
}

Future<void> takePhoto(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('scan.camera')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('high confidence: confirm → collect → card reveal', (tester) async {
    final scans = FakeScanRepository()..scanAfterPoll = 'scan_high';
    await openScanTab(tester, scans: scans);
    await takePhoto(tester);

    expect(find.text('Is this your fish?'), findsOneWidget);
    expect(find.byKey(const Key('result.guessCard')), findsOneWidget);
    expect(find.text('Strong match'), findsOneWidget);

    await tester.tap(find.byKey(const Key('result.yes')));
    await tester.pumpAndSettle();
    expect(scans.confirmations.single, {'choice': 'species', 'species_id': '01M8E7HJNQ2HTESF9CGYR0PPPG'});

    await tester.tap(find.byKey(const Key('decide.collect')));
    await tester.pumpAndSettle();
    expect(scans.decisions, ['collect']);
    expect(find.byKey(const Key('reveal.new')), findsOneWidget);
    expect(find.text('Giant snakehead'), findsWidgets);

    await tester.tap(find.byKey(const Key('reveal.done')));
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('"No, it\'s something else" shows every candidate plus search and not sure', (tester) async {
    await openScanTab(tester, scans: FakeScanRepository()..scanAfterPoll = 'scan_high');
    await takePhoto(tester);

    await tester.tap(find.byKey(const Key('result.no')));
    await tester.pumpAndSettle();

    expect(find.text('Which one is it?'), findsOneWidget);
    expect(find.text('Striped snakehead'), findsOneWidget);
    expect(find.byKey(const Key('result.search')), findsOneWidget);
    expect(find.byKey(const Key('result.unsure')), findsOneWidget);
  });

  testWidgets('medium band: picking a candidate goes to the collect/release choice; release returns to scanner', (tester) async {
    final scans = FakeScanRepository()..scanAfterPoll = 'scan_medium';
    await openScanTab(tester, scans: scans);
    await takePhoto(tester);

    expect(find.text('Which one is it?'), findsOneWidget);
    await tester.tap(find.textContaining('Hampala barb').first);
    await tester.pumpAndSettle();
    expect(scans.confirmations.single['choice'], 'species');

    await tester.tap(find.byKey(const Key('decide.release')));
    await tester.pumpAndSettle();
    expect(scans.decisions, ['release']);
    expect(find.byKey(const Key('scan.camera')), findsOneWidget);
  });

  testWidgets('not sure → saved to journal, cannot be collected', (tester) async {
    final scans = FakeScanRepository()..scanAfterPoll = 'scan_not_in_catalogue';
    await openScanTab(tester, scans: scans);
    await takePhoto(tester);

    expect(find.byKey(const Key('result.notInCatalogue')), findsOneWidget);
    await tester.tap(find.byKey(const Key('result.unsure')));
    await tester.pumpAndSettle();

    expect(scans.confirmations.single, {'choice': 'unsure'});
    expect(find.byKey(const Key('decide.notEligible')), findsOneWidget);
    expect(find.byKey(const Key('decide.collect')), findsNothing);
  });

  testWidgets('no fish in photo', (tester) async {
    await openScanTab(tester, scans: FakeScanRepository()..scanAfterPoll = 'scan_no_fish');
    await takePhoto(tester);
    expect(find.byKey(const Key('result.noFish')), findsOneWidget);
  });

  testWidgets('AI free limit reached: tells the user when the result will be ready', (tester) async {
    await openScanTab(tester, scans: FakeScanRepository()..scanAfterPoll = 'scan_waiting_capacity');
    await takePhoto(tester);
    expect(find.byKey(const Key('result.waiting')), findsOneWidget);
    expect(find.textContaining('free limit'), findsOneWidget);
  });

  testWidgets('offline: photo is kept, then uploads with the same idempotency key', (tester) async {
    final scans = FakeScanRepository()..uploadError = ApiException(status: 0, code: 'network_error', message: 'offline');
    final pending = MemoryPendingScanStore();
    await openScanTab(tester, scans: scans, pending: pending);
    await takePhoto(tester);

    expect(find.text('No connection. Your photo is saved and will upload later.'), findsOneWidget);
    expect(find.byKey(const Key('scan.pending')), findsOneWidget);
    expect(pending.items, hasLength(1));
    final key = pending.items.single.idempotencyKey;

    scans.uploadError = null; // back online
    await tester.ensureVisible(find.byKey(const Key('scan.syncPending')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('scan.syncPending')));
    await tester.pumpAndSettle();

    expect(pending.items, isEmpty);
    expect(scans.uploads, [key, key]);
    expect(find.byKey(const Key('scan.pending')), findsNothing);
  });

  testWidgets('daily quota used: photo kept and reset time shown', (tester) async {
    final scans = FakeScanRepository()..uploadError = ApiException.fromProblem(429, fixture('error_scan_quota'));
    final pending = MemoryPendingScanStore();
    await openScanTab(tester, scans: scans, pending: pending);
    await takePhoto(tester);

    expect(find.textContaining("You've used today's scans"), findsOneWidget);
    expect(pending.items, hasLength(1));
  });

  testWidgets('rejected photo is discarded with the server message', (tester) async {
    final scans = FakeScanRepository()
      ..uploadError = ApiException(status: 422, code: 'image_rejected', message: 'Image is too small to identify a fish.');
    final pending = MemoryPendingScanStore();
    await openScanTab(tester, scans: scans, pending: pending);
    await takePhoto(tester);

    expect(find.text('Image is too small to identify a fish.'), findsOneWidget);
    expect(pending.items, isEmpty);
  });

  testWidgets('cancelling the camera does nothing', (tester) async {
    final scans = FakeScanRepository();
    await openScanTab(tester, scans: scans, photos: FakePhotoSource()..cancel = true);
    await takePhoto(tester);
    expect(scans.uploads, isEmpty);
    expect(find.byKey(const Key('scan.camera')), findsOneWidget);
  });

  testWidgets('"I saw it" uploads the photo as a sighting', (tester) async {
    final scans = FakeScanRepository();
    await openScanTab(tester, scans: scans);
    await tester.tap(find.text('I saw it'));
    await tester.pumpAndSettle();
    await takePhoto(tester);
    expect(scans.uploadTypes, ['observation']);
  });

  testWidgets('after deciding, "Add details" opens the journal form', (tester) async {
    await openScanTab(tester, scans: FakeScanRepository()..scanAfterPoll = 'scan_high');
    await takePhoto(tester);
    await tester.tap(find.byKey(const Key('result.yes')));
    await tester.pumpAndSettle();

    final add = find.byKey(const Key('decide.addDetails'));
    await tester.ensureVisible(add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit.type')), findsOneWidget);
  });
}
