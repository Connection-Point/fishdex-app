import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../design_system/tokens.dart';
import '../../../design_system/widgets/feedback.dart';
import '../../../design_system/widgets/fish_card_view.dart';
import '../../../design_system/widgets/rarity_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalogue/data/species.dart';
import '../../dex/dex_providers.dart';
import '../../journal/journal_providers.dart';
import '../data/scan_models.dart';
import '../scan_controller.dart';
import 'scan_home_screen.dart' show formatTime;
import 'scan_keys.dart';
import 'species_picker_sheet.dart';

/// Shows a scan while it's being identified, then the answer screen for its outcome/band.
class ScanResultScreen extends ConsumerStatefulWidget {
  const ScanResultScreen({super.key, required this.scanId});

  final String scanId;

  @override
  ConsumerState<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends ConsumerState<ScanResultScreen> {
  /// High band: the user said "no", so show every option instead of the single guess.
  bool _showAllOptions = false;
  bool _submitting = false;
  final _keys = IdempotencyKeys();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(scanResultProvider(widget.scanId));

    return Scaffold(
      appBar: AppBar(title: Text(l.navScan)),
      body: Stack(
        children: [
          switch (result) {
            AsyncData(:final value) => _body(context, value),
            AsyncError(:final error) => ErrorState(
              error: error,
              onRetry: () => ref.read(scanResultProvider(widget.scanId).notifier).refreshNow(),
            ),
            _ => const _Identifying(photo: null),
          },
          if (_submitting)
            const Positioned.fill(
              child: ColoredBox(
                color: Color(0x88040B16),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, ScanResult scan) {
    final l = AppLocalizations.of(context);

    if (scan.status.isActive) return _Identifying(photo: scan.photo?.url);

    return ListView(
      padding: const EdgeInsets.all(FdSpace.lg),
      children: [
        _PhotoHeader(url: scan.photo?.url ?? scan.thumb?.url),
        const SizedBox(height: FdSpace.lg),
        ...switch (scan.status) {
          ScanStatus.waitingCapacity => [
            _Message(
              key: const Key('result.waiting'),
              icon: Icons.hourglass_top_rounded,
              text: l.statusWaitingCapacity(scan.expectedAfter == null ? '—' : formatTime(context, scan.expectedAfter!)),
            ),
            const SizedBox(height: FdSpace.lg),
            OutlinedButton(onPressed: () => context.pop(), child: Text(l.done)),
          ],
          ScanStatus.failed || ScanStatus.timedOut || ScanStatus.rejected => [
            _Message(
              key: const Key('result.failed'),
              icon: Icons.error_outline_rounded,
              text: switch (scan.status) {
                ScanStatus.timedOut => l.statusTimedOut,
                ScanStatus.rejected => l.statusRejected,
                _ => l.statusFailed,
              },
            ),
            const SizedBox(height: FdSpace.lg),
            FilledButton(onPressed: () => context.go('/scan'), child: Text(l.scanAnother)),
          ],
          _ when scan.isConfirmed => [
            _Message(icon: Icons.check_circle_rounded, text: l.resultAlreadyConfirmed),
            const SizedBox(height: FdSpace.lg),
            FilledButton(
              key: const Key('result.continue'),
              onPressed: () => _openEncounter(scan.encounterId!),
              child: Text(l.resultContinue),
            ),
          ],
          _ => _completed(context, scan),
        },
      ],
    );
  }

  List<Widget> _completed(BuildContext context, ScanResult scan) {
    final l = AppLocalizations.of(context);
    final locale = ref.watch(localeCodeProvider);

    switch (scan.outcome) {
      case ScanOutcome.noFish:
        return [
          _Message(key: const Key('result.noFish'), icon: Icons.search_off_rounded, text: l.outcomeNoFish, hint: l.outcomeNoFishHint),
          const SizedBox(height: FdSpace.lg),
          FilledButton(onPressed: () => context.go('/scan'), child: Text(l.scanAnother)),
        ];
      case ScanOutcome.notInCatalogue || ScanOutcome.unknown || null:
        return [
          _Message(
            key: const Key('result.notInCatalogue'),
            icon: Icons.help_outline_rounded,
            text: l.outcomeNotInCatalogue,
            hint: l.outcomeNotInCatalogueHint,
          ),
          const SizedBox(height: FdSpace.lg),
          ..._fallbackActions(context, scan),
        ];
      case ScanOutcome.identified:
        break;
    }

    final guess = scan.preselected;
    if (guess != null && !_showAllOptions) {
      final s = guess.species;
      return [
        Text(
          l.resultHighQuestion,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: FdSpace.md),
        Center(
          child: FishCardView(
            key: const Key('result.guessCard'),
            scientificName: s.scientificName,
            primaryName: s.names.primary(locale),
            secondaryName: s.names.secondary(locale),
            rarity: s.rarity,
            imageUrl: s.thumbnailUrl,
            width: 220,
          ),
        ),
        const SizedBox(height: FdSpace.sm),
        Center(child: _BandChip(band: scan.band)),
        if (guess.reasons.isNotEmpty) ...[const SizedBox(height: FdSpace.md), _Reasons(guess.reasons)],
        const SizedBox(height: FdSpace.lg),
        FilledButton(key: const Key('result.yes'), onPressed: () => _confirm(ChooseSpecies(s.id)), child: Text(l.resultYes)),
        const SizedBox(height: FdSpace.sm),
        OutlinedButton(key: const Key('result.no'), onPressed: () => setState(() => _showAllOptions = true), child: Text(l.resultNo)),
      ];
    }

    return [
      Text(l.resultPickTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      const SizedBox(height: FdSpace.xs),
      Text(l.resultPickHint, style: const TextStyle(color: FdColors.mist)),
      const SizedBox(height: FdSpace.md),
      for (final c in scan.candidates) _CandidateTile(candidate: c, band: scan.band, onTap: () => _confirm(ChooseSpecies(c.species.id))),
      const SizedBox(height: FdSpace.md),
      ..._fallbackActions(context, scan),
    ];
  }

  List<Widget> _fallbackActions(BuildContext context, ScanResult scan) {
    final l = AppLocalizations.of(context);
    return [
      OutlinedButton.icon(
        key: const Key('result.search'),
        onPressed: () async {
          final picked = await showSpeciesPicker(context);
          if (picked != null) await _confirm(ChooseSpecies(picked.id));
        },
        icon: const Icon(Icons.search_rounded),
        label: Text(l.resultSearchCatalogue),
      ),
      const SizedBox(height: FdSpace.sm),
      Row(
        children: [
          if (scan.outcome == ScanOutcome.identified)
            Expanded(
              child: TextButton(
                key: const Key('result.notListed'),
                onPressed: () => _confirm(const NotListed()),
                child: Text(l.resultNotListed),
              ),
            ),
          Expanded(
            child: TextButton(key: const Key('result.unsure'), onPressed: () => _confirm(const Unsure()), child: Text(l.resultNotSure)),
          ),
        ],
      ),
    ];
  }

  Future<void> _confirm(ScanChoice choice) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final result = await ref
          .read(scanRepositoryProvider)
          .confirm(widget.scanId, choice, idempotencyKey: _keys.forAction('confirm:${choice.toJson()}'));
      ref
        ..invalidate(recentScansProvider)
        ..invalidate(journalListProvider)
        ..invalidate(dexBinderProvider);
      if (mounted) context.pushReplacement('/scan-decide', extra: result.encounter);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == 'already_confirmed') {
        ref.invalidate(scanResultProvider(widget.scanId));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _openEncounter(String encounterId) async {
    setState(() => _submitting = true);
    try {
      final encounter = await ref.read(scanRepositoryProvider).encounter(encounterId);
      if (mounted) context.pushReplacement('/scan-decide', extra: encounter);
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class _Identifying extends StatelessWidget {
  const _Identifying({required this.photo});

  final String? photo;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      key: const Key('result.identifying'),
      child: Padding(
        padding: const EdgeInsets.all(FdSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (photo != null) ...[_PhotoHeader(url: photo), const SizedBox(height: FdSpace.xl)],
            const CircularProgressIndicator(),
            const SizedBox(height: FdSpace.lg),
            Text(l.scanIdentifying, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: FdSpace.xs),
            Text(l.scanIdentifyingHint, style: const TextStyle(color: FdColors.mist)),
          ],
        ),
      ),
    );
  }
}

class _PhotoHeader extends StatelessWidget {
  const _PhotoHeader({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    if (url == null) return const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(FdRadius.card),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: CachedNetworkImage(
          imageUrl: url!,
          fit: BoxFit.cover,
          errorWidget: (_, _, _) => const ColoredBox(color: FdColors.reef, child: Icon(Icons.image_outlined, size: 48)),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({super.key, required this.icon, required this.text, this.hint});

  final IconData icon;
  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(icon, size: 48, color: FdColors.glow),
      const SizedBox(height: FdSpace.md),
      Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, height: 1.3),
      ),
      if (hint != null) ...[
        const SizedBox(height: FdSpace.sm),
        Text(
          hint!,
          textAlign: TextAlign.center,
          style: const TextStyle(color: FdColors.mist, height: 1.4),
        ),
      ],
    ],
  );
}

class _BandChip extends StatelessWidget {
  const _BandChip({required this.band});

  final ConfidenceBand? band;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (label, color) = switch (band) {
      ConfidenceBand.high => (l.bandHigh, FdColors.lagoon),
      ConfidenceBand.medium => (l.bandMedium, FdColors.gold),
      _ => (l.bandLow, FdColors.mist),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

class _Reasons extends StatelessWidget {
  const _Reasons(this.reasons);

  final List<String> reasons;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: FdSpace.xs,
    runSpacing: FdSpace.xs,
    children: [
      for (final r in reasons.take(4))
        Chip(
          visualDensity: VisualDensity.compact,
          avatar: const Icon(Icons.check_rounded, size: 14),
          label: Text(r, style: const TextStyle(fontSize: 12)),
        ),
    ],
  );
}

class _CandidateTile extends ConsumerWidget {
  const _CandidateTile({required this.candidate, required this.band, required this.onTap});

  final ScanCandidate candidate;
  final ConfidenceBand? band;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeCodeProvider);
    final SpeciesSummary s = candidate.species;

    return Card(
      margin: const EdgeInsets.only(bottom: FdSpace.sm),
      child: InkWell(
        key: Key('result.candidate.${s.id}'),
        borderRadius: BorderRadius.circular(FdRadius.card),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(FdSpace.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 64,
                  height: 72,
                  child: s.thumbnailUrl == null
                      ? const ColoredBox(
                          color: FdColors.reef,
                          child: Icon(Icons.set_meal_rounded, color: FdColors.mist),
                        )
                      : CachedNetworkImage(imageUrl: s.thumbnailUrl!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: FdSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: FdSpace.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(s.names.primary(locale), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        RarityBadge(rarity: s.rarity, compact: true),
                      ],
                    ),
                    if (s.names.secondary(locale) != null) Text(s.names.secondary(locale)!, style: const TextStyle(color: FdColors.sand)),
                    Text(
                      s.scientificName,
                      style: const TextStyle(color: FdColors.mist, fontStyle: FontStyle.italic, fontSize: 13),
                    ),
                    if (candidate.reasons.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: FdSpace.xs),
                        child: Text(candidate.reasons.take(3).join(' · '), style: const TextStyle(fontSize: 12, color: FdColors.mist)),
                      ),
                    if (candidate.lookalikeHint != null)
                      Padding(
                        padding: const EdgeInsets.only(top: FdSpace.xs),
                        child: Text('⚠ ${candidate.lookalikeHint!}', style: const TextStyle(fontSize: 12, color: FdColors.gold)),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: FdColors.mist),
            ],
          ),
        ),
      ),
    );
  }
}
