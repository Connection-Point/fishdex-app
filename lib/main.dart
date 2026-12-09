import 'dart:async';
import 'dart:io';

import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(_useHighRefreshRate());
  runApp(
    ProviderScope(
      // Screens show explicit retry buttons, so don't silently retry failed requests.
      retry: (_, _) => null,
      child: const FishDexApp(),
    ),
  );
}

/// Many Android phones (Xiaomi, OnePlus, Samsung…) run apps at 60 Hz unless the app asks for
/// the screen's fastest mode. This picks the highest refresh rate at the current resolution.
Future<void> _useHighRefreshRate() async {
  if (!Platform.isAndroid) return;
  try {
    await FlutterDisplayMode.setHighRefreshRate();
  } catch (_) {
    // Older Android or a phone that doesn't allow it: stay at the default rate.
  }
}
