import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';

/// Bottom navigation: FishDex · Scan · Journal · Catalogue · Profile.
///
/// Android back button: pages inside a tab pop first (handled by each tab's own navigator).
/// On a tab's first page, back returns to the tab you came from, then to FishDex; on FishDex
/// it asks for a second press before leaving the app.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  /// Coming back to the app refreshes the profile, so Premium bought on the website and the
  /// daily scan count show up without signing in again.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(onResume: _refreshUser);
  DateTime _lastRefresh = DateTime.now();

  void _refreshUser() {
    if (DateTime.now().difference(_lastRefresh) < const Duration(seconds: 30)) return;
    _lastRefresh = DateTime.now();
    ref.read(authControllerProvider.notifier).refreshUser().catchError((Object _) {});
  }

  @override
  void initState() {
    super.initState();
    _lifecycle; // start listening
  }

  /// Tabs visited before the current one, most recent last (each tab once).
  final _history = <int>[];
  bool _navigatingBack = false;

  /// Running while the "press back again to exit" hint is showing.
  Timer? _exitArmed;

  static const _exitWindow = Duration(seconds: 2);

  @override
  void didUpdateWidget(HomeShell old) {
    super.didUpdateWidget(old);
    final from = old.shell.currentIndex;
    final to = widget.shell.currentIndex;
    if (from == to) return;
    _history.remove(to);
    if (!_navigatingBack) {
      _history
        ..remove(from)
        ..add(from);
    }
    _navigatingBack = false;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _exitArmed?.cancel();
    super.dispose();
  }

  void _goTo(int index, {bool back = false}) {
    _navigatingBack = back;
    widget.shell.goBranch(index, initialLocation: index == widget.shell.currentIndex);
  }

  void _onBack() {
    final current = widget.shell.currentIndex;
    if (_history.isNotEmpty) {
      _goTo(_history.removeLast(), back: true);
      return;
    }
    if (current != 0) {
      _goTo(0, back: true);
      return;
    }

    if (_exitArmed?.isActive ?? false) {
      SystemNavigator.pop();
      return;
    }
    _exitArmed = Timer(_exitWindow, () {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).pressBackAgainToExit), duration: _exitWindow));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shell = widget.shell;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _goTo,
          destinations: [
            NavigationDestination(icon: const Icon(Icons.style_outlined), selectedIcon: const Icon(Icons.style_rounded), label: l.navDex),
            NavigationDestination(
              icon: const Icon(Icons.center_focus_weak_rounded),
              selectedIcon: const Icon(Icons.center_focus_strong_rounded),
              label: l.navScan,
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book_rounded),
              label: l.navJournal,
            ),
            NavigationDestination(
              icon: const Icon(Icons.travel_explore_outlined),
              selectedIcon: const Icon(Icons.travel_explore_rounded),
              label: l.navCatalogue,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline_rounded),
              selectedIcon: const Icon(Icons.person_rounded),
              label: l.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}
