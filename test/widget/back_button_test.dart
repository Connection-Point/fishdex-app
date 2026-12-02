import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// Simulates the Android system back button / gesture.
Future<void> pressBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

bool onTab(WidgetTester tester, int index) => tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex == index;

void main() {
  late List<String> platformCalls;

  setUp(() {
    platformCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      platformCalls.add(call.method);
      return null;
    });
  });

  tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));

  bool exited() => platformCalls.contains('SystemNavigator.pop');

  testWidgets('back pops pages inside a tab, then returns to previous tabs, then asks before exiting', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository(restored: fixtureUser()));

    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Catalogue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Giant snakehead'));
    await tester.pumpAndSettle();
    expect(find.text('MY-S1 · 005'), findsOneWidget, reason: 'on the species page');

    await pressBack(tester); // species page → catalogue list
    expect(find.text('MY-S1 · 005'), findsNothing);
    expect(onTab(tester, 3), isTrue);

    await pressBack(tester); // catalogue → scan (previous tab)
    expect(onTab(tester, 1), isTrue);

    await pressBack(tester); // scan → FishDex
    expect(onTab(tester, 0), isTrue);
    expect(exited(), isFalse);

    await pressBack(tester); // first back on FishDex: hint only
    expect(find.text('Press back again to exit'), findsOneWidget);
    expect(exited(), isFalse);

    await pressBack(tester); // second back within 2 s: leave the app
    expect(exited(), isTrue);
  });

  testWidgets('a single back on FishDex never exits by itself', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository(restored: fixtureUser()));
    await pressBack(tester);
    await tester.pump(const Duration(seconds: 3)); // hint expires
    await tester.pumpAndSettle();
    await pressBack(tester);
    expect(exited(), isFalse, reason: 'presses more than 2 s apart');
  });

  testWidgets('back from sign-up returns to sign-in instead of closing the app', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository());
    await tester.tap(find.byKey(const Key('login.toRegister')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('register.submit')), findsOneWidget);

    await pressBack(tester);
    expect(find.byKey(const Key('login.submit')), findsOneWidget);
    expect(exited(), isFalse);
  });
}
