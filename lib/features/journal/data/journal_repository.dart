import '../../../core/api/api_client.dart';
import '../../catalogue/data/species.dart' show Page;
import 'journal_models.dart';

abstract class JournalRepository {
  /// Newest first.
  Future<Page<JournalEntry>> list({JournalFilter filter = JournalFilter.all, String? cursor, int limit = 20});

  Future<JournalEntry> get(String id);

  /// Partial update. A `null` value clears that field.
  Future<JournalEntry> update(String id, Map<String, dynamic> changes);

  Future<GearSuggestions> gear();
}

class ApiJournalRepository implements JournalRepository {
  ApiJournalRepository(this._api);

  final ApiClient _api;

  @override
  Future<Page<JournalEntry>> list({JournalFilter filter = JournalFilter.all, String? cursor, int limit = 20}) async {
    final body = await _api.get(
      '/encounters',
      query: {'limit': limit, if (filter.apiType != null) 'type': filter.apiType, 'cursor': ?cursor},
    );
    final items = (body['data'] as List).cast<Map<String, dynamic>>().map(JournalEntry.fromJson).toList();
    return Page(items, (body['meta'] as Map?)?['next_cursor'] as String?);
  }

  @override
  Future<JournalEntry> get(String id) async => JournalEntry.fromJson((await _api.get('/encounters/$id'))['data'] as Map<String, dynamic>);

  @override
  Future<JournalEntry> update(String id, Map<String, dynamic> changes) async =>
      JournalEntry.fromJson((await _api.patch('/encounters/$id', data: changes))['data'] as Map<String, dynamic>);

  @override
  Future<GearSuggestions> gear() async => GearSuggestions.fromJson((await _api.get('/encounters/gear'))['data'] as Map<String, dynamic>);
}
