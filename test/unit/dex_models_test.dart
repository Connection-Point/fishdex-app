import 'package:fishdex/features/catalogue/data/species.dart';
import 'package:fishdex/features/dex/data/dex_models.dart';
import 'package:fishdex/features/dex/dex_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  test('binder parses collected, seen and hidden slots', () {
    final page = DexPage.fromJson(fixture('collection'));
    expect(page.total, 21);
    expect(page.items, hasLength(21));
    expect(page.collected, 1);
    expect(page.seen, 1);
    expect(page.setName, contains('Series 1'));

    final toman = page.items.firstWhere((i) => i.card.number == '005');
    expect(toman.state, UserSpeciesState.collected);
    expect(toman.species?.names.en, 'Giant snakehead');
    expect(toman.summary?.bestWeightKg, 4.25);
    expect(toman.summary?.collectedCount, 1);
    expect(toman.rarity?.code, 'rare');

    final haruan = page.items.firstWhere((i) => i.card.number == '006');
    expect(haruan.seen, isTrue);
    expect(haruan.summary?.releasedCount, 1);

    final hidden = page.items.first;
    expect(hidden.unseen, isTrue);
    expect(hidden.species, isNull, reason: 'unseen cards reveal nothing but number, rarity and family');
    expect(hidden.family, 'Anabantidae');
    expect(hidden.speciesId, isNotEmpty);
  });

  test('card detail has bests and encounters', () {
    final d = DexCardDetail.fromJson(fixture('collection_entry')['data'] as Map<String, dynamic>);
    expect(d.summary.bestLengthCm, 71);
    expect(d.summary.firstCollectedAt, isNotNull);
    expect(d.summary.rarityAtCollection?.code, 'rare');
    expect(d.card?.number, '005');
    expect(d.encounters.single.locationName, 'Tasik Kenyir');
  });

  test('filters', () {
    final items = DexPage.fromJson(fixture('collection')).items;
    int count(DexFilter f) => items.where(f.matches).length;
    expect(count(const DexFilter()), 21);
    expect(count(const DexFilter(state: DexStateFilter.collected)), 1);
    expect(count(const DexFilter(state: DexStateFilter.seen)), 1);
    expect(count(const DexFilter(state: DexStateFilter.missing)), 19);
    expect(count(const DexFilter(rarity: 'rare')), greaterThanOrEqualTo(1));
    expect(count(const DexFilter(state: DexStateFilter.collected, rarity: 'common')), 0);
  });
}
