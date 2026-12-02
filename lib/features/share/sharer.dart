import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a finished picture to the phone's share sheet (Instagram Stories / Feed, WhatsApp, Drive…).
abstract class Sharer {
  /// Returns false when the user closed the share sheet without picking an app.
  Future<bool> shareImage(Uint8List png, {required String text});
}

class SystemSharer implements Sharer {
  @override
  Future<bool> shareImage(Uint8List png, {required String text}) async {
    final dir = Directory('${(await getTemporaryDirectory()).path}/share');
    await dir.create(recursive: true);
    // Clear older pictures so the cache doesn't grow.
    await for (final f in dir.list()) {
      if (f is File) await f.delete();
    }
    final file = File('${dir.path}/fishdex_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(png, flush: true);

    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: text,
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  }
}
