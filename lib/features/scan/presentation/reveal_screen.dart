import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../design_system/tokens.dart';
import '../../../design_system/widgets/fish_card_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalogue/data/species.dart';
import '../../share/share_models.dart';
import '../data/scan_models.dart';

class RevealArgs {
  const RevealArgs({required this.result, required this.species});
  final DecisionResult result;
  final SpeciesSummary? species;
}

/// Card flip reveal after collecting. Bigger rarity → bigger glow and stronger haptics.
/// Respects the OS "reduce motion" setting (shows the card straight away).
class RevealScreen extends ConsumerStatefulWidget {
  const RevealScreen({super.key, required this.args});

  final RevealArgs args;

  @override
  ConsumerState<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends ConsumerState<RevealScreen> with TickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  bool _started = false;

  Rarity? get _rarity => widget.args.result.reveal?.rarity ?? widget.args.species?.rarity;

  /// 1 (common) … 5 (legendary).
  ShareContent _shareContent(String locale) {
    final result = widget.args.result;
    final species = result.encounter.species ?? widget.args.species;
    return ShareContent(
      scientificName: species?.scientificName ?? '',
      primaryName: species?.names.primary(locale) ?? '',
      secondaryName: species?.names.secondary(locale),
      rarity: _rarity,
      card: result.reveal?.card,
      cardArtUrl: result.reveal?.card?.artUrl ?? species?.thumbnailUrl,
      photoUrl: result.encounter.photo?.url,
      collected: true,
      isNewSpecies: result.isNewSpecies,
      isCatch: result.encounter.encounterType != 'observation',
      caughtAt: result.encounter.caughtAt,
    );
  }

  int get _tier => (_rarity?.sortOrder ?? 1).clamp(1, 5);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _flip.value = 1;
    } else {
      Future.delayed(const Duration(milliseconds: 700), _reveal);
    }
  }

  Future<void> _reveal() async {
    if (!mounted || _flip.isAnimating || _flip.value == 1) return;
    await _flip.forward();
    if (!mounted) return;
    switch (_tier) {
      case >= 4:
        await HapticFeedback.heavyImpact();
        await Future.delayed(const Duration(milliseconds: 120));
        await HapticFeedback.heavyImpact();
      case 3:
        await HapticFeedback.mediumImpact();
      default:
        await HapticFeedback.lightImpact();
    }
    if (_tier >= 3 && mounted && !(MediaQuery.maybeOf(context)?.disableAnimations ?? false)) _pulse.repeat(reverse: true);
  }

  @override
  void dispose() {
    _flip.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = ref.watch(localeCodeProvider);
    final result = widget.args.result;
    final species = widget.args.species;
    final color = FdColors.fromHex(_rarity?.colorHex, fallback: FdColors.rarity[_rarity?.code] ?? FdColors.lagoon);
    const cardWidth = 260.0;

    return Scaffold(
      backgroundColor: FdColors.abyss,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(),
            if (result.isNewSpecies)
              FadeTransition(
                opacity: _flip,
                child: Container(
                  key: const Key('reveal.new'),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(color: FdColors.gold, borderRadius: BorderRadius.circular(999)),
                  child: Text(
                    l.revealNewSpecies.toUpperCase(),
                    style: const TextStyle(color: FdColors.abyss, fontWeight: FontWeight.w900, letterSpacing: 1.2),
                  ),
                ),
              ),
            const SizedBox(height: FdSpace.lg),
            GestureDetector(
              key: const Key('reveal.card'),
              onTap: _reveal,
              child: AnimatedBuilder(
                animation: Listenable.merge([_flip, _pulse]),
                builder: (context, _) {
                  final t = Curves.easeInOutBack.transform(_flip.value.clamp(0.0, 1.0)).clamp(0.0, 1.0);
                  final angle = math.pi * (1 - t);
                  final showFront = angle < math.pi / 2;
                  final glow = (0.15 + 0.12 * _tier) * (showFront ? 1 : 0.3) * (0.8 + 0.2 * _pulse.value);

                  return Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: glow),
                          blurRadius: 60 + 20.0 * _tier,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0012)
                        ..rotateY(angle),
                      child: showFront
                          ? FishCardView(
                              scientificName: species?.scientificName ?? '',
                              primaryName: species?.names.primary(locale) ?? '',
                              secondaryName: species?.names.secondary(locale),
                              rarity: _rarity,
                              card: result.reveal?.card,
                              imageUrl: result.reveal?.card?.artUrl ?? species?.thumbnailUrl,
                              width: cardWidth,
                            )
                          : Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()..rotateY(math.pi),
                              child: const _CardBack(width: cardWidth),
                            ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: FdSpace.lg),
            FadeTransition(
              opacity: _flip,
              child: Text(
                result.isNewSpecies ? (_rarity?.name ?? '') : l.revealCollectedTimes(result.collectedCount),
                style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
            AnimatedBuilder(
              animation: _flip,
              builder: (_, _) => _flip.value < 1
                  ? Padding(
                      padding: const EdgeInsets.only(top: FdSpace.sm),
                      child: Text(l.revealTapToFlip, style: const TextStyle(color: FdColors.mist)),
                    )
                  : const SizedBox.shrink(),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  key: const Key('reveal.share'),
                  onPressed: () => context.push('/share', extra: _shareContent(locale)),
                  icon: const Icon(Icons.ios_share_rounded),
                  label: Text(l.share),
                ),
                const SizedBox(width: FdSpace.sm),
                TextButton.icon(
                  key: const Key('reveal.addDetails'),
                  onPressed: () => context.push('/encounters/${widget.args.result.encounter.id}/edit'),
                  icon: const Icon(Icons.edit_note_rounded),
                  label: Text(l.addDetails),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(FdSpace.lg),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(onPressed: () => context.go('/scan'), child: Text(l.scanAnother)),
                  ),
                  const SizedBox(width: FdSpace.md),
                  Expanded(
                    child: FilledButton(key: const Key('reveal.done'), onPressed: () => context.go('/dex'), child: Text(l.done)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardBack extends StatelessWidget {
  const _CardBack({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: AspectRatio(
      aspectRatio: 5 / 7,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(width * 0.06),
          gradient: const LinearGradient(
            colors: [FdColors.reef, FdColors.abyss, FdColors.current],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: FdColors.glow.withValues(alpha: 0.5), width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.waves_rounded, size: width * 0.3, color: FdColors.glow.withValues(alpha: 0.8)),
            const SizedBox(height: FdSpace.sm),
            Text(
              'FISHDEX',
              style: TextStyle(color: FdColors.foam, fontSize: width * 0.09, fontWeight: FontWeight.w900, letterSpacing: 4),
            ),
          ],
        ),
      ),
    ),
  );
}
