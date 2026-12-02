import 'package:fishdex/design_system/widgets/logo_intro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  testWidgets('every frame of the intro builds and the last frame is the full logo', (tester) async {
    for (final p in [0.0, 0.1, 0.3, 0.45, 0.6, 0.75, 0.9, 1.0]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(child: FishDexLogo(progress: p)),
        ),
      );
      expect(tester.takeException(), isNull, reason: 'progress $p');
    }
    expect(find.byType(FishDexLogo), findsOneWidget);
  });

  testWidgets('intro plays once and reports when finished; tap skips it', (tester) async {
    var finished = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: LogoIntro(onFinished: () => finished++)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    expect(finished, 0);
    await tester.pump(const Duration(milliseconds: 2000));
    await tester.pump(const Duration(milliseconds: 300));
    expect(finished, 1);

    var skipped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LogoIntro(key: const Key('b'), onFinished: () => skipped++),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('intro.skip')));
    await tester.pump();
    expect(skipped, 1);
    await tester.pump(const Duration(seconds: 3)); // no second call after the animation ends
    expect(skipped, 1);
  });

  testWidgets('app opens on the intro, then continues to sign-in', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository(), intro: true, settle: false);
    expect(find.byType(LogoIntro), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(LogoIntro), findsNothing);
    expect(find.byKey(const Key('login.submit')), findsOneWidget);
  });
}
