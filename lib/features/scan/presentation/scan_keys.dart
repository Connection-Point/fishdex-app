import 'package:uuid/uuid.dart';

/// One stable Idempotency-Key per action on a screen: tapping "Collect" twice (or retrying
/// after a dropped connection) re-sends the same key, so the server applies it only once.
/// A different action gets a different key.
class IdempotencyKeys {
  final _keys = <String, String>{};

  String forAction(String action) => _keys.putIfAbsent(action, () => const Uuid().v4());
}
