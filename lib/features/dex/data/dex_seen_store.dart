import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Remembers which collected cards the angler has already opened, so new ones get a "NEW" badge.
abstract class DexSeenStore {
  /// Null on first use (nothing saved yet).
  Future<Set<String>?> load();

  Future<void> save(Set<String> speciesIds);
}

class FileDexSeenStore implements DexSeenStore {
  FileDexSeenStore({Future<Directory> Function()? directory}) : _directory = directory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directory;

  Future<File> _file() async => File('${(await _directory()).path}/dex_seen.json');

  @override
  Future<Set<String>?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      return (jsonDecode(await file.readAsString()) as List).whereType<String>().toSet();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(Set<String> speciesIds) async => (await _file()).writeAsString(jsonEncode(speciesIds.toList()));
}

class MemoryDexSeenStore implements DexSeenStore {
  MemoryDexSeenStore([this.ids]);

  Set<String>? ids;

  @override
  Future<Set<String>?> load() async => ids == null ? null : Set.of(ids!);

  @override
  Future<void> save(Set<String> speciesIds) async => ids = Set.of(speciesIds);
}
