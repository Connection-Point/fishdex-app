import 'package:fishdex/features/auth/data/app_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

Future<void> openProfile(WidgetTester tester, AppUser user) async {
  await pumpApp(tester, auth: FakeAuthRepository(restored: user));
  await tester.tap(find.text('Profile'));
  await tester.pumpAndSettle();
}

void main() {
  test('premium info parses from /me', () {
    final u = fixtureUser(
      plan: 'premium',
      premium: {
        'source': 'stripe',
        'status': 'past_due',
        'active': true,
        'interval': 'year',
        'current_period_end': '2027-12-09T00:00:00+00:00',
        'cancel_at_period_end': false,
      },
    );
    expect(u.isPremium, isTrue);
    expect(u.premium?.interval, 'year');
    expect(u.premium?.paymentProblem, isTrue);
    expect(fixtureUser().premium, isNull);
    expect(fixtureUser().isPremium, isFalse);
  });

  testWidgets('a web subscriber sees Premium with its renewal date and where to manage it', (tester) async {
    await openProfile(
      tester,
      fixtureUser(
        consented: true,
        plan: 'premium',
        premium: {
          'source': 'stripe',
          'status': 'active',
          'active': true,
          'interval': 'month',
          'current_period_end': '2027-01-09T04:00:00+00:00',
          'cancel_at_period_end': false,
        },
      ),
    );

    expect(find.byKey(const Key('plan.premium')), findsOneWidget);
    expect(find.byKey(const Key('profile.premium')), findsOneWidget);
    expect(find.text('Monthly plan'), findsOneWidget);
    expect(find.text('Renews on Jan 9, 2027'), findsOneWidget);
    expect(find.textContaining('FishDex website'), findsOneWidget);
    // Nothing to buy or link out to inside the app (Google Play payments policy).
    expect(find.descendant(of: find.byKey(const Key('profile.premium')), matching: find.byType(ButtonStyleButton)), findsNothing);
    expect(find.textContaining('http'), findsNothing);
  });

  testWidgets('a cancelled subscription shows when Premium ends', (tester) async {
    await openProfile(
      tester,
      fixtureUser(
        plan: 'premium',
        premium: {
          'source': 'stripe',
          'status': 'active',
          'active': true,
          'interval': 'year',
          'current_period_end': '2027-12-01T04:00:00+00:00',
          'cancel_at_period_end': true,
        },
      ),
    );
    expect(find.text('Ends on Dec 1, 2027'), findsOneWidget);
  });

  testWidgets('free users see a Free badge and no Premium card', (tester) async {
    await openProfile(tester, fixtureUser(consented: true));
    expect(find.byKey(const Key('plan.free')), findsOneWidget);
    expect(find.byKey(const Key('profile.premium')), findsNothing);
    // Google Play builds (the default) have no link to the web page.
    expect(find.byKey(const Key('profile.goPremium')), findsNothing);
  });

  testWidgets('beta testers given Premium by an admin', (tester) async {
    await openProfile(tester, fixtureUser(plan: 'premium'));
    expect(find.text('Premium for beta testers'), findsOneWidget);
  });

  testWidgets('the scan tab shows scans left today', (tester) async {
    await pumpApp(tester, auth: FakeAuthRepository(restored: fixtureUser(consented: true)));
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 3 scans left today'), findsOneWidget);
  });
}
