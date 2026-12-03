import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/tokens.dart';
import '../../../design_system/widgets/feedback.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalogue/data/species.dart';
import '../data/dex_models.dart';
import '../dex_providers.dart';

Color rarityColor(Rarity? r) =>
    r == null ? FdColors.mist : FdColors.fromHex(r.colorHex, fallback: FdColors.rarity[r.code] ?? FdColors.mist);

/// FishDex tab: the card binder. Collected cards in full colour, seen fish as dark
/// silhouettes with their name, and undiscovered slots as "???".
class DexScreen extends ConsumerWidget {
  const DexScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final binder = ref.watch(dexBinderProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.navDex)),
      body: AsyncValueView(
        value: binder,
        onRetry: () => ref.invalidate(dexBinderProvider),
        data: (page) => _Binder(page: page),
      ),
    );
  }
}

class _Binder extends ConsumerWidget {
  const _Binder({required this.page});

  final DexPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final filter = ref.watch(dexFilterProvider);
    final opened = ref.watch(dexOpenedProvider).value;
    final items = page.items.where(filter.matches).toList();

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(dexBinderProvider);
        await ref.read(dexBinderProvider.future);
      },
      child: CustomScrollView(
        key: const Key('dex.grid'),
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _ProgressHeader(page: page, filter: filter),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(FdSpace.lg, 0, FdSpace.lg, FdSpace.md),
              child: Row(
                children: [
                  for (final s in DexStateFilter.values) ...[
                    ChoiceChip(
                      key: Key('dex.filter.${s.name}'),
                      label: Text(switch (s) {
                        DexStateFilter.all => l.filterAll,
                        DexStateFilter.collected => l.dexFilterCollected,
                        DexStateFilter.seen => l.dexFilterSeen,
                        DexStateFilter.missing => l.dexFilterMissing,
                      }),
                      selected: filter.state == s,
                      onSelected: (_) => ref.read(dexFilterProvider.notifier).setState(s),
                    ),
                    const SizedBox(width: FdSpace.sm),
                  ],
                ],
              ),
            ),
          ),
          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(l.dexEmptyFilter, style: const TextStyle(color: FdColors.mist)),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(FdSpace.lg, 0, FdSpace.lg, FdSpace.xxl),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 140,
                  childAspectRatio: 0.66,
                  crossAxisSpacing: FdSpace.md,
                  mainAxisSpacing: FdSpace.md,
                ),
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final item = items[i];
                  return DexTile(
                    item: item,
                    isNew: item.collected && opened != null && !opened.contains(item.speciesId),
                    onTap: () => _open(context, ref, item),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _open(BuildContext context, WidgetRef ref, DexItem item) {
    final l = AppLocalizations.of(context);
    if (item.unseen) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              item.family == null ? l.dexUnseenHintNoFamily(item.card.number) : l.dexUnseenHint(item.card.number, item.family!),
            ),
          ),
        );
      return;
    }
    if (item.collected) ref.read(dexOpenedProvider.notifier).markOpened(item.speciesId);
    context.push('/dex/${item.speciesId}');
  }
}

class _ProgressHeader extends ConsumerWidget {
  const _ProgressHeader({required this.page, required this.filter});

  final DexPage page;
  final DexFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final share = page.total == 0 ? 0.0 : page.collected / page.total;

    // Rarity tiers present in this set, lowest first, with collected / total per tier.
    final tiers = <String, (Rarity, int, int)>{};
    for (final i in page.items) {
      final r = i.rarity;
      if (r == null) continue;
      final (_, got, all) = tiers[r.code] ?? (r, 0, 0);
      tiers[r.code] = (r, got + (i.collected ? 1 : 0), all + 1);
    }
    final ordered = tiers.values.toList()..sort((a, b) => a.$1.sortOrder.compareTo(b.$1.sortOrder));

    return Container(
      margin: const EdgeInsets.fromLTRB(FdSpace.lg, FdSpace.xs, FdSpace.lg, FdSpace.md),
      padding: const EdgeInsets.all(FdSpace.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(FdRadius.card),
        gradient: const LinearGradient(colors: [FdColors.reef, FdColors.deep], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: FdColors.current),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            page.setName,
            style: const TextStyle(color: FdColors.mist, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  l.dexCollectedOf(page.collected, page.total),
                  key: const Key('dex.progress'),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
              ),
              Text(
                '${(share * 100).round()}%',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: FdColors.glow),
              ),
            ],
          ),
          const SizedBox(height: FdSpace.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: FdColors.abyss),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: share.clamp(0, 1),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(gradient: LinearGradient(colors: [FdColors.lagoon, FdColors.glow])),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: FdSpace.xs),
          Text(
            l.dexProgressDetail(page.seen, page.total - page.collected - page.seen),
            style: const TextStyle(color: FdColors.mist, fontSize: 13),
          ),
          if (ordered.length > 1) ...[
            const SizedBox(height: FdSpace.md),
            Wrap(
              spacing: FdSpace.sm,
              runSpacing: FdSpace.sm,
              children: [
                for (final (r, got, all) in ordered)
                  _RarityCount(
                    rarity: r,
                    got: got,
                    all: all,
                    selected: filter.rarity == r.code,
                    onTap: () => ref.read(dexFilterProvider.notifier).toggleRarity(r.code),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RarityCount extends StatelessWidget {
  const _RarityCount({required this.rarity, required this.got, required this.all, required this.selected, required this.onTap});

  final Rarity rarity;
  final int got;
  final int all;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = rarityColor(rarity);
    return InkWell(
      key: Key('dex.rarity.${rarity.code}'),
      borderRadius: BorderRadius.circular(99),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(99),
          color: selected ? c.withValues(alpha: 0.25) : FdColors.abyss.withValues(alpha: 0.6),
          border: Border.all(color: selected ? c : c.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text('${rarity.name} $got/$all', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

/// One binder slot.
class DexTile extends StatelessWidget {
  const DexTile({super.key, required this.item, required this.onTap, this.isNew = false});

  final DexItem item;
  final VoidCallback onTap;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final c = rarityColor(item.rarity);
    final collected = item.collected;
    final frame = collected ? c : (item.seen ? c.withValues(alpha: 0.45) : FdColors.current);
    final name = item.unseen ? '???' : (item.species?.names.primary(locale) ?? '');
    final foil = collected && (item.rarity?.hasFoil ?? false);
    final count = item.summary?.collectedCount ?? 0;

    return Semantics(
      button: true,
      label: '#${item.card.number} $name',
      child: InkWell(
        key: Key('dex.tile.${item.card.number}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: collected
                ? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [c, Color.lerp(c, FdColors.abyss, 0.6)!, c])
                : null,
            color: collected ? null : FdColors.deep,
            border: collected ? null : Border.all(color: frame, width: 1.2),
            boxShadow: collected ? [BoxShadow(color: c.withValues(alpha: 0.35), blurRadius: 10)] : null,
          ),
          padding: EdgeInsets.all(collected ? 3 : 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(collected ? 9 : 11),
            child: ColoredBox(
              color: FdColors.deep,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _Art(item: item, tint: c),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(7, 5, 7, 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '#${item.card.number}',
                              style: TextStyle(
                                color: collected ? c : FdColors.mist,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: item.unseen ? FdColors.mist : (collected ? FdColors.foam : FdColors.sand),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (foil) const _StaticFoil(),
                  if (item.seen) const Positioned(top: 6, right: 6, child: Icon(Icons.visibility_outlined, size: 16, color: FdColors.mist)),
                  if ((item.summary?.isFavorite ?? false) && !isNew)
                    const Positioned(top: 6, left: 6, child: Icon(Icons.favorite_rounded, size: 16, color: Color(0xFFFF6B8B))),
                  if (collected && count > 1)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: _Pill(text: '×$count', color: FdColors.abyss.withValues(alpha: 0.75), textColor: FdColors.foam),
                    ),
                  if (isNew)
                    Positioned(
                      key: Key('dex.new.${item.card.number}'),
                      top: 6,
                      left: 6,
                      child: _Pill(text: AppLocalizations.of(context).dexNew, color: FdColors.glow, textColor: FdColors.abyss),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Art extends StatelessWidget {
  const _Art({required this.item, required this.tint});

  final DexItem item;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final url = item.artUrl;
    final icon = Icon(Icons.set_meal_rounded, size: 40, color: item.unseen ? FdColors.current : tint.withValues(alpha: 0.7));
    if (item.unseen || url == null) {
      return DecoratedBox(
        decoration: const BoxDecoration(gradient: RadialGradient(colors: [FdColors.reef, FdColors.abyss], radius: 0.9)),
        child: Center(child: icon),
      );
    }
    final image = CachedNetworkImage(
      imageUrl: url,
      cacheKey: url.split('?').first,
      fit: BoxFit.cover,
      placeholder: (_, _) => const ColoredBox(color: FdColors.reef),
      errorWidget: (_, _, _) => Center(child: icon),
    );
    if (item.collected) return image;
    // Seen: a dark silhouette of the art.
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        0.08, 0.08, 0.08, 0, 10, //
        0.10, 0.10, 0.10, 0, 22,
        0.14, 0.14, 0.14, 0, 38,
        0, 0, 0, 1, 0,
      ]),
      child: image,
    );
  }
}

class _StaticFoil extends StatelessWidget {
  const _StaticFoil();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.14),
            const Color(0xFFFF9DE2).withValues(alpha: 0.08),
            Colors.transparent,
          ],
          stops: const [0.25, 0.45, 0.55, 0.75],
        ),
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color, required this.textColor});

  final String text;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
    child: Text(
      text,
      style: TextStyle(color: textColor, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
    ),
  );
}
