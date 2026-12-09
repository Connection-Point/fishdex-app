import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../design_system/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/auth_controller.dart';
import '../data/pending_scan.dart';
import '../data/photo_source.dart';
import '../data/scan_models.dart';
import '../scan_controller.dart';

/// Scan tab: consent gate → camera/gallery → upload → result screen.
/// Also lists photos waiting to upload and recent scans to resume.
class ScanHomeScreen extends ConsumerStatefulWidget {
  const ScanHomeScreen({super.key});

  @override
  ConsumerState<ScanHomeScreen> createState() => _ScanHomeScreenState();
}

class _ScanHomeScreenState extends ConsumerState<ScanHomeScreen> {
  @override
  void initState() {
    super.initState();
    // Opportunistic retry of anything queued while offline.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !(ref.read(authControllerProvider).user?.betaAiConsent ?? false)) return;
      final pending = await ref.read(pendingScansProvider.future);
      if (pending.isNotEmpty && mounted) await ref.read(pendingScansProvider.notifier).syncAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final consented = ref.watch(authControllerProvider).user?.betaAiConsent ?? false;

    ref.listen(scanLauncherProvider, (_, next) {
      switch (next) {
        case LaunchAccepted(:final scanId):
          ref.read(scanLauncherProvider.notifier).reset();
          _refreshQuota();
          context.push('/scan-result/$scanId');
        case LaunchQueued(:final error):
          ref.read(scanLauncherProvider.notifier).reset();
          if (error.code == 'scan_quota_exceeded') _refreshQuota();
          _snack(_queuedMessage(context, error));
        case LaunchRejected(:final error):
          ref.read(scanLauncherProvider.notifier).reset();
          _snack(error.message);
        case LaunchIdle() || LaunchBusy():
          break;
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l.navScan)),
      body: consented ? const _Scanner(key: Key('scan.enabled')) : const _ConsentGate(),
    );
  }

  /// The scans-left counter comes with the user profile.
  void _refreshQuota() => ref.read(authControllerProvider.notifier).refreshUser().catchError((Object _) {});

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String _queuedMessage(BuildContext context, ApiException e) {
  final l = AppLocalizations.of(context);
  if (e.code == 'scan_quota_exceeded') {
    final quota = e.extra['quota'];
    final resets = quota is Map ? DateTime.tryParse('${quota['resets_at']}') : null;
    return l.scanQuotaReached(resets == null ? '—' : formatTime(context, resets));
  }
  if (e.isNetwork) return l.scanQueuedOffline;
  return e.message;
}

/// Local time, e.g. "4:00 PM" (or "Tue 4:00 PM" when it isn't today).
String formatTime(BuildContext context, DateTime t) {
  final locale = Localizations.localeOf(context).languageCode;
  final local = t.toLocal();
  final now = DateTime.now();
  final sameDay = local.year == now.year && local.month == now.month && local.day == now.day;
  return (sameDay ? DateFormat.jm(locale) : DateFormat('EEE, h:mm a', locale)).format(local);
}

class _ConsentGate extends StatelessWidget {
  const _ConsentGate();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(FdSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.center_focus_strong_rounded, size: 72, color: FdColors.lagoon),
            const SizedBox(height: FdSpace.lg),
            Text(l.scanIntro, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.4)),
            const SizedBox(height: FdSpace.xl),
            FilledButton(key: const Key('scan.enable'), onPressed: () => context.push('/consent'), child: Text(l.enableScanning)),
          ],
        ),
      ),
    );
  }
}

class _Scanner extends ConsumerWidget {
  const _Scanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final launch = ref.watch(scanLauncherProvider);
    final busy = launch is LaunchBusy;
    final pending = ref.watch(pendingScansProvider).value ?? const <PendingScan>[];
    final recent = ref.watch(recentScansProvider);

    return Stack(
      children: [
        RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(recentScansProvider);
            await ref.read(pendingScansProvider.notifier).syncAll();
          },
          child: ListView(
            padding: const EdgeInsets.all(FdSpace.lg),
            children: [
              _CaptureCard(enabled: !busy),
              if (pending.isNotEmpty) ...[const SizedBox(height: FdSpace.xl), _PendingSection(pending: pending)],
              const SizedBox(height: FdSpace.xl),
              Text(l.scanRecentTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: FdSpace.sm),
              recent.when(
                data: (scans) => scans.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: FdSpace.md),
                        child: Text(l.scanTips, style: const TextStyle(color: FdColors.mist)),
                      )
                    : Column(children: [for (final s in scans) _RecentScanTile(scan: s)]),
                loading: () => const Padding(
                  padding: EdgeInsets.all(FdSpace.lg),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => TextButton.icon(
                  onPressed: () => ref.invalidate(recentScansProvider),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l.retry),
                ),
              ),
            ],
          ),
        ),
        if (busy) _BusyOverlay(uploading: (launch).uploading),
      ],
    );
  }
}

/// "3 of 5 scans left today", with a Premium mark for subscribers.
class _QuotaLine extends ConsumerWidget {
  const _QuotaLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final q = user?.scanQuota;
    if (q == null) return const SizedBox.shrink();
    final empty = q.remaining == 0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (user!.isPremium) ...[const Icon(Icons.workspace_premium_rounded, size: 16, color: Color(0xFFF5C451)), const SizedBox(width: 4)],
        Flexible(
          child: Text(
            AppLocalizations.of(context).scansLeftToday(q.remaining, q.limit),
            key: const Key('scan.quota'),
            textAlign: TextAlign.center,
            style: TextStyle(color: empty ? FdColors.coral : FdColors.mist, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _CaptureCard extends ConsumerWidget {
  const _CaptureCard({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final launcher = ref.read(scanLauncherProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(FdSpace.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(FdRadius.card),
        gradient: const LinearGradient(colors: [FdColors.reef, FdColors.deep], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: Border.all(color: FdColors.current),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.center_focus_strong_rounded, size: 56, color: FdColors.glow),
          const SizedBox(height: FdSpace.sm),
          const _QuotaLine(),
          const SizedBox(height: FdSpace.md),
          SegmentedButton<String>(
            key: const Key('scan.type'),
            segments: [
              ButtonSegment(value: 'catch', icon: const Icon(Icons.phishing_rounded), label: Text(l.scanTypeCaught)),
              ButtonSegment(value: 'observation', icon: const Icon(Icons.visibility_outlined), label: Text(l.scanTypeSeen)),
            ],
            selected: {ref.watch(scanEntryTypeProvider)},
            onSelectionChanged: enabled ? (s) => ref.read(scanEntryTypeProvider.notifier).set(s.first) : null,
          ),
          const SizedBox(height: FdSpace.md),
          Text(
            l.scanTips,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FdColors.mist, height: 1.4),
          ),
          const SizedBox(height: FdSpace.lg),
          FilledButton.icon(
            key: const Key('scan.camera'),
            onPressed: enabled ? () => launcher.start(PhotoOrigin.camera) : null,
            icon: const Icon(Icons.photo_camera_rounded),
            label: Text(l.scanTakePhoto),
          ),
          const SizedBox(height: FdSpace.sm),
          OutlinedButton.icon(
            key: const Key('scan.gallery'),
            onPressed: enabled ? () => launcher.start(PhotoOrigin.gallery) : null,
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(l.scanFromGallery),
          ),
        ],
      ),
    );
  }
}

class _PendingSection extends ConsumerWidget {
  const _PendingSection({required this.pending});

  final List<PendingScan> pending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Container(
      key: const Key('scan.pending'),
      padding: const EdgeInsets.all(FdSpace.md),
      decoration: BoxDecoration(
        color: FdColors.gold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(FdRadius.card),
        border: Border.all(color: FdColors.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cloud_upload_outlined, color: FdColors.gold),
              const SizedBox(width: FdSpace.sm),
              Expanded(
                child: Text('${l.scanPendingTitle} (${pending.length})', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              TextButton(
                key: const Key('scan.syncPending'),
                onPressed: () async {
                  final accepted = await ref.read(pendingScansProvider.notifier).syncAll();
                  if (accepted == 0 && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.scanQueuedOffline)));
                  }
                },
                child: Text(l.scanRetryUploads),
              ),
            ],
          ),
          Text(l.scanPendingHint, style: const TextStyle(color: FdColors.mist, fontSize: 13)),
          const SizedBox(height: FdSpace.sm),
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: pending.length,
              separatorBuilder: (_, _) => const SizedBox(width: FdSpace.sm),
              itemBuilder: (_, i) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(pending[i].photoPath),
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      Container(width: 56, height: 56, color: FdColors.reef, child: const Icon(Icons.image_outlined)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentScanTile extends ConsumerWidget {
  const _RecentScanTile({required this.scan});

  final ScanResult scan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final locale = ref.watch(localeCodeProvider);
    final top = scan.preselected ?? scan.candidates.firstOrNull;

    final (String title, String subtitle, IconData icon) = switch (scan.status) {
      ScanStatus.completed when scan.outcome == ScanOutcome.noFish => (l.outcomeNoFish, '', Icons.help_outline_rounded),
      ScanStatus.completed when top != null => (
        top.species.names.primary(locale),
        scan.isConfirmed ? l.statusIdentified : l.statusNeedsAnswer,
        scan.isConfirmed ? Icons.check_circle_rounded : Icons.touch_app_rounded,
      ),
      ScanStatus.completed => (
        l.outcomeNotInCatalogue,
        scan.isConfirmed ? l.statusIdentified : l.statusNeedsAnswer,
        Icons.help_outline_rounded,
      ),
      ScanStatus.waitingCapacity => (
        l.statusQueued,
        scan.expectedAfter == null ? '' : l.statusWaitingCapacity(formatTime(context, scan.expectedAfter!)),
        Icons.hourglass_top_rounded,
      ),
      ScanStatus.failed || ScanStatus.timedOut || ScanStatus.rejected => (l.statusFailed, '', Icons.error_outline_rounded),
      _ => (l.scanIdentifying, '', Icons.hourglass_empty_rounded),
    };

    return Card(
      margin: const EdgeInsets.only(bottom: FdSpace.sm),
      child: ListTile(
        key: Key('scan.recent.${scan.id}'),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 48,
            height: 48,
            child: scan.thumb == null
                ? const ColoredBox(color: FdColors.reef, child: Icon(Icons.image_outlined))
                : CachedNetworkImage(
                    imageUrl: scan.thumb!.url,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => const ColoredBox(color: FdColors.reef, child: Icon(Icons.image_outlined)),
                  ),
          ),
        ),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: subtitle.isEmpty ? null : Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: Icon(icon, color: FdColors.mist),
        onTap: () => context.push('/scan-result/${scan.id}'),
      ),
    );
  }
}

class _BusyOverlay extends StatelessWidget {
  const _BusyOverlay({required this.uploading});

  final bool uploading;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Positioned.fill(
      child: ColoredBox(
        color: FdColors.abyss.withValues(alpha: 0.7),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: FdSpace.lg),
              Text(uploading ? l.scanUploading : l.scanPreparing, key: const Key('scan.busy')),
            ],
          ),
        ),
      ),
    );
  }
}
