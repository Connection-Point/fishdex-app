import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/api/api_client.dart';
import '../core/storage/token_store.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/data/google_auth.dart';
import '../features/catalogue/data/catalogue_repository.dart';
import '../features/config/remote_config.dart';
import '../features/dex/data/dex_repository.dart';
import '../features/dex/data/dex_seen_store.dart';
import '../features/journal/data/journal_repository.dart';
import '../features/journal/data/location_source.dart';
import '../features/scan/data/pending_scan.dart';
import '../features/scan/data/photo_source.dart';
import '../features/scan/data/scan_repository.dart';
import '../features/share/sharer.dart';

/// Composition root. Tests override these with fakes.
final tokenStoreProvider = Provider<TokenStore>((ref) => SecureTokenStore());

/// UI language: 'en' or 'ms'. Initialised from the device, then from the user profile.
final localeCodeProvider = NotifierProvider<LocaleCode, String>(LocaleCode.new);

class LocaleCode extends Notifier<String> {
  @override
  String build() => 'en';

  void set(String code) => state = (code == 'ms') ? 'ms' : 'en';
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(tokens: ref.watch(tokenStoreProvider));
  ref.listen(localeCodeProvider, (_, next) => client.localeCode = next, fireImmediately: true);
  return client;
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiAuthRepository(ref.watch(apiClientProvider), ref.watch(tokenStoreProvider)),
);

final googleAuthProvider = Provider<GoogleAuth>((ref) => PluginGoogleAuth());

final catalogueRepositoryProvider = Provider<CatalogueRepository>((ref) => ApiCatalogueRepository(ref.watch(apiClientProvider)));

final remoteConfigProvider = FutureProvider<RemoteConfig>((ref) async {
  final body = await ref.watch(apiClientProvider).get('/app/config');
  return RemoteConfig.fromJson(body['data'] as Map<String, dynamic>);
});

final scanRepositoryProvider = Provider<ScanRepository>((ref) => ApiScanRepository(ref.watch(apiClientProvider)));

final photoSourceProvider = Provider<PhotoSource>((ref) => DevicePhotoSource());

final pendingScanStoreProvider = Provider<PendingScanStore>((ref) => FilePendingScanStore());

final journalRepositoryProvider = Provider<JournalRepository>((ref) => ApiJournalRepository(ref.watch(apiClientProvider)));

final locationSourceProvider = Provider<LocationSource>((ref) => DeviceLocationSource());

final sharerProvider = Provider<Sharer>((ref) => SystemSharer());

final dexRepositoryProvider = Provider<DexRepository>((ref) => ApiDexRepository(ref.watch(apiClientProvider)));

final dexSeenStoreProvider = Provider<DexSeenStore>((ref) => FileDexSeenStore());

/// Opens a web page in the phone's browser. Replaced in tests.
final urlOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);
