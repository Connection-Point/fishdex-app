import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/config.dart';
import '../../design_system/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../auth/data/app_user.dart';

const _gold = Color(0xFFF5C451);

/// Small "Premium" / "Free" pill next to the user's name.
class PlanBadge extends StatelessWidget {
  const PlanBadge({super.key, required this.premium});

  final bool premium;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      key: Key(premium ? 'plan.premium' : 'plan.free'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: premium ? _gold.withValues(alpha: 0.18) : FdColors.reef,
        border: Border.all(color: premium ? _gold : FdColors.current),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (premium) ...[const Icon(Icons.workspace_premium_rounded, size: 14, color: _gold), const SizedBox(width: 4)],
          Text(
            premium ? l.planPremium : l.planFree,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: premium ? _gold : FdColors.mist),
          ),
        ],
      ),
    );
  }
}

/// Opens the Premium web page. Only reachable when [AppConfig.webPremiumLink] is on
/// (builds shared outside Google Play).
Future<void> openPremiumPage(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = AppLocalizations.of(context).linkOpenFailed;
  var opened = false;
  try {
    opened = await ref.read(urlOpenerProvider)(AppConfig.premiumPageUrl);
  } catch (_) {}
  if (!opened) messenger.showSnackBar(SnackBar(content: Text(failed)));
}

/// For free users in builds shared outside Google Play: a way to reach the Premium web page.
class GoPremiumCard extends ConsumerWidget {
  const GoPremiumCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('profile.goPremium'),
        borderRadius: BorderRadius.circular(FdRadius.card),
        onTap: () => openPremiumPage(context, ref),
        child: Ink(
          padding: const EdgeInsets.all(FdSpace.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(FdRadius.card),
            gradient: const LinearGradient(
              colors: [Color(0xFF2A2410), FdColors.deep],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: _gold.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              const Icon(Icons.workspace_premium_rounded, color: _gold, size: 32),
              const SizedBox(width: FdSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.goPremiumTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(l.goPremiumBody, style: const TextStyle(color: FdColors.sand, fontSize: 13)),
                  ],
                ),
              ),
              const Icon(Icons.open_in_new_rounded, color: FdColors.mist, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// Premium details for subscribers. In Google Play builds it has no link: purchases there
/// must go through Google Play's billing.
class PremiumCard extends ConsumerWidget {
  const PremiumCard({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final p = user.premium;
    final locale = Localizations.localeOf(context).languageCode;
    final end = p?.currentPeriodEnd == null ? null : DateFormat.yMMMd(locale).format(p!.currentPeriodEnd!.toLocal());

    final lines = <String>[
      if (p == null) l.premiumGranted,
      if (p?.interval != null) p!.interval == 'year' ? l.premiumYearly : l.premiumMonthly,
      if (end != null) p!.cancelAtPeriodEnd ? l.premiumEnds(end) : l.premiumRenews(end),
    ];

    // Web subscriptions can be managed on the website; Google Play ones in the Play Store.
    final linked = AppConfig.webPremiumLink && p?.source != 'google_play';

    final card = Container(
      key: const Key('profile.premium'),
      padding: const EdgeInsets.all(FdSpace.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(FdRadius.card),
        gradient: const LinearGradient(colors: [Color(0xFF2A2410), FdColors.deep], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: _gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.workspace_premium_rounded, color: _gold),
              const SizedBox(width: FdSpace.sm),
              Text(l.premiumTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            ],
          ),
          const SizedBox(height: FdSpace.sm),
          for (final line in lines) Text(line, style: const TextStyle(color: FdColors.sand)),
          if (p != null && p.paymentProblem) ...[
            const SizedBox(height: FdSpace.sm),
            Text(l.premiumPaymentProblem, style: const TextStyle(color: FdColors.coral)),
          ],
          if (p != null) ...[
            const SizedBox(height: FdSpace.sm),
            Text(
              p.source == 'google_play' ? l.premiumFromPlay : (linked ? l.premiumOpenWeb : l.premiumFromWeb),
              style: const TextStyle(color: FdColors.mist, fontSize: 13),
            ),
          ],
        ],
      ),
    );
    if (!linked) return card;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(FdRadius.card),
      child: InkWell(borderRadius: BorderRadius.circular(FdRadius.card), onTap: () => openPremiumPage(context, ref), child: card),
    );
  }
}
