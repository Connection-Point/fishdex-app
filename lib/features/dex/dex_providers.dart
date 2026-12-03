import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'data/dex_models.dart';

/// The binder: every card in the active set.
final dexBinderProvider = AsyncNotifierProvider<DexBinderController, DexPage>(DexBinderController.new);

class DexBinderController extends AsyncNotifier<DexPage> {
  @override
  Future<DexPage> build() => ref.watch(dexRepositoryProvider).binder();
}

enum DexStateFilter { all, collected, seen, missing }

class DexFilter {
  const DexFilter({this.state = DexStateFilter.all, this.rarity});

  final DexStateFilter state;

  /// Rarity code, or null for any.
  final String? rarity;

  bool matches(DexItem i) {
    final stateOk = switch (state) {
      DexStateFilter.all => true,
      DexStateFilter.collected => i.collected,
      DexStateFilter.seen => i.seen,
      DexStateFilter.missing => i.unseen,
    };
    return stateOk && (rarity == null || i.rarity?.code == rarity);
  }
}

final dexFilterProvider = NotifierProvider<DexFilterController, DexFilter>(DexFilterController.new);

class DexFilterController extends Notifier<DexFilter> {
  @override
  DexFilter build() => const DexFilter();

  void setState(DexStateFilter s) => state = DexFilter(state: s, rarity: state.rarity);

  /// Tapping the selected rarity again clears it.
  void toggleRarity(String code) => state = DexFilter(state: state.state, rarity: state.rarity == code ? null : code);
}

/// Collected cards the angler has already opened. Anything collected and not in here is "NEW".
final dexOpenedProvider = AsyncNotifierProvider<DexOpenedController, Set<String>>(DexOpenedController.new);

class DexOpenedController extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final store = ref.watch(dexSeenStoreProvider);
    final stored = await store.load();
    if (stored != null) return stored;

    // First time: everything already in the binder counts as opened, so nothing old shows as NEW.
    final page = await ref.read(dexBinderProvider.future);
    final opened = page.items.where((i) => i.collected).map((i) => i.speciesId).toSet();
    await store.save(opened);
    return opened;
  }

  Future<void> markOpened(String speciesId) async {
    final current = await future;
    if (current.contains(speciesId)) return;
    final next = {...current, speciesId};
    state = AsyncData(next);
    await ref.read(dexSeenStoreProvider).save(next);
  }
}

/// One card's detail page.
final dexCardProvider = FutureProvider.autoDispose.family<DexCardDetail, String>(
  (ref, speciesId) => ref.watch(dexRepositoryProvider).card(speciesId),
);
