import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/widgets/logo_intro.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/presentation/ai_consent_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/catalogue/presentation/species_detail_screen.dart';
import '../features/catalogue/presentation/species_list_screen.dart';
import '../features/dex/presentation/dex_card_screen.dart';
import '../features/dex/presentation/dex_screen.dart';
import '../features/journal/presentation/entry_detail_screen.dart';
import '../features/journal/presentation/entry_edit_screen.dart';
import '../features/journal/presentation/journal_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/scan/data/scan_models.dart';
import '../features/scan/presentation/decision_screen.dart';
import '../features/scan/presentation/reveal_screen.dart';
import '../features/scan/presentation/scan_home_screen.dart';
import '../features/scan/presentation/scan_result_screen.dart';
import '../features/share/share_models.dart';
import '../features/share/share_screen.dart';
import '../features/shell/home_shell.dart';

/// Whether the startup logo intro plays (tests turn it off).
final introEnabledProvider = Provider<bool>((ref) => true);

/// True once the startup intro has finished (or was skipped / disabled).
final introPlayedProvider = NotifierProvider<IntroPlayed, bool>(IntroPlayed.new);

class IntroPlayed extends Notifier<bool> {
  @override
  bool build() => !ref.read(introEnabledProvider);

  void done() => state = true;
}

/// Routes + auth redirect. The router re-evaluates whenever the session changes.
final routerProvider = Provider<GoRouter>((ref) {
  // Only sign-in *status* changes re-run redirects. Profile updates (consent, language)
  // must not rebuild the navigation stack, or in-flight pushes/pops get lost.
  final session = ValueNotifier<AuthStatus>(ref.read(authControllerProvider).status);
  ref.listen(authControllerProvider, (_, next) => session.value = next.status);
  ref.onDispose(session.dispose);
  // Hold on the splash route until the logo intro has played.
  final intro = ValueNotifier<bool>(ref.read(introPlayedProvider));
  ref.listen(introPlayedProvider, (_, next) => intro.value = next);
  ref.onDispose(intro.dispose);

  const publicPaths = {'/login', '/register'};

  return GoRouter(
    initialLocation: '/dex',
    refreshListenable: Listenable.merge([session, intro]),
    redirect: (context, state) {
      final status = session.value;
      final path = state.matchedLocation;

      if (status == AuthStatus.unknown || !intro.value) return path == '/splash' ? null : '/splash';
      if (status == AuthStatus.signedOut) return publicPaths.contains(path) ? null : '/login';
      if (publicPaths.contains(path) || path == '/splash') return '/dex';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const _Splash()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/consent', builder: (_, _) => const AiConsentScreen()),
      // Scan flow runs full-screen above the tabs.
      GoRoute(
        path: '/scan-result/:id',
        builder: (_, state) => ScanResultScreen(scanId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/scan-decide',
        redirect: (_, state) => state.extra is Encounter ? null : '/scan',
        builder: (_, state) => DecisionScreen(encounter: state.extra! as Encounter),
      ),
      GoRoute(
        path: '/scan-reveal',
        redirect: (_, state) => state.extra is RevealArgs ? null : '/dex',
        builder: (_, state) => RevealScreen(args: state.extra! as RevealArgs),
      ),
      // Journal: edit form and photo viewer also run full-screen.
      GoRoute(
        path: '/encounters/:id/edit',
        builder: (_, state) => EntryEditScreen(entryId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/photo-viewer',
        redirect: (_, state) => state.extra is PhotoViewerArgs ? null : '/journal',
        builder: (_, state) => PhotoViewerScreen(args: state.extra! as PhotoViewerArgs),
      ),
      GoRoute(
        path: '/share',
        redirect: (_, state) => state.extra is ShareContent ? null : '/journal',
        builder: (_, state) => ShareScreen(content: state.extra! as ShareContent),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dex',
                builder: (_, _) => const DexScreen(),
                routes: [
                  GoRoute(
                    path: ':speciesId',
                    builder: (_, state) => DexCardScreen(speciesId: state.pathParameters['speciesId']!),
                    routes: [
                      GoRoute(
                        path: 'entry/:id',
                        builder: (_, state) => EntryDetailScreen(entryId: state.pathParameters['id']!),
                      ),
                      GoRoute(
                        path: 'info',
                        builder: (_, state) => SpeciesDetailScreen(speciesId: state.pathParameters['speciesId']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/scan', builder: (_, _) => const ScanHomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/journal',
                builder: (_, _) => const JournalScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => EntryDetailScreen(entryId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/catalogue',
                builder: (_, _) => const SpeciesListScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => SpeciesDetailScreen(speciesId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen())],
          ),
        ],
      ),
    ],
  );
});

/// Startup: plays the logo intro while the session restores. If restoring takes longer than
/// the intro, the finished logo stays with a small spinner under it.
class _Splash extends ConsumerWidget {
  const _Splash();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final played = ref.watch(introPlayedProvider);
    return Scaffold(
      body: played
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                LayoutBuilder(builder: (_, box) => FishDexLogo(width: box.maxWidth * 0.86 > 520 ? 520 : box.maxWidth * 0.86)),
                const SizedBox(height: 32),
                const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
              ],
            )
          : LogoIntro(onFinished: () => ref.read(introPlayedProvider.notifier).done()),
    );
  }
}
