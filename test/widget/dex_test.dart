import 'package:fishdex/features/dex/data/dex_seen_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

const tomanId = '01M8XYTVWH863TG1CESK50CFS0';

Future<void> openDex(WidgetTester tester, {FakeDexRepository? dex, DexSeenStore? seen}) async {
  // Login lands on the FishDex tab.
  await pumpApp(
    tester,
    auth: FakeAuthRepository(restored: fixtureUser(consented: true)),
    dex: dex,
    dexSeen: seen,
  );
  await tester.pumpAndSettle();
}

Future<void> openCard(WidgetTester tester, String number) async {
  final tile = find.byKey(Key('dex.tile.$number'));
  await tester.scrollUntilVisible(tile, 200, scrollable: find.byType(Scrollable).first);
  await center(tester, tile);
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

/// Scroll so the widget sits mid-screen, clear of the bottom navigation bar.
Future<void> center(WidgetTester tester, Finder f) async {
  await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
  await tester.pumpAndSettle();
}

Future<void> tapChip(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
}

void main() {
  testWidgets('binder shows progress, collected, seen and mystery cards', (tester) async {
    await openDex(tester);

    expect(find.byKey(const Key('dex.progress')), findsOneWidget);
    expect(find.text('1 / 21 collected'), findsOneWidget);
    expect(find.text('1 seen · 19 still to find'), findsOneWidget);
    expect(find.text('5%'), findsOneWidget);
    expect(find.text('???'), findsWidgets);

    final toman = find.byKey(const Key('dex.tile.005'));
    await tester.scrollUntilVisible(toman, 200, scrollable: find.byType(Scrollable).first);
    expect(find.descendant(of: toman, matching: find.text('Giant snakehead')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('dex.tile.006')), matching: find.text('Striped snakehead')), findsOneWidget);
    // First run: existing cards are not flagged as new.
    expect(find.byKey(const Key('dex.new.005')), findsNothing);
  });

  testWidgets('newly collected cards get a NEW badge until opened', (tester) async {
    final seen = MemoryDexSeenStore({});
    await openDex(tester, seen: seen);

    final badge = find.byKey(const Key('dex.new.005'));
    await tester.scrollUntilVisible(badge, 200, scrollable: find.byType(Scrollable).first);
    expect(badge, findsOneWidget);

    await openCard(tester, '005');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dex.new.005')), findsNothing);
    expect(seen.ids, contains(tomanId));
  });

  testWidgets('filters by state and rarity', (tester) async {
    await openDex(tester);

    await tapChip(tester, 'dex.filter.collected');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dex.tile.005')), findsOneWidget);
    expect(find.text('???'), findsNothing);

    await tapChip(tester, 'dex.filter.missing');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dex.tile.005')), findsNothing);
    expect(find.text('???'), findsWidgets);

    await tapChip(tester, 'dex.filter.all');
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(const Key('dex.grid')), const Offset(0, 3000));
    await tester.pumpAndSettle();
    await center(tester, find.byKey(const Key('dex.rarity.common')));
    await tester.tap(find.byKey(const Key('dex.rarity.common')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dex.tile.005')), findsNothing, reason: 'toman is rare');
    expect(find.byKey(const Key('dex.tile.006')), findsOneWidget);
  });

  testWidgets('a mystery card only gives a family hint', (tester) async {
    await openDex(tester);
    await tester.tap(find.byKey(const Key('dex.tile.001')));
    await tester.pump();
    expect(find.textContaining('Anabantidae family'), findsOneWidget);
  });

  testWidgets('opening a card shows personal bests and the catches', (tester) async {
    final dex = FakeDexRepository();
    await openDex(tester, dex: dex);
    await openCard(tester, '005');

    expect(find.byKey(const Key('dexCard.tilt')), findsOneWidget);
    expect(find.text('4.25 kg'), findsWidgets);
    expect(find.byKey(const Key('dexCard.bestLength')), findsOneWidget);
    expect(find.text('71 cm'), findsWidgets);
    expect(find.text('Personal best'), findsOneWidget);

    // Tilt and spring back without errors.
    await tester.drag(find.byKey(const Key('dexCard.tilt')), const Offset(60, -40));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('dexCard.favorite')));
    await tester.pumpAndSettle();
    expect(dex.favorites[tomanId], isTrue);
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

    final row = find.byKey(const Key('dexCard.encounter.01M8XYTX96ZDZPRDPVHWBYBR7D'));
    await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).last);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('entry.edit')), findsOneWidget);
  });

  testWidgets('a seen fish explains how to get its card and cannot be shared', (tester) async {
    await openDex(tester);
    await openCard(tester, '006');
    expect(find.textContaining('released it'), findsOneWidget);
    expect(find.byKey(const Key('dexCard.share')), findsNothing);
  });

  testWidgets('a collected card can be shared', (tester) async {
    await openDex(tester);
    await openCard(tester, '005');
    await tester.tap(find.byKey(const Key('dexCard.share')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('share.preview')), findsOneWidget);
    expect(find.byKey(const Key('share.style')), findsNothing, reason: 'no cover photo yet, so card only');
  });
}
