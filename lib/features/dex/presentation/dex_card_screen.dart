import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../design_system/tokens.dart';
import '../../../design_system/widgets/feedback.dart';
import '../../../design_system/widgets/fish_card_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalogue/data/species.dart';
import '../../journal/data/journal_models.dart';
import '../../journal/presentation/entry_image.dart';
import '../../journal/presentation/journal_format.dart';
import '../../share/share_models.dart';
import '../data/dex_models.dart';
import '../dex_providers.dart';

/// A card opened from the binder: tiltable card, personal bests, counts and every catch of it.
class DexCardScreen extends ConsumerWidget {
  const DexCardScreen({super.key, required this.speciesId});

  final String speciesId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final detail = ref.watch(dexCardProvider(speciesId));
    final d = detail.value;
    final collected = d?.summary.state == UserSpeciesState.collected;

    return Scaffold(
      appBar: AppBar(
        title: Text(d?.species.names.primary(locale) ?? l.navDex),
        actions: [
          if (d != null && collected) ...[
            IconButton(
              key: const Key('dexCard.favorite'),
              tooltip: d.summary.isFavorite ? l.dexUnfavorite : l.dexFavorite,
              onPressed: () => _toggleFavorite(context, ref, d),
              icon: Icon(
                d.summary.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: d.summary.isFavorite ? const Color(0xFFFF6B8B) : null,
              ),
            ),
            IconButton(
              key: const Key('dexCard.share'),
              tooltip: l.share,
              onPressed: () => context.push('/share', extra: _shareContent(d, locale)),
              icon: const Icon(Icons.ios_share_rounded),
            ),
          ],
        ],
      ),
      body: AsyncValueView(
        value: detail,
        onRetry: () => ref.invalidate(dexCardProvider(speciesId)),
        data: (d) => RefreshIndicator(
          onRefresh: () => ref.refresh(dexCardProvider(speciesId).future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(FdSpace.lg, FdSpace.md, FdSpace.lg, FdSpace.xxl),
            children: [
              _TiltCard(detail: d),
              const SizedBox(height: FdSpace.sm),
              if (d.summary.state == UserSpeciesState.collected)
                Text(
                  l.dexTiltHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: FdColors.mist, fontSize: 12),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: FdSpace.md),
                  child: Text(
                    l.dexSeenHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: FdColors.sand, height: 1.35),
                  ),
                ),
              const SizedBox(height: FdSpace.lg),
              _PersonalBest(summary: d.summary),
              const SizedBox(height: FdSpace.md),
              _Counts(summary: d.summary),
              const SizedBox(height: FdSpace.md),
              _Dates(summary: d.summary),
              if (d.encounters.isNotEmpty) ...[
                const SizedBox(height: FdSpace.xl),
                Text(l.dexYourCatches, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: FdSpace.sm),
                for (final e in d.encounters) _EncounterRow(entry: e, onTap: () => context.push('/dex/$speciesId/entry/${e.id}')),
              ],
              const SizedBox(height: FdSpace.lg),
              OutlinedButton.icon(
                key: const Key('dexCard.species'),
                onPressed: () => context.push('/dex/$speciesId/info'),
                icon: const Icon(Icons.travel_explore_outlined),
                label: Text(l.dexViewInCatalogue),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _toggleFavorite(BuildContext context, WidgetRef ref, DexCardDetail d) async {
    final next = !d.summary.isFavorite;
    try {
      await ref.read(dexRepositoryProvider).setFavorite(speciesId, next);
      ref
        ..invalidate(dexCardProvider(speciesId))
        ..invalidate(dexBinderProvider);
    } on ApiException catch (e) {
      if (context.mounted) showErrorSnack(context, e);
    }
  }

  ShareContent _shareContent(DexCardDetail d, String locale) => ShareContent(
    scientificName: d.species.scientificName,
    primaryName: d.species.names.primary(locale),
    secondaryName: d.species.names.secondary(locale),
    rarity: d.summary.rarityAtCollection ?? d.species.rarity,
    card: d.card,
    cardArtUrl: d.artUrl,
    photoUrl: d.summary.cover?.best?.url,
    collected: true,
    caughtAt: d.summary.firstCollectedAt,
    weightKg: d.summary.bestWeightKg,
    lengthCm: d.summary.bestLengthCm,
  );
}

/// The card, tilting toward the finger while dragged and springing back on release.
class _TiltCard extends StatefulWidget {
  const _TiltCard({required this.detail});

  final DexCardDetail detail;

  @override
  State<_TiltCard> createState() => _TiltCardState();
}

class _TiltCardState extends State<_TiltCard> with SingleTickerProviderStateMixin {
  Offset _tilt = Offset.zero;
  late final AnimationController _spring = AnimationController(vsync: this, duration: const Duration(milliseconds: 350))
    ..addListener(() => setState(() => _tilt = Offset.lerp(_from, Offset.zero, Curves.easeOutBack.transform(_spring.value))!));
  Offset _from = Offset.zero;

  @override
  void dispose() {
    _spring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.detail;
    final locale = Localizations.localeOf(context).languageCode;
    final collected = d.summary.state == UserSpeciesState.collected;
    final width = math.min(280.0, MediaQuery.sizeOf(context).width - FdSpace.lg * 4);

    Widget card = FishCardView(
      scientificName: d.species.scientificName,
      primaryName: d.species.names.primary(locale),
      secondaryName: d.species.names.secondary(locale),
      rarity: d.summary.rarityAtCollection ?? d.species.rarity,
      card: d.card,
      imageUrl: d.artUrl,
      width: width,
    );
    if (!collected) {
      card = Opacity(
        opacity: 0.55,
        child: ColorFiltered(colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.saturation), child: card),
      );
    }

    return Center(
      child: GestureDetector(
        key: const Key('dexCard.tilt'),
        onPanUpdate: collected
            ? (u) => setState(() {
                _spring.stop();
                _tilt = Offset((_tilt.dx + u.delta.dx / 120).clamp(-1, 1), (_tilt.dy + u.delta.dy / 120).clamp(-1, 1));
              })
            : null,
        onPanEnd: collected
            ? (_) {
                _from = _tilt;
                _spring.forward(from: 0);
              }
            : null,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateX(-_tilt.dy * 0.35)
            ..rotateY(_tilt.dx * 0.35),
          child: Stack(
            children: [
              card,
              if (collected && _tilt != Offset.zero)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(width * 0.06),
                        gradient: RadialGradient(
                          center: Alignment(_tilt.dx, _tilt.dy),
                          radius: 0.9,
                          colors: [Colors.white.withValues(alpha: 0.22), Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(FdSpace.md),
    decoration: BoxDecoration(
      color: FdColors.deep,
      borderRadius: BorderRadius.circular(FdRadius.card),
      border: Border.all(color: FdColors.current),
    ),
    child: child,
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value, this.valueKey});

  final IconData icon;
  final String label;
  final String value;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(icon, color: FdColors.glow, size: 20),
      const SizedBox(height: 4),
      Text(
        value,
        key: valueKey,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
      ),
      Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(color: FdColors.mist, fontSize: 12),
      ),
    ],
  );
}

class _PersonalBest extends StatelessWidget {
  const _PersonalBest({required this.summary});

  final CollectionSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final w = summary.bestWeightKg;
    final len = summary.bestLengthCm;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_rounded, color: Color(0xFFF5C451), size: 20),
              const SizedBox(width: FdSpace.sm),
              Text(l.dexPersonalBest, style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: FdSpace.md),
          if (w == null && len == null)
            Text(l.dexNoBestYet, style: const TextStyle(color: FdColors.mist, height: 1.35))
          else
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    icon: Icons.scale_outlined,
                    label: l.dexHeaviest,
                    value: w == null ? '—' : '${trimNumber(w)} kg',
                    valueKey: const Key('dexCard.bestWeight'),
                  ),
                ),
                Expanded(
                  child: _Stat(
                    icon: Icons.straighten_rounded,
                    label: l.dexLongest,
                    value: len == null ? '—' : '${trimNumber(len)} cm',
                    valueKey: const Key('dexCard.bestLength'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Counts extends StatelessWidget {
  const _Counts({required this.summary});

  final CollectionSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _Panel(
      child: Row(
        children: [
          Expanded(
            child: _Stat(icon: Icons.style_rounded, label: l.dexTimesCollected, value: '${summary.collectedCount}'),
          ),
          Expanded(
            child: _Stat(icon: Icons.water_rounded, label: l.dexTimesReleased, value: '${summary.releasedCount}'),
          ),
          Expanded(
            child: _Stat(icon: Icons.phishing_rounded, label: l.dexTimesTotal, value: '${summary.encounterCount}'),
          ),
        ],
      ),
    );
  }
}

class _Dates extends StatelessWidget {
  const _Dates({required this.summary});

  final CollectionSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fmt = DateFormat.yMMMd(Localizations.localeOf(context).languageCode);
    Widget row(String label, DateTime at) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.event_rounded, size: 18, color: FdColors.lagoon),
          const SizedBox(width: FdSpace.md),
          Expanded(
            child: Text(label, style: const TextStyle(color: FdColors.mist)),
          ),
          Text(fmt.format(at.toLocal()), style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
    return _Panel(
      child: Column(
        children: [
          if (summary.firstCollectedAt != null) row(l.dexFirstCollected, summary.firstCollectedAt!),
          if (summary.firstSeenAt != null) row(l.dexFirstSeen, summary.firstSeenAt!),
        ],
      ),
    );
  }
}

class _EncounterRow extends StatelessWidget {
  const _EncounterRow({required this.entry, required this.onTap});

  final JournalEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final sub = [
      if (entry.weightKg != null) '${trimNumber(entry.weightKg!)} kg',
      if (entry.lengthCm != null) '${trimNumber(entry.lengthCm!)} cm',
      ?entry.locationName,
    ].join(' · ');
    return ListTile(
      key: Key('dexCard.encounter.${entry.id}'),
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: SizedBox(
        width: 48,
        height: 48,
        child: ClipOval(child: EntryImage(entry: entry)),
      ),
      title: Text(entryWhen(context, entry), style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        sub.isEmpty ? (entry.decision == 'collect' ? l.dexTimesCollected : l.dexTimesReleased) : sub,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Icon(
        entry.decision == 'collect' ? Icons.style_rounded : Icons.water_rounded,
        color: entry.decision == 'collect' ? FdColors.glow : FdColors.mist,
        size: 20,
      ),
    );
  }
}
