import 'package:fishdex/features/journal/data/journal_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

const caughtId = '01M8T4KP3KHG2AZ2TMY6513T9C';
const seenId = '01M8T4KP5P37KCRHSTWPNR9JGT';

Future<void> openJournal(WidgetTester tester, {FakeJournalRepository? journal, FakeLocationSource? location}) async {
  await pumpApp(
    tester,
    auth: FakeAuthRepository(restored: fixtureUser(consented: true)),
    journal: journal,
    location: location,
  );
  await tester.tap(find.text('Journal'));
  await tester.pumpAndSettle();
}

Future<void> openEdit(WidgetTester tester, String id) async {
  await tester.tap(find.byKey(Key('journal.entry.$id')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('entry.edit')));
  await tester.pumpAndSettle();
}

Future<void> save(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('edit.saveTop')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('timeline groups entries by month and filters catches / sightings', (tester) async {
    final journal = FakeJournalRepository();
    await openJournal(tester, journal: journal);

    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('October 2026'), findsOneWidget);
    expect(find.byKey(const Key('journal.entry.$caughtId')), findsOneWidget);
    expect(find.byKey(const Key('journal.entry.$seenId')), findsOneWidget);
    expect(find.text('4.25 kg · 71 cm'), findsOneWidget);
    expect(find.text('Tasik Kenyir'), findsOneWidget);
    expect(find.text('Caught'), findsOneWidget);
    expect(find.text('Seen'), findsOneWidget);

    await tester.tap(find.byKey(const Key('journal.filter.sightings')));
    await tester.pumpAndSettle();
    expect(journal.listCalls.last, JournalFilter.sightings);
    expect(find.byKey(const Key('journal.entry.$caughtId')), findsNothing);
    expect(find.byKey(const Key('journal.entry.$seenId')), findsOneWidget);
  });

  testWidgets('empty journal points to the scanner', (tester) async {
    await openJournal(tester, journal: FakeJournalRepository(empty: true));
    expect(find.textContaining('Your timeline is empty'), findsOneWidget);
  });

  testWidgets('entry shows its catch details and gear', (tester) async {
    await openJournal(tester);
    await tester.tap(find.byKey(const Key('journal.entry.$caughtId')));
    await tester.pumpAndSettle();

    expect(find.text('Catch details'), findsOneWidget);
    expect(find.text('Evening'), findsOneWidget);
    expect(find.text('4.25 kg'), findsOneWidget);
    expect(find.text('71 cm'), findsOneWidget);
    expect(find.text('Lure casting'), findsOneWidget);
    expect(find.text('Zodias'), findsOneWidget);
    expect(find.text('Toman Crank 7cm'), findsOneWidget);
    expect(find.text('Hit at the weed edge'), findsOneWidget);

    // Back returns to the timeline, not out of the app.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('journal.timeline')), findsOneWidget);
  });

  testWidgets('editing a catch saves weight, time of day, gear and a GPS pin', (tester) async {
    final journal = FakeJournalRepository();
    await openJournal(tester, journal: journal);
    await openEdit(tester, caughtId);

    await tester.enterText(find.byKey(const Key('edit.weight')), '5,1');
    await tester.tap(find.byKey(const Key('edit.dayPart.night')));
    await tester.enterText(find.byKey(const Key('edit.reel')), '  Stradic 2500 ');
    final pin = find.byKey(const Key('edit.pin'));
    await tester.ensureVisible(pin);
    await tester.tap(pin);
    await tester.pumpAndSettle();
    expect(find.text('GPS pin saved · only you can see it'), findsOneWidget);
    await save(tester);

    final sent = journal.updates.single;
    expect(sent['encounter_type'], 'catch');
    expect(sent['weight_kg'], 5.1);
    expect(sent['length_cm'], 71);
    expect(sent['time_of_day'], 'night');
    expect(sent['gear_reel'], 'Stradic 2500');
    expect(sent['gear_rod'], 'Zodias');
    expect(sent['lat'], 4.5841);
    expect(sent.containsKey('clear_location'), isFalse);

    // Back on the entry, showing the new values.
    expect(find.text('Night'), findsOneWidget);
    expect(find.text('5.1 kg'), findsOneWidget);
    expect(find.text('Stradic 2500'), findsOneWidget);
  });

  testWidgets('a sighting only asks for place, time and notes', (tester) async {
    final journal = FakeJournalRepository();
    await openJournal(tester, journal: journal);
    await openEdit(tester, caughtId);
    expect(find.byKey(const Key('edit.catchFields')), findsOneWidget);

    await tester.tap(find.text('Seen').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit.catchFields')), findsNothing);
    expect(find.text('Sighted at'), findsOneWidget);
    await save(tester);

    final sent = journal.updates.single;
    expect(sent['encounter_type'], 'observation');
    expect(sent.containsKey('weight_kg'), isFalse);
    expect(sent.containsKey('gear_lure'), isFalse);
    expect(find.text('Sighting details'), findsOneWidget);
    expect(find.text('Zodias'), findsNothing);
  });

  testWidgets('bad numbers are caught before saving', (tester) async {
    final journal = FakeJournalRepository();
    await openJournal(tester, journal: journal);
    await openEdit(tester, caughtId);

    await tester.enterText(find.byKey(const Key('edit.weight')), '9999');
    await save(tester);
    expect(find.text('Enter a number'), findsOneWidget);
    expect(journal.updates, isEmpty);
  });

  testWidgets('gear fields suggest the angler\'s own gear', (tester) async {
    await openJournal(tester);
    await openEdit(tester, seenId);

    await tester.tap(find.text('Caught').last);
    await tester.pumpAndSettle();
    final lure = find.byKey(const Key('edit.lure'));
    await tester.ensureVisible(lure);
    await tester.tap(lure);
    await tester.pumpAndSettle();
    await tester.enterText(lure, 'toman');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ListTile, 'Toman Crank 7cm'));
    await tester.pumpAndSettle();
    expect(find.descendant(of: lure, matching: find.text('Toman Crank 7cm')), findsOneWidget);
  });
}
