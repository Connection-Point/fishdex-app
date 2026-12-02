import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../design_system/tokens.dart';
import '../../design_system/widgets/fish_card_view.dart';
import '../../design_system/widgets/logo_intro.dart';
import '../../design_system/widgets/rarity_badge.dart';
import '../../l10n/app_localizations.dart';
import '../journal/presentation/journal_format.dart';
import 'share_models.dart';

/// The picture that gets exported. Always laid out at [ShareFormat.size] logical pixels,
/// independent of the phone's screen and font size, then exported at 3×.
class ShareComposition extends StatelessWidget {
  const ShareComposition({super.key, required this.content, required this.format, required this.style, required this.options});

  final ShareContent content;
  final ShareFormat format;
  final ShareStyle style;
  final ShareOptions options;

  Color get _accent {
    final r = content.rarity;
    return r == null ? FdColors.lagoon : FdColors.fromHex(r.colorHex, fallback: FdColors.rarity[r.code] ?? FdColors.lagoon);
  }

  @override
  Widget build(BuildContext context) {
    final size = format.size;
    final story = format == ShareFormat.story;
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: SizedBox.fromSize(
        size: size,
        child: DefaultTextStyle.merge(
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: FdColors.foam, fontSize: 13, height: 1.25),
          child: Stack(
            children: [
              Positioned.fill(child: _Backdrop(accent: _accent)),
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(22, story ? 34 : 16, 22, story ? 26 : 14),
                  child: style == ShareStyle.card ? _cardLayout(context, story) : _photoLayout(context, story),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardLayout(BuildContext context, bool story) {
    final card = FishCardView(
      scientificName: content.scientificName,
      primaryName: content.primaryName,
      secondaryName: content.secondaryName,
      rarity: content.rarity,
      card: content.card,
      imageUrl: content.cardArtUrl,
      width: story ? 236 : 170,
    );

    if (story) {
      return Column(
        children: [
          const FishDexLogo(width: 140),
          const SizedBox(height: 12),
          Expanded(
            child: _ScaleDown(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Ribbon(text: _ribbonText(context), color: _accent),
                  const SizedBox(height: 14),
                  card,
                  const SizedBox(height: 16),
                  _Stats(content: content, options: options, accent: _accent, centered: true),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _Footer(),
        ],
      );
    }
    return Column(
      children: [
        const Align(alignment: Alignment.centerLeft, child: FishDexLogo(width: 104)),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            children: [
              card,
              const SizedBox(width: 16),
              Expanded(
                child: _ScaleDown(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Ribbon(text: _ribbonText(context), color: _accent),
                      const SizedBox(height: 10),
                      _Names(content: content),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _Stats(content: content, options: options, accent: _accent, centered: true, compact: true),
        const SizedBox(height: 8),
        const _Footer(),
      ],
    );
  }

  Widget _photoLayout(BuildContext context, bool story) {
    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Image(url: content.photoUrl ?? content.cardArtUrl),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.45, 1],
                colors: [Colors.transparent, Color(0xE6040B16)],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: _Names(content: content, large: story),
          ),
          if (content.isNewSpecies)
            Positioned(
              top: 12,
              left: 12,
              child: _Ribbon(text: _ribbonText(context), color: _accent),
            ),
        ],
      ),
    );

    final framed = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _accent.withValues(alpha: 0.9), width: 2),
        boxShadow: [BoxShadow(color: _accent.withValues(alpha: 0.35), blurRadius: 24)],
      ),
      child: Padding(padding: const EdgeInsets.all(2), child: photo),
    );

    return Column(
      children: [
        if (story) ...[const FishDexLogo(width: 150), const SizedBox(height: 22)],
        if (!story) ...[const Align(alignment: Alignment.centerLeft, child: FishDexLogo(width: 104)), const SizedBox(height: 10)],
        Expanded(child: framed),
        SizedBox(height: story ? 18 : 10),
        _Stats(content: content, options: options, accent: _accent, centered: true, compact: !story),
        SizedBox(height: story ? 22 : 8),
        const _Footer(),
      ],
    );
  }

  String _ribbonText(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (content.isNewSpecies) return l.shareNewSpecies;
    if (content.collected) return l.shareCollected;
    return content.isCatch ? l.typeCaught.toUpperCase() : l.typeSeen.toUpperCase();
  }
}

/// Lays [child] out at the available width and shrinks it if it is too tall, so long names
/// or many details never overflow the picture.
class _ScaleDown extends StatelessWidget {
  const _ScaleDown({required this.child, this.alignment = Alignment.center});

  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: alignment,
      child: SizedBox(width: box.maxWidth, child: child),
    ),
  );
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.accent});

  final Color accent;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0B2238), FdColors.abyss, Color(0xFF02060D)],
        stops: [0, 0.55, 1],
      ),
    ),
    child: Stack(
      children: [
        Positioned(top: -80, right: -90, child: _Glow(size: 300, color: accent.withValues(alpha: 0.22))),
        Positioned(bottom: -110, left: -100, child: _Glow(size: 320, color: FdColors.lagoon.withValues(alpha: 0.16))),
        for (final (x, y, r) in const [(0.12, 0.30, 5.0), (0.86, 0.42, 4.0), (0.20, 0.72, 3.0), (0.78, 0.82, 6.0), (0.50, 0.12, 3.0)])
          Align(
            alignment: Alignment(x * 2 - 1, y * 2 - 1),
            child: Container(
              width: r * 2,
              height: r * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: FdColors.glow.withValues(alpha: 0.35)),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}

class _Image extends StatelessWidget {
  const _Image({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    const fallback = ColoredBox(
      color: FdColors.reef,
      child: Center(child: Icon(Icons.set_meal_rounded, color: FdColors.mist, size: 64)),
    );
    final u = url;
    if (u == null) return fallback;
    return CachedNetworkImage(
      imageUrl: u,
      cacheKey: u.split('?').first,
      fit: BoxFit.cover,
      placeholder: (_, _) => const ColoredBox(color: FdColors.reef),
      errorWidget: (_, _, _) => fallback,
    );
  }
}

class _Names extends StatelessWidget {
  const _Names({required this.content, this.large = false});

  final ShareContent content;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final name = content.primaryName.isEmpty ? AppLocalizations.of(context).unidentifiedFish : content.primaryName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: large ? 26 : 20, fontWeight: FontWeight.w900, height: 1.1),
        ),
        if (content.secondaryName != null)
          Text(
            content.secondaryName!,
            style: const TextStyle(color: FdColors.sand, fontWeight: FontWeight.w600),
          ),
        if (content.scientificName.isNotEmpty)
          Text(
            content.scientificName,
            style: const TextStyle(color: FdColors.mist, fontStyle: FontStyle.italic, fontSize: 12),
          ),
        if (content.rarity != null) ...[const SizedBox(height: 6), RarityBadge(rarity: content.rarity)],
      ],
    );
  }
}

class _Ribbon extends StatelessWidget {
  const _Ribbon({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(99),
      gradient: LinearGradient(colors: [color, Color.lerp(color, FdColors.glow, 0.45)!]),
      boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 12)],
    ),
    child: Text(
      text,
      style: const TextStyle(color: FdColors.abyss, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.2),
    ),
  );
}

/// Size, lure, place and date as small chips. Only what the angler chose to show.
class _Stats extends StatelessWidget {
  const _Stats({required this.content, required this.options, required this.accent, this.centered = false, this.compact = false});

  final ShareContent content;
  final ShareOptions options;
  final Color accent;
  final bool centered;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final c = content;

    final items = <(IconData, String)>[
      if (options.showSize && c.weightKg != null) (Icons.scale_outlined, '${trimNumber(c.weightKg!)} kg'),
      if (options.showSize && c.lengthCm != null) (Icons.straighten_rounded, '${trimNumber(c.lengthCm!)} cm'),
      if (options.showGear && c.lure != null) (Icons.phishing_rounded, c.lure!),
      if (options.showPlace && c.place != null) (Icons.place_outlined, c.place!),
      if (options.showDate && (c.caughtAt != null || c.dayPart != null))
        (
          Icons.event_rounded,
          [
            if (c.caughtAt != null) DateFormat.yMMMd(locale).format(c.caughtAt!.toLocal()),
            if (c.dayPart != null) dayPartLabel(l, c.dayPart!),
          ].join(' · '),
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();

    return Wrap(
      alignment: centered ? WrapAlignment.center : WrapAlignment.start,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (icon, text) in items)
          Container(
            constraints: const BoxConstraints(maxWidth: 300),
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: compact ? 4 : 6),
            decoration: BoxDecoration(
              color: FdColors.deep.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: accent.withValues(alpha: 0.45)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: FdColors.glow),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) => Text(
    AppLocalizations.of(context).shareFooter,
    style: TextStyle(color: FdColors.mist.withValues(alpha: 0.85), fontSize: 11, letterSpacing: 0.6, fontWeight: FontWeight.w600),
  );
}
