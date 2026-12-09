import 'package:fishdex/core/config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// Builds shared outside Google Play (WEB_PREMIUM_LINK=true) link to the Premium web page.
/// Run with: flutter test --dart-define=WEB_PREMIUM_LINK=true --dart-define=API_BASE_URL=https://fishdex-api.vercel.app/api/v1 test/widget/premium_link_test.dart
void main() {
  const skip = !AppConfig.webPremiumLink;

  testWidgets('free users can open the Premium page', (tester) async {
    final opened = <Uri>[];
    await pumpApp(
      tester,
      auth: FakeAuthRepository(restored: fixtureUser(consented: true)),
      openedUrls: opened,
    );
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile.goPremium')));
    await tester.pumpAndSettle();
    expect(opened.single.toString(), 'https://fishdex-api.vercel.app/premium');
  }, skip: skip);

  testWidgets('subscribers tap their Premium card to manage it', (tester) async {
    final opened = <Uri>[];
    await pumpApp(
      tester,
      auth: FakeAuthRepository(
        restored: fixtureUser(
          plan: 'premium',
          premium: {
            'source': 'stripe',
            'status': 'active',
            'active': true,
            'interval': 'month',
            'current_period_end': '2027-01-09T04:00:00+00:00',
          },
        ),
      ),
      openedUrls: opened,
    );
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Tap to manage on the FishDex website.'), findsOneWidget);
    expect(find.byKey(const Key('profile.goPremium')), findsNothing);
    await tester.tap(find.byKey(const Key('profile.premium')));
    await tester.pumpAndSettle();
    expect(opened, hasLength(1));
  }, skip: skip);
}
