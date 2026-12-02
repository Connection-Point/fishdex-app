import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../core/api/api_exception.dart';
import 'data/pending_scan.dart';
import 'data/photo_source.dart';
import 'data/scan_models.dart';

/// What happened when the user took/picked a photo.
sealed class ScanLaunch {
  const ScanLaunch();
}

class LaunchIdle extends ScanLaunch {
  const LaunchIdle();
}

class LaunchBusy extends ScanLaunch {
  const LaunchBusy({required this.uploading});
  final bool uploading;
}

/// Server accepted the photo: open the result screen.
class LaunchAccepted extends ScanLaunch {
  const LaunchAccepted(this.scanId);
  final String scanId;
}

/// Kept on the phone for later (offline, AI paused, quota used…).
class LaunchQueued extends ScanLaunch {
  const LaunchQueued(this.error);
  final ApiException error;
}

/// The server refused the photo itself; it was discarded.
class LaunchRejected extends ScanLaunch {
  const LaunchRejected(this.error);
  final ApiException error;
}

/// Errors that mean "try the same photo again later" rather than "this photo is bad".
bool isRetryable(ApiException e) =>
    e.isNetwork ||
    e.status >= 500 ||
    e.status == 429 ||
    e.status == 408 ||
    e.status == 409 || // request_in_progress
    e.code == 'ai_temporarily_unavailable' ||
    e.code == 'ai_consent_required';

final scanLauncherProvider = NotifierProvider<ScanLauncher, ScanLaunch>(ScanLauncher.new);

/// "I caught it" (`catch`) or "I saw it" (`observation`), chosen on the capture card.
final scanEntryTypeProvider = NotifierProvider<ScanEntryType, String>(ScanEntryType.new);

class ScanEntryType extends Notifier<String> {
  @override
  String build() => 'catch';

  void set(String type) => state = type == 'observation' ? 'observation' : 'catch';
}

class ScanLauncher extends Notifier<ScanLaunch> {
  @override
  ScanLaunch build() => const LaunchIdle();

  void reset() => state = const LaunchIdle();

  Future<void> start(PhotoOrigin origin) async {
    if (state is LaunchBusy) return;
    state = const LaunchBusy(uploading: false);

    final PreparedPhoto? photo;
    try {
      photo = await ref.read(photoSourceProvider).pick(origin);
    } catch (_) {
      state = LaunchRejected(ApiException(status: 0, code: 'photo_unavailable', message: 'Could not open that photo.'));
      return;
    }
    if (photo == null) {
      state = const LaunchIdle(); // user cancelled
      return;
    }

    // Queue first: if the app dies mid-upload, the photo is still on the phone.
    final pending = PendingScan(
      clientUuid: const Uuid().v4(),
      idempotencyKey: const Uuid().v4(),
      photoPath: photo.path,
      capturedAt: photo.takenAt,
      encounterType: ref.read(scanEntryTypeProvider),
    );
    final store = ref.read(pendingScanStoreProvider);
    await store.put(pending);

    state = const LaunchBusy(uploading: true);
    state = await _upload(pending);
    ref.invalidate(pendingScansProvider);
  }

  Future<ScanLaunch> _upload(PendingScan pending) async {
    final store = ref.read(pendingScanStoreProvider);
    try {
      final scan = await ref.read(scanRepositoryProvider).upload(pending);
      await store.remove(pending.clientUuid);
      ref.invalidate(recentScansProvider);
      return LaunchAccepted(scan.id);
    } on ApiException catch (e) {
      if (isRetryable(e)) {
        await store.put(pending.failed(e.code));
        return LaunchQueued(e);
      }
      await store.remove(pending.clientUuid);
      return LaunchRejected(e);
    }
  }
}

/// Photos saved on the phone that the server hasn't accepted yet.
final pendingScansProvider = AsyncNotifierProvider<PendingScansController, List<PendingScan>>(PendingScansController.new);

class PendingScansController extends AsyncNotifier<List<PendingScan>> {
  bool _syncing = false;

  @override
  Future<List<PendingScan>> build() => ref.read(pendingScanStoreProvider).all();

  /// Re-sends every queued photo. Idempotent: the server dedupes on client_uuid / Idempotency-Key.
  /// Returns how many the server accepted.
  Future<int> syncAll() async {
    if (_syncing) return 0;
    _syncing = true;
    var accepted = 0;
    final store = ref.read(pendingScanStoreProvider);
    try {
      for (final pending in await store.all()) {
        try {
          await ref.read(scanRepositoryProvider).upload(pending);
          await store.remove(pending.clientUuid);
          accepted++;
        } on ApiException catch (e) {
          if (isRetryable(e)) {
            await store.put(pending.failed(e.code));
            if (e.isNetwork) break; // still offline: don't hammer the rest
          } else {
            await store.remove(pending.clientUuid);
          }
        }
      }
    } finally {
      _syncing = false;
      state = AsyncData(await store.all());
      if (accepted > 0) ref.invalidate(recentScansProvider);
    }
    return accepted;
  }
}

/// The user's latest scans (to resume one after leaving the app).
final recentScansProvider = FutureProvider.autoDispose<List<ScanResult>>((ref) => ref.watch(scanRepositoryProvider).recent());

/// One scan, polled until it settles. On serverless hosting each poll also advances the AI step.
final scanResultProvider = AsyncNotifierProvider.autoDispose.family<ScanResultController, ScanResult, String>(ScanResultController.new);

class ScanResultController extends AsyncNotifier<ScanResult> {
  ScanResultController(this.scanId);

  final String scanId;
  Timer? _timer;
  int _polls = 0;

  /// ~3 minutes of polling at most; after that the user can tap retry.
  static const _maxPolls = 90;

  @override
  Future<ScanResult> build() async {
    ref.onDispose(() => _timer?.cancel());
    final result = await ref.read(scanRepositoryProvider).get(scanId);
    _schedule(result);
    return result;
  }

  Future<void> refreshNow() async {
    _timer?.cancel();
    _polls = 0;
    await _poll();
  }

  Future<void> _poll() async {
    try {
      final result = await ref.read(scanRepositoryProvider).get(scanId);
      if (!ref.mounted) return;
      state = AsyncData(result);
      _schedule(result);
    } catch (e, st) {
      if (!ref.mounted) return;
      state = AsyncError<ScanResult>(e, st);
    }
  }

  void _schedule(ScanResult r) {
    if (!r.status.isActive || ++_polls > _maxPolls) return;
    final ms = (r.pollAfterMs ?? 1500).clamp(1000, 5000);
    _timer = Timer(Duration(milliseconds: ms), _poll);
  }
}
