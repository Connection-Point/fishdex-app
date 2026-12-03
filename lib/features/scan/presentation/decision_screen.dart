import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../design_system/tokens.dart';
import '../../../design_system/widgets/rarity_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_providers.dart';
import '../../dex/dex_providers.dart';
import '../../journal/journal_providers.dart';
import '../data/scan_models.dart';
import '../scan_controller.dart';
import 'reveal_screen.dart';
import 'scan_keys.dart';

/// After confirming a fish: Collect (card reveal) or Release (marked seen).
/// Fish that can't be collected (unidentified, screen photo…) just land in the journal.
class DecisionScreen extends ConsumerStatefulWidget {
  const DecisionScreen({super.key, required this.encounter});

  final Encounter encounter;

  @override
  ConsumerState<DecisionScreen> createState() => _DecisionScreenState();
}

class _DecisionScreenState extends ConsumerState<DecisionScreen> {
  bool _submitting = false;
  final _keys = IdempotencyKeys();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = ref.watch(localeCodeProvider);
    final e = widget.encounter;
    final species = e.species;
    final canDecide = e.collectEligible && e.decision != 'collect';

    return Scaffold(
      appBar: AppBar(title: Text(species?.names.primary(locale) ?? l.navScan)),
      body: ListView(
        padding: const EdgeInsets.all(FdSpace.lg),
        children: [
          if (e.photo != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(FdRadius.card),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: CachedNetworkImage(imageUrl: e.photo!.url, fit: BoxFit.cover),
              ),
            ),
          const SizedBox(height: FdSpace.lg),
          if (species != null) ...[
            Wrap(
              spacing: FdSpace.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(species.names.primary(locale), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                RarityBadge(rarity: species.rarity),
              ],
            ),
            Text(
              species.scientificName,
              style: const TextStyle(color: FdColors.mist, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: FdSpace.lg),
          ],
          if (e.legalNotice != null) ...[_ProtectedNotice(notice: e.legalNotice!), const SizedBox(height: FdSpace.lg)],
          if (canDecide) ...[
            Text(l.decisionTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: FdSpace.md),
            _Choice(
              key: const Key('decide.collect'),
              icon: Icons.style_rounded,
              title: l.decisionCollect,
              subtitle: l.decisionCollectHint,
              primary: true,
              onTap: _submitting ? null : () => _decide('collect'),
            ),
            const SizedBox(height: FdSpace.sm),
            if (e.decision != 'release')
              _Choice(
                key: const Key('decide.release'),
                icon: Icons.water_rounded,
                title: l.decisionRelease,
                subtitle: l.decisionReleaseHint,
                onTap: _submitting ? null : () => _decide('release'),
              ),
          ] else ...[
            Icon(e.decision == 'collect' ? Icons.check_circle_rounded : Icons.menu_book_rounded, size: 48, color: FdColors.glow),
            const SizedBox(height: FdSpace.md),
            Text(
              e.decision == 'collect' ? l.stateCollected : l.decisionNotEligible,
              key: const Key('decide.notEligible'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            if (e.decision != 'collect') ...[
              const SizedBox(height: FdSpace.xs),
              Text(
                l.decisionNotEligibleHint,
                textAlign: TextAlign.center,
                style: const TextStyle(color: FdColors.mist),
              ),
            ],
            const SizedBox(height: FdSpace.xl),
            FilledButton(onPressed: () => context.go('/scan'), child: Text(l.done)),
          ],
          const SizedBox(height: FdSpace.md),
          OutlinedButton.icon(
            key: const Key('decide.addDetails'),
            onPressed: _submitting ? null : () => context.push('/encounters/${e.id}/edit'),
            icon: const Icon(Icons.edit_note_rounded),
            label: Text(l.addDetails),
          ),
          if (_submitting)
            const Padding(
              padding: EdgeInsets.all(FdSpace.lg),
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Future<void> _decide(String decision) async {
    setState(() => _submitting = true);
    final l = AppLocalizations.of(context);
    try {
      final result = await ref
          .read(scanRepositoryProvider)
          .decide(widget.encounter.id, decision, idempotencyKey: _keys.forAction('decide:$decision'));
      ref
        ..invalidate(speciesListProvider) // dex/catalogue states changed
        ..invalidate(journalListProvider)
        ..invalidate(dexBinderProvider)
        ..invalidate(recentScansProvider);
      if (!mounted) return;

      if (decision == 'collect' && result.reveal != null) {
        context.pushReplacement(
          '/scan-reveal',
          extra: RevealArgs(result: result, species: result.encounter.species ?? widget.encounter.species),
        );
      } else {
        final router = GoRouter.of(context);
        final id = result.encounter.id.isEmpty ? widget.encounter.id : result.encounter.id;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l.decisionReleased),
            action: SnackBarAction(label: l.addDetails, onPressed: () => router.push('/encounters/$id/edit')),
          ),
        );
        router.go('/scan');
      }
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class _Choice extends StatelessWidget {
  const _Choice({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap, this.primary = false});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final color = primary ? FdColors.lagoon : FdColors.mist;
    return Material(
      color: primary ? FdColors.lagoon.withValues(alpha: 0.12) : FdColors.reef,
      borderRadius: BorderRadius.circular(FdRadius.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(FdRadius.card),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(FdSpace.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(FdRadius.card),
            border: Border.all(color: color.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(width: FdSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: primary ? FdColors.foam : null),
                    ),
                    Text(subtitle, style: const TextStyle(color: FdColors.mist)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProtectedNotice extends StatelessWidget {
  const _ProtectedNotice({required this.notice});

  final ProtectionNotice notice;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      key: const Key('decide.protected'),
      padding: const EdgeInsets.all(FdSpace.md),
      decoration: BoxDecoration(
        color: FdColors.coral.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(FdRadius.card),
        border: Border.all(color: FdColors.coral.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_outlined, color: FdColors.coral),
          const SizedBox(width: FdSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.protectedSpecies,
                  style: const TextStyle(fontWeight: FontWeight.w800, color: FdColors.coral),
                ),
                Text(notice.message),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
