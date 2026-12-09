import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fishdex/app/app.dart';
import 'package:fishdex/app/providers.dart';
import 'package:fishdex/app/router.dart' show introEnabledProvider;
import 'package:fishdex/core/api/api_exception.dart';
import 'package:fishdex/core/storage/token_store.dart';
import 'package:fishdex/features/auth/data/app_user.dart';
import 'package:fishdex/features/auth/data/auth_repository.dart';
import 'package:fishdex/features/auth/data/google_auth.dart';
import 'package:fishdex/features/catalogue/data/catalogue_repository.dart';
import 'package:fishdex/features/catalogue/data/species.dart';
import 'package:fishdex/features/dex/data/dex_models.dart';
import 'package:fishdex/features/dex/data/dex_repository.dart';
import 'package:fishdex/features/dex/data/dex_seen_store.dart';
import 'package:fishdex/features/journal/data/journal_models.dart';
import 'package:fishdex/features/journal/data/journal_repository.dart';
import 'package:fishdex/features/journal/data/location_source.dart';
import 'package:fishdex/features/scan/data/pending_scan.dart';
import 'package:fishdex/features/scan/data/photo_source.dart';
import 'package:fishdex/features/scan/data/scan_models.dart';
import 'package:fishdex/features/scan/data/scan_repository.dart';
import 'package:fishdex/features/share/sharer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;

/// JSON captured from the real FishDex backend (see test/fixtures/README.md).
Map<String, dynamic> fixture(String name) => jsonDecode(File('test/fixtures/$name.json').readAsStringSync()) as Map<String, dynamic>;

AppUser fixtureUser({bool consented = false, String plan = 'free', Map<String, dynamic>? premium}) {
  final json = Map<String, dynamic>.from(fixture('me')['data'] as Map);
  json['beta_ai_consent'] = consented;
  json['plan'] = plan;
  json['premium'] = premium;
  return AppUser.fromJson(json);
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.restored, this.loginError});

  AppUser? restored;
  ApiException? loginError;
  AppUser? current;
  int consentCalls = 0;
  final calls = <String>[];

  @override
  Future<AppUser?> restoreSession() async => current = restored;

  @override
  Future<AppUser> login(String email, String password) async {
    calls.add('login:$email');
    if (loginError != null) throw loginError!;
    return current = fixtureUser();
  }

  @override
  Future<AppUser> register({
    required String email,
    required String password,
    required String displayName,
    required String handle,
    required String locale,
  }) async {
    calls.add('register:$handle');
    if (loginError != null) throw loginError!;
    return current = fixtureUser();
  }

  @override
  Future<AppUser> loginWithGoogle(String idToken) async => current = fixtureUser();

  @override
  Future<AppUser> me() async => current ?? fixtureUser();

  @override
  Future<AppUser> acceptAiConsent() async {
    consentCalls++;
    return current = fixtureUser(consented: true);
  }

  @override
  Future<AppUser> updateProfile(Map<String, dynamic> changes) async {
    final json = Map<String, dynamic>.from(fixture('me')['data'] as Map)..addAll(changes);
    return current = AppUser.fromJson(json);
  }

  @override
  Future<void> requestPasswordReset(String email) async => calls.add('reset:$email');

  @override
  Future<void> deleteAccount({String? password}) async => calls.add('delete');

  @override
  Future<void> logout() async => calls.add('logout');
}

class FakeGoogleAuth implements GoogleAuth {
  @override
  bool get isAvailable => false;
  @override
  Future<String?> signIn() async => null;
  @override
  Future<void> signOut() async {}
}

/// Serves the captured species list/detail fixtures, with simple client-side search.
class FixtureCatalogueRepository implements CatalogueRepository {
  final queries = <SpeciesQuery>[];

  @override
  Future<Page<SpeciesSummary>> search(SpeciesQuery query, {String? cursor, int limit = 20}) async {
    queries.add(query);
    final all = (fixture('species_list')['data'] as List).cast<Map<String, dynamic>>().map(SpeciesSummary.fromJson).toList()
      ..add(SpeciesDetail.fromJson(fixture('species_detail')['data'] as Map<String, dynamic>).summary);
    final q = query.q?.toLowerCase() ?? '';
    final items = all
        .where((s) => q.isEmpty || '${s.names.en} ${s.names.ms} ${s.scientificName}'.toLowerCase().contains(q))
        .where((s) => query.waterType == null || s.waterTypes.contains(query.waterType))
        .toList();
    return Page(items, null);
  }

  @override
  Future<SpeciesDetail> detail(String id) async => SpeciesDetail.fromJson(fixture('species_detail')['data'] as Map<String, dynamic>);

  @override
  Future<List<Family>> families() async => (fixture('families')['data'] as List).cast<Map<String, dynamic>>().map(Family.fromJson).toList();
}

/// Scan fixture with signed photo URLs removed (no network images in widget tests).
Map<String, dynamic> scanFixture(String name) {
  final data = Map<String, dynamic>.from(fixture(name)['data'] as Map);
  void strip(Map<String, dynamic> m) {
    m.remove('image');
    m.remove('photo');
    m.remove('photos');
  }

  strip(data);
  if (data['encounter'] is Map) strip(data['encounter'] as Map<String, dynamic>);
  return data;
}

class FakePhotoSource implements PhotoSource {
  bool cancel = false;
  int picks = 0;

  @override
  Future<PreparedPhoto?> pick(PhotoOrigin origin) async {
    picks++;
    if (cancel) return null;
    final file = File('${Directory.systemTemp.path}/fishdex_test_${DateTime.now().microsecondsSinceEpoch}.jpg')
      ..writeAsBytesSync([0xFF, 0xD8, 0xFF]);
    return PreparedPhoto(file.path, DateTime.utc(2026, 11, 27, 8));
  }
}

/// Scripted backend: set [scanAfterPoll] to the fixture the poll should return.
class FakeScanRepository implements ScanRepository {
  String scanAfterPoll = 'scan_high';
  ApiException? uploadError;
  final uploads = <String>[];
  final uploadTypes = <String>[];
  final confirmations = <Map<String, dynamic>>[];
  final decisions = <String>[];

  @override
  Future<ScanResult> upload(PendingScan scan) async {
    uploads.add(scan.idempotencyKey);
    uploadTypes.add(scan.encounterType);
    if (uploadError != null) throw uploadError!;
    return ScanResult.fromJson(scanFixture('scan_accepted'));
  }

  @override
  Future<ScanResult> get(String scanId) async => ScanResult.fromJson(scanFixture(scanAfterPoll));

  @override
  Future<List<ScanResult>> recent({int limit = 10}) async => [];

  @override
  Future<ConfirmationResult> confirm(String scanId, ScanChoice choice, {required String idempotencyKey}) async {
    confirmations.add(choice.toJson());
    return ConfirmationResult.fromJson(scanFixture(choice is Unsure ? 'confirmation_unsure' : 'confirmation'));
  }

  @override
  Future<Encounter> encounter(String encounterId) async =>
      Encounter.fromJson(scanFixture('confirmation')['encounter'] as Map<String, dynamic>);

  @override
  Future<DecisionResult> decide(String encounterId, String decision, {required String idempotencyKey}) async {
    decisions.add(decision);
    return DecisionResult.fromJson(scanFixture(decision == 'collect' ? 'decision_collect' : 'decision_release'));
  }
}

/// In-memory journal seeded from the captured encounter fixtures (photos stripped).
class FakeJournalRepository implements JournalRepository {
  FakeJournalRepository({bool empty = false}) {
    if (empty) return;
    final list = (fixture('encounter_list')['data'] as List).cast<Map<String, dynamic>>();
    final detail = Map<String, dynamic>.from(fixture('encounter_detail')['data'] as Map);
    for (final e in list) {
      final full = e['id'] == detail['id']
          ? detail
          : {
              ...e,
              'gear': {'rod': null, 'reel': null, 'lure': null},
              'notes': null,
              'location': null,
              'photos': <dynamic>[],
            };
      entries.add(
        Map<String, dynamic>.from(full)
          ..remove('photo')
          ..remove('photos'),
      );
    }
  }

  final entries = <Map<String, dynamic>>[];
  final listCalls = <JournalFilter>[];
  final updates = <Map<String, dynamic>>[];

  static const _catchOnly = ['weight_kg', 'length_cm', 'gear_rod', 'gear_reel', 'gear_lure'];

  @override
  Future<Page<JournalEntry>> list({JournalFilter filter = JournalFilter.all, String? cursor, int limit = 20}) async {
    listCalls.add(filter);
    final items = entries.where((e) => filter.apiType == null || e['encounter_type'] == filter.apiType);
    return Page(items.map((e) => JournalEntry.fromJson(Map<String, dynamic>.from(e)..remove('gear'))).toList(), null);
  }

  @override
  Future<JournalEntry> get(String id) async => JournalEntry.fromJson(_find(id));

  /// Unknown ids (e.g. an encounter just created by the scan flow) come from the scan fixtures.
  Map<String, dynamic> _find(String id) {
    final known = entries.where((e) => e['id'] == id).firstOrNull;
    if (known != null) return known;
    final scanned = Map<String, dynamic>.from(scanFixture('confirmation')['encounter'] as Map)
      ..['id'] = id
      ..['gear'] = {'rod': null, 'reel': null, 'lure': null};
    entries.add(scanned);
    return scanned;
  }

  @override
  Future<JournalEntry> update(String id, Map<String, dynamic> changes) async {
    updates.add(changes);
    final e = _find(id);
    final gear = Map<String, dynamic>.from(e['gear'] as Map);
    changes.forEach((k, v) {
      if (k.startsWith('gear_')) {
        gear[k.substring(5)] = v;
      } else if (k == 'time_of_day' || k == 'location_name' || k == 'notes' || k == 'encounter_type' || k == 'method') {
        e[k] = v;
      } else if (k == 'weight_kg' || k == 'length_cm') {
        e[k] = v;
      }
    });
    if (changes.containsKey('lat')) e['location'] = {'lat': changes['lat'], 'lng': changes['lng'], 'accuracy_m': changes['accuracy_m']};
    if (changes['clear_location'] == true) e['location'] = null;
    if (e['encounter_type'] == 'observation') {
      for (final k in _catchOnly) {
        if (k.startsWith('gear_')) {
          gear[k.substring(5)] = null;
        } else {
          e[k] = null;
        }
      }
      e['method'] = 'observation';
    }
    e['gear'] = gear;
    return JournalEntry.fromJson(e);
  }

  @override
  Future<GearSuggestions> gear() async => GearSuggestions.fromJson(fixture('encounter_gear')['data'] as Map<String, dynamic>);
}

class FakeLocationSource implements LocationSource {
  LocationProblem? problem;

  @override
  Future<GeoPin> current() async {
    if (problem != null) throw LocationException(problem!);
    return const GeoPin(4.5841, 101.0829, 8);
  }
}

/// Binder from the captured /collection fixture: #005 Giant snakehead collected, #006 Striped snakehead seen.
class FakeDexRepository implements DexRepository {
  FakeDexRepository({this.empty = false});

  final bool empty;
  final favorites = <String, bool>{};

  @override
  Future<DexPage> binder() async {
    final body = fixture('collection');
    if (empty) {
      final data = (body['data'] as List).cast<Map<String, dynamic>>().map((i) => {...i, 'state': 'unseen', 'collection': null}).toList();
      return DexPage.fromJson({
        ...body,
        'data': data,
        'meta': {...body['meta'] as Map<String, dynamic>, 'collected': 0, 'seen': 0},
      });
    }
    final data = (body['data'] as List).cast<Map<String, dynamic>>().map((i) {
      final id = (i['species'] as Map)['id'];
      final fav = favorites[id];
      if (fav == null || i['collection'] == null) return i;
      return {
        ...i,
        'collection': {...i['collection'] as Map<String, dynamic>, 'is_favorite': fav},
      };
    }).toList();
    return DexPage.fromJson({...body, 'data': data});
  }

  @override
  Future<DexCardDetail> card(String speciesId) async {
    for (final name in ['collection_entry', 'collection_seen_entry']) {
      final data = fixture(name)['data'] as Map<String, dynamic>;
      if ((data['species'] as Map)['id'] == speciesId) {
        final fav = favorites[speciesId];
        return DexCardDetail.fromJson(
          fav == null
              ? data
              : {
                  ...data,
                  'collection': {...data['collection'] as Map<String, dynamic>, 'is_favorite': fav},
                },
        );
      }
    }
    throw StateError('unknown species $speciesId');
  }

  @override
  Future<void> setFavorite(String speciesId, bool favorite) async => favorites[speciesId] = favorite;
}

class FakeSharer implements Sharer {
  final shared = <Uint8List>[];
  final texts = <String>[];

  @override
  Future<bool> shareImage(Uint8List png, {required String text}) async {
    shared.add(png);
    texts.add(text);
    return true;
  }
}

Future<void> pumpApp(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  CatalogueRepository? catalogue,
  ScanRepository? scans,
  PhotoSource? photos,
  PendingScanStore? pending,
  JournalRepository? journal,
  LocationSource? location,
  Sharer? sharer,
  DexRepository? dex,
  DexSeenStore? dexSeen,
  List<Uri>? openedUrls,
  bool intro = false,
  bool settle = true,
}) async {
  // Stops the looping foil animation so pumpAndSettle can settle.
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        tokenStoreProvider.overrideWithValue(MemoryTokenStore()),
        authRepositoryProvider.overrideWithValue(auth),
        googleAuthProvider.overrideWithValue(FakeGoogleAuth()),
        catalogueRepositoryProvider.overrideWithValue(catalogue ?? FixtureCatalogueRepository()),
        introEnabledProvider.overrideWithValue(intro),
        scanRepositoryProvider.overrideWithValue(scans ?? FakeScanRepository()),
        photoSourceProvider.overrideWithValue(photos ?? FakePhotoSource()),
        pendingScanStoreProvider.overrideWithValue(pending ?? MemoryPendingScanStore()),
        journalRepositoryProvider.overrideWithValue(journal ?? FakeJournalRepository()),
        locationSourceProvider.overrideWithValue(location ?? FakeLocationSource()),
        sharerProvider.overrideWithValue(sharer ?? FakeSharer()),
        urlOpenerProvider.overrideWithValue((uri) async {
          openedUrls?.add(uri);
          return true;
        }),
        dexRepositoryProvider.overrideWithValue(dex ?? FakeDexRepository()),
        dexSeenStoreProvider.overrideWithValue(dexSeen ?? MemoryDexSeenStore()),
      ],
      child: const FishDexApp(),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}
