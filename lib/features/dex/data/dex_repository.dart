import '../../../core/api/api_client.dart';
import 'dex_models.dart';

abstract class DexRepository {
  /// Every card in the active set, in card-number order, with the angler's state.
  Future<DexPage> binder();

  /// One seen or collected species with its encounters.
  Future<DexCardDetail> card(String speciesId);

  Future<void> setFavorite(String speciesId, bool favorite);
}

class ApiDexRepository implements DexRepository {
  ApiDexRepository(this._api);

  final ApiClient _api;

  @override
  Future<DexPage> binder() async => DexPage.fromJson(await _api.get('/collection'));

  @override
  Future<DexCardDetail> card(String speciesId) async =>
      DexCardDetail.fromJson((await _api.get('/collection/$speciesId'))['data'] as Map<String, dynamic>);

  @override
  Future<void> setFavorite(String speciesId, bool favorite) => _api.patch('/collection/$speciesId', data: {'is_favorite': favorite});
}
