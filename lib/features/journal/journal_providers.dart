import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'data/journal_models.dart';

/// All / Catches / Sightings on the timeline.
final journalFilterProvider = NotifierProvider<JournalFilterController, JournalFilter>(JournalFilterController.new);

class JournalFilterController extends Notifier<JournalFilter> {
  @override
  JournalFilter build() => JournalFilter.all;

  void set(JournalFilter filter) => state = filter;
}

class JournalListState {
  const JournalListState({this.items = const [], this.nextCursor, this.loadingMore = false, this.loadMoreError});

  final List<JournalEntry> items;
  final String? nextCursor;
  final bool loadingMore;
  final Object? loadMoreError;

  bool get hasMore => nextCursor != null;
}

/// Newest-first timeline, cursor-paginated; reloads when the filter changes.
final journalListProvider = AsyncNotifierProvider<JournalListController, JournalListState>(JournalListController.new);

class JournalListController extends AsyncNotifier<JournalListState> {
  @override
  Future<JournalListState> build() async {
    final filter = ref.watch(journalFilterProvider);
    final page = await ref.watch(journalRepositoryProvider).list(filter: filter);
    return JournalListState(items: page.items, nextCursor: page.nextCursor);
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.loadingMore) return;

    state = AsyncData(JournalListState(items: current.items, nextCursor: current.nextCursor, loadingMore: true));
    try {
      final page = await ref.read(journalRepositoryProvider).list(filter: ref.read(journalFilterProvider), cursor: current.nextCursor);
      state = AsyncData(JournalListState(items: [...current.items, ...page.items], nextCursor: page.nextCursor));
    } catch (e) {
      state = AsyncData(JournalListState(items: current.items, nextCursor: current.nextCursor, loadMoreError: e));
    }
  }
}

/// One entry with its full details (gear, notes, photos).
final journalEntryProvider = FutureProvider.autoDispose.family<JournalEntry, String>(
  (ref, id) => ref.watch(journalRepositoryProvider).get(id),
);

/// The angler's own gear, for autocomplete.
final gearSuggestionsProvider = FutureProvider.autoDispose<GearSuggestions>((ref) => ref.watch(journalRepositoryProvider).gear());
