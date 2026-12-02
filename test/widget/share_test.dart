import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

const caughtId = '01M8T4KP3KHG2AZ2TMY6513T9C';

int _u32(Uint8List b, int at) => (b[at] << 24) | (b[at + 1] << 16) | (b[at + 2] << 8) | b[at + 3];

Future<void> openShare(WidgetTester tester, FakeSharer sharer) async {
  await pumpApp(
    tester,
    auth: FakeAuthRepository(restored: fixtureUser(consented: true)),
    sharer: sharer,
  );
  await tester.tap(find.text('Journal'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('journal.entry.$caughtId')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('entry.share')));
  await tester.pumpAndSettle();
}

Future<void> tapShare(WidgetTester tester, FakeSharer sharer) async {
  await tester.tap(find.byKey(const Key('share.go')));
  // Image export does real async work (rasterising + PNG encoding) between frames.
  for (var i = 0; i < 100 && sharer.shared.isEmpty && find.text("Couldn't create the picture. Try again.").evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a catch exports a 1080×1920 story picture, spot hidden by default', (tester) async {
    final sharer = FakeSharer();
    await openShare(tester, sharer);

    final preview = find.byKey(const Key('share.preview'));
    expect(preview, findsOneWidget);
    expect(find.descendant(of: preview, matching: find.text('Giant snakehead')), findsOneWidget);
    expect(find.descendant(of: preview, matching: find.text('4.25 kg')), findsOneWidget);
    expect(find.descendant(of: preview, matching: find.text('Toman Crank 7cm')), findsOneWidget);
    expect(find.descendant(of: preview, matching: find.text('Tasik Kenyir')), findsNothing);
    expect(find.textContaining('Your fishing spot is hidden'), findsOneWidget);

    await tapShare(tester, sharer);
    final png = sharer.shared.single;
    expect(png.sublist(1, 4), [0x50, 0x4E, 0x47]); // "PNG"
    expect(_u32(png, 16), 1080);
    expect(_u32(png, 20), 1920);
    expect(sharer.texts.single, contains('Giant snakehead'));
    expect(sharer.texts.single, contains('#FishDex'));
  });

  testWidgets('post format and showing the place', (tester) async {
    final sharer = FakeSharer();
    await openShare(tester, sharer);

    await tester.tap(find.text('Post'));
    await tester.tap(find.byKey(const Key('share.opt.place')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('share.preview')), matching: find.text('Tasik Kenyir')), findsOneWidget);

    await tapShare(tester, sharer);
    final png = sharer.shared.single;
    expect(_u32(png, 16), 1080);
    expect(_u32(png, 20), 1350);
  });
}
