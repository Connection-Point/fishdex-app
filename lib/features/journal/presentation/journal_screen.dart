import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/tokens.dart';
import '../../../design_system/widgets/feedback.dart';
import '../../../l10n/app_localizations.dart';
import '../data/journal_models.dart';
import '../journal_providers.dart';
import 'entry_image.dart';
import 'journal_format.dart';

/// Journal tab: every fish caught or seen, as a vertical timeline (newest first).
/// Photos alternate left and right of a centre line, grouped under month headers.
class JournalScreen extends ConsumerWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final filter = ref.watch(journalFilterProvider);
    final list = ref.watch(journalListProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.navJournal)),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(FdSpace.lg, 0, FdSpace.lg, FdSpace.sm),
            child: Row(
              children: [
                for (final f in JournalFilter.values) ...[
                  ChoiceChip(
                    key: Key('journal.filter.${f.name}'),
                    label: Text(switch (f) {
                      JournalFilter.all => l.filterAll,
                      JournalFilter.catches => l.journalFilterCatches,
                      JournalFilter.sightings => l.journalFilterSightings,
                    }),
                    selected: filter == f,
                    onSelected: (_) => ref.read(journalFilterProvider.notifier).set(f),
                  ),
                  const SizedBox(width: FdSpace.sm),
                ],
              ],
            ),
          ),
          Expanded(
            child: AsyncValueView(
              value: list,
              onRetry: () => ref.invalidate(journalListProvider),
              data: (state) => state.items.isEmpty
                  ? EmptyState(
                      icon: Icons.menu_book_outlined,
                      message: filter == JournalFilter.all ? l.journalEmpty : l.journalEmptyFiltered,
                      action: filter == JournalFilter.all
                          ? FilledButton.icon(
                              onPressed: () => context.go('/scan'),
                              icon: const Icon(Icons.center_focus_strong_rounded),
                              label: Text(l.navScan),
                            )
                          : null,
                    )
                  : _Timeline(state: state),
            ),
          ),
        ],
      ),
    );
  }
}

sealed class _Row {}

class _MonthRow extends _Row {
  _MonthRow(this.month);
  final DateTime month;
}

class _EntryRow extends _Row {
  _EntryRow(this.entry, this.photoLeft);
  final JournalEntry entry;
  final bool photoLeft;
}

class _Timeline extends ConsumerWidget {
  const _Timeline({required this.state});

  final JournalListState state;

  List<_Row> _rows() {
    final rows = <_Row>[];
    DateTime? month;
    var i = 0;
    for (final e in state.items) {
      final at = e.caughtAt?.toLocal();
      final m = at == null ? null : DateTime(at.year, at.month);
      if (m != null && m != month) {
        rows.add(_MonthRow(m));
        month = m;
      }
      rows.add(_EntryRow(e, i.isEven));
      i++;
    }
    return rows;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = _rows();
    final controller = ref.read(journalListProvider.notifier);
    final l = AppLocalizations.of(context);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(journalListProvider);
        await ref.read(journalListProvider.future);
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 600) controller.loadMore();
          return false;
        },
        child: ListView.builder(
          key: const Key('journal.timeline'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: FdSpace.xxl),
          itemCount: rows.length + 1,
          itemBuilder: (context, index) {
            if (index == rows.length) {
              if (state.loadingMore) {
                return const Padding(
                  padding: EdgeInsets.all(FdSpace.lg),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (state.loadMoreError != null) {
                return Center(
                  child: TextButton.icon(onPressed: controller.loadMore, icon: const Icon(Icons.refresh_rounded), label: Text(l.retry)),
                );
              }
              return const _TimelineEnd();
            }
            return switch (rows[index]) {
              _MonthRow(:final month) => _MonthHeader(month: month),
              _EntryRow(:final entry, :final photoLeft) => _TimelineEntry(entry: entry, photoLeft: photoLeft),
            };
          },
        ),
      ),
    );
  }
}

/// Vertical centre line behind a row.
class _Spine extends StatelessWidget {
  const _Spine({required this.child, this.fadeOut = false});

  final Widget child;
  final bool fadeOut;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: Center(
          child: Container(
            width: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: fadeOut ? [FdColors.current, FdColors.current.withValues(alpha: 0)] : [FdColors.current, FdColors.current],
              ),
            ),
          ),
        ),
      ),
      child,
    ],
  );
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    return _Spine(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: FdSpace.md),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: FdSpace.lg, vertical: 6),
            decoration: BoxDecoration(
              color: FdColors.deep,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: FdColors.lagoon.withValues(alpha: 0.6)),
            ),
            child: Text(
              DateFormat.yMMMM(locale).format(month),
              style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.3, color: FdColors.sand),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimelineEnd extends StatelessWidget {
  const _TimelineEnd();

  @override
  Widget build(BuildContext context) => const SizedBox(height: 48, child: _Spine(fadeOut: true, child: SizedBox.expand()));
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.entry, required this.photoLeft});

  final JournalEntry entry;
  final bool photoLeft;

  @override
  Widget build(BuildContext context) {
    final r = entry.species?.rarity;
    final accent = r == null ? FdColors.lagoon : FdColors.fromHex(r.colorHex, fallback: FdColors.rarity[r.code] ?? FdColors.lagoon);

    final photo = _Bubble(entry: entry, accent: accent, towardsRight: photoLeft);
    final text = _EntryText(entry: entry, alignEnd: !photoLeft);

    return InkWell(
      key: Key('journal.entry.${entry.id}'),
      onTap: () => context.push('/journal/${entry.id}'),
      child: _Spine(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: FdSpace.md),
          child: Row(
            children: [
              Expanded(child: photoLeft ? photo : text),
              _Dot(color: accent, isCatch: entry.isCatch),
              Expanded(child: photoLeft ? text : photo),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.isCatch});

  final Color color;
  final bool isCatch;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 32,
    child: Center(
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isCatch ? color : FdColors.abyss,
          border: Border.all(color: color, width: 3),
          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 8)],
        ),
      ),
    ),
  );
}

/// Round photo with soft circles behind it, offset away from the centre line.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.entry, required this.accent, required this.towardsRight});

  final JournalEntry entry;
  final Color accent;

  /// Photo sits left of the line, so it hugs the line on its right side.
  final bool towardsRight;

  @override
  Widget build(BuildContext context) {
    const size = 112.0;
    final away = towardsRight ? -1.0 : 1.0; // direction pointing away from the line
    return Align(
      alignment: towardsRight ? Alignment.centerRight : Alignment.centerLeft,
      child: SizedBox(
        width: size + 30,
        height: size + 16,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: Offset(away * 16, -6),
              child: Container(
                width: size * 1.05,
                height: size * 1.05,
                decoration: BoxDecoration(shape: BoxShape.circle, color: accent.withValues(alpha: 0.16)),
              ),
            ),
            Transform.translate(
              offset: Offset(-away * 30, 40),
              child: Container(
                width: size * 0.42,
                height: size * 0.42,
                decoration: BoxDecoration(shape: BoxShape.circle, color: FdColors.glow.withValues(alpha: 0.10)),
              ),
            ),
            Container(
              width: size,
              height: size,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: FdColors.deep,
                border: Border.all(color: accent.withValues(alpha: 0.8), width: 2),
              ),
              child: ClipOval(child: EntryImage(entry: entry)),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryText extends StatelessWidget {
  const _EntryText({required this.entry, required this.alignEnd});

  final JournalEntry entry;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final align = alignEnd ? TextAlign.right : TextAlign.left;
    final measures = [
      if (entry.weightKg != null) '${trimNumber(entry.weightKg!)} kg',
      if (entry.lengthCm != null) '${trimNumber(entry.lengthCm!)} cm',
    ].join(' · ');

    return Padding(
      padding: EdgeInsets.only(left: alignEnd ? 0 : FdSpace.xs, right: alignEnd ? FdSpace.xs : 0),
      child: Column(
        crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            entryWhen(context, entry, withYear: false),
            textAlign: align,
            style: const TextStyle(color: FdColors.glow, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.3),
          ),
          const SizedBox(height: 2),
          Text(
            entryName(context, entry),
            textAlign: align,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.2),
          ),
          if (measures.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              measures,
              textAlign: align,
              style: const TextStyle(color: FdColors.sand, fontWeight: FontWeight.w600),
            ),
          ],
          if (entry.locationName != null) ...[
            const SizedBox(height: 2),
            Text(
              entry.locationName!,
              textAlign: align,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: FdColors.mist, fontSize: 13),
            ),
          ],
          const SizedBox(height: FdSpace.xs),
          _TypePill(isCatch: entry.isCatch, label: entry.isCatch ? l.typeCaught : l.typeSeen),
        ],
      ),
    );
  }
}

class _TypePill extends StatelessWidget {
  const _TypePill({required this.isCatch, required this.label});

  final bool isCatch;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(99),
      color: (isCatch ? FdColors.lagoon : FdColors.mist).withValues(alpha: 0.15),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(isCatch ? Icons.phishing_rounded : Icons.visibility_outlined, size: 13, color: isCatch ? FdColors.lagoon : FdColors.mist),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isCatch ? FdColors.lagoon : FdColors.mist),
        ),
      ],
    ),
  );
}
