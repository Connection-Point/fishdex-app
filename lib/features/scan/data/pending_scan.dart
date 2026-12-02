import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../core/api/json.dart';

/// A photo waiting to be uploaded (no signal, AI paused, quota used up…).
///
/// [clientUuid] and [idempotencyKey] are fixed when the photo is taken, so re-sending
/// it later can never create a second scan on the server.
class PendingScan {
  const PendingScan({
    required this.clientUuid,
    required this.idempotencyKey,
    required this.photoPath,
    required this.capturedAt,
    this.encounterType = 'catch',
    this.attempts = 0,
    this.lastErrorCode,
  });

  final String clientUuid;
  final String idempotencyKey;
  final String photoPath;
  final DateTime capturedAt;

  /// `catch` or `observation`, chosen before taking the photo.
  final String encounterType;
  final int attempts;
  final String? lastErrorCode;

  PendingScan failed(String code) => PendingScan(
    clientUuid: clientUuid,
    idempotencyKey: idempotencyKey,
    photoPath: photoPath,
    capturedAt: capturedAt,
    encounterType: encounterType,
    attempts: attempts + 1,
    lastErrorCode: code,
  );

  Json toJson() => {
    'client_uuid': clientUuid,
    'idempotency_key': idempotencyKey,
    'photo_path': photoPath,
    'captured_at': capturedAt.toUtc().toIso8601String(),
    'encounter_type': encounterType,
    'attempts': attempts,
    'last_error_code': lastErrorCode,
  };

  factory PendingScan.fromJson(Json j) => PendingScan(
    clientUuid: j.str('client_uuid'),
    idempotencyKey: j.str('idempotency_key'),
    photoPath: j.str('photo_path'),
    capturedAt: j.date('captured_at') ?? DateTime.now(),
    encounterType: j.str('encounter_type', 'catch'),
    attempts: j.integer('attempts'),
    lastErrorCode: j.strOrNull('last_error_code'),
  );
}

/// Local queue of photos not yet accepted by the server.
abstract class PendingScanStore {
  Future<List<PendingScan>> all();
  Future<void> put(PendingScan scan);

  /// Removes the entry and, when [deletePhoto], its local photo file.
  Future<void> remove(String clientUuid, {bool deletePhoto = true});
}

/// Persists the queue as a small JSON file in the app's private documents folder.
class FilePendingScanStore implements PendingScanStore {
  FilePendingScanStore({Future<Directory> Function()? directory}) : _directory = directory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directory;

  Future<File> _file() async => File('${(await _directory()).path}/pending_scans.json');

  /// Folder for queued photos (kept until the server has them).
  Future<Directory> photoDir() async => Directory('${(await _directory()).path}/scan_photos').create(recursive: true);

  @override
  Future<List<PendingScan>> all() async {
    final file = await _file();
    if (!await file.exists()) return [];
    try {
      final list = jsonDecode(await file.readAsString()) as List;
      return list.whereType<Map>().map((e) => PendingScan.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return []; // corrupt file: start clean rather than crash the scan tab
    }
  }

  @override
  Future<void> put(PendingScan scan) async {
    final items = (await all()).where((s) => s.clientUuid != scan.clientUuid).toList()..add(scan);
    await _write(items);
  }

  @override
  Future<void> remove(String clientUuid, {bool deletePhoto = true}) async {
    final items = await all();
    for (final s in items.where((s) => s.clientUuid == clientUuid)) {
      if (deletePhoto) {
        final photo = File(s.photoPath);
        if (await photo.exists()) await photo.delete();
      }
    }
    await _write(items.where((s) => s.clientUuid != clientUuid).toList());
  }

  Future<void> _write(List<PendingScan> items) async {
    final file = await _file();
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(jsonEncode(items.map((s) => s.toJson()).toList()), flush: true);
    await tmp.rename(file.path); // atomic replace
  }
}

class MemoryPendingScanStore implements PendingScanStore {
  final items = <PendingScan>[];

  @override
  Future<List<PendingScan>> all() async => List.of(items);

  @override
  Future<void> put(PendingScan scan) async {
    items
      ..removeWhere((s) => s.clientUuid == scan.clientUuid)
      ..add(scan);
  }

  @override
  Future<void> remove(String clientUuid, {bool deletePhoto = true}) async => items.removeWhere((s) => s.clientUuid == clientUuid);
}
