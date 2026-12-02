import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../design_system/tokens.dart';
import '../../../design_system/widgets/rarity_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../catalogue/data/catalogue_repository.dart';
import '../../catalogue/data/species.dart';

/// Catalogue search for when the AI's suggestions are wrong. Returns the picked species.
Future<SpeciesSummary?> showSpeciesPicker(BuildContext context) => showModalBottomSheet<SpeciesSummary>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => const FractionallySizedBox(heightFactor: 0.9, child: _SpeciesPicker()),
);

class _SpeciesPicker extends ConsumerStatefulWidget {
  const _SpeciesPicker();

  @override
  ConsumerState<_SpeciesPicker> createState() => _SpeciesPickerState();
}

class _SpeciesPickerState extends ConsumerState<_SpeciesPicker> {
  Timer? _debounce;
  String _query = '';
  Future<List<SpeciesSummary>>? _results;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _search(String q) {
    _query = q;
    setState(() => _results = ref.read(catalogueRepositoryProvider).search(SpeciesQuery(q: q.trim()), limit: 30).then((p) => p.items));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = ref.watch(localeCodeProvider);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(FdSpace.lg),
            child: TextField(
              key: const Key('picker.search'),
              autofocus: true,
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: l.searchHint),
              onChanged: (v) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 300), () => _search(v));
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<SpeciesSummary>>(
              future: _results,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(
                    child: TextButton(onPressed: () => _search(_query), child: Text(l.retry)),
                  );
                }
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final items = snap.data!;
                if (items.isEmpty) {
                  return Center(
                    child: Text(l.noSpeciesFound, style: const TextStyle(color: FdColors.mist)),
                  );
                }
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final s = items[i];
                    return ListTile(
                      key: Key('picker.species.${s.id}'),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: s.thumbnailUrl == null
                              ? const ColoredBox(
                                  color: FdColors.reef,
                                  child: Icon(Icons.set_meal_rounded, color: FdColors.mist),
                                )
                              : CachedNetworkImage(imageUrl: s.thumbnailUrl!, fit: BoxFit.cover),
                        ),
                      ),
                      title: Text(s.names.primary(locale)),
                      subtitle: Text(s.scientificName, style: const TextStyle(fontStyle: FontStyle.italic)),
                      trailing: RarityBadge(rarity: s.rarity, compact: true),
                      onTap: () => Navigator.of(context).pop(s),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
