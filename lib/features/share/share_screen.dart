import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../design_system/tokens.dart';
import '../../l10n/app_localizations.dart';
import 'share_composition.dart';
import 'share_models.dart';

/// Preview + options, then exports a 1080-wide PNG and opens the share sheet,
/// where Instagram offers Stories, Feed and Messages.
class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen({super.key, required this.content});

  final ShareContent content;

  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  final _boundary = GlobalKey();
  ShareFormat _format = ShareFormat.story;
  late ShareStyle _style = widget.content.styles.first;
  ShareOptions _options = const ShareOptions();
  bool _busy = false;

  ShareContent get c => widget.content;

  Future<void> _share() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await _precache();
      await WidgetsBinding.instance.endOfFrame;
      final boundary = _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: ShareFormat.exportScale);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (bytes == null) throw StateError('empty image');

      final name = c.primaryName.isEmpty ? l.unidentifiedFish : c.primaryName;
      await ref.read(sharerProvider).shareImage(bytes.buffer.asUint8List(), text: l.shareCaption(name));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.shareFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Make sure the photos are decoded before the picture is taken.
  Future<void> _precache() async {
    final urls = [
      if (_style == ShareStyle.photo) c.photoUrl ?? c.cardArtUrl,
      if (_style == ShareStyle.card) c.cardArtUrl,
    ].whereType<String>();
    await Future.wait([
      for (final u in urls)
        precacheImage(
          CachedNetworkImageProvider(u, cacheKey: u.split('?').first),
          context,
        ).timeout(const Duration(seconds: 15), onTimeout: () {}),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final size = _format.size;

    return Scaffold(
      appBar: AppBar(title: Text(l.shareTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(FdSpace.lg, FdSpace.sm, FdSpace.lg, FdSpace.md),
                child: Center(
                  child: FittedBox(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24)],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: RepaintBoundary(
                        key: _boundary,
                        child: SizedBox.fromSize(
                          size: size,
                          child: ShareComposition(
                            key: const Key('share.preview'),
                            content: c,
                            format: _format,
                            style: _style,
                            options: _options,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            _Controls(
              content: c,
              format: _format,
              style: _style,
              options: _options,
              onFormat: (f) => setState(() => _format = f),
              onStyle: (s) => setState(() => _style = s),
              onOptions: (o) => setState(() => _options = o),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(FdSpace.lg, FdSpace.sm, FdSpace.lg, FdSpace.lg),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('share.go'),
                  onPressed: _busy ? null : _share,
                  icon: _busy
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5))
                      : const Icon(Icons.ios_share_rounded),
                  label: Text(l.shareButton),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.content,
    required this.format,
    required this.style,
    required this.options,
    required this.onFormat,
    required this.onStyle,
    required this.onOptions,
  });

  final ShareContent content;
  final ShareFormat format;
  final ShareStyle style;
  final ShareOptions options;
  final ValueChanged<ShareFormat> onFormat;
  final ValueChanged<ShareStyle> onStyle;
  final ValueChanged<ShareOptions> onOptions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: FdSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SegmentedButton<ShareFormat>(
                  key: const Key('share.format'),
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: ShareFormat.story, icon: const Icon(Icons.smartphone_rounded), label: Text(l.shareStory)),
                    ButtonSegment(value: ShareFormat.post, icon: const Icon(Icons.crop_portrait_rounded), label: Text(l.sharePost)),
                  ],
                  selected: {format},
                  onSelectionChanged: (s) => onFormat(s.first),
                ),
              ),
              if (content.styles.length > 1) ...[
                const SizedBox(width: FdSpace.sm),
                Expanded(
                  child: SegmentedButton<ShareStyle>(
                    key: const Key('share.style'),
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: ShareStyle.card, icon: const Icon(Icons.style_rounded), label: Text(l.shareStyleCard)),
                      ButtonSegment(value: ShareStyle.photo, icon: const Icon(Icons.photo_outlined), label: Text(l.shareStylePhoto)),
                    ],
                    selected: {style},
                    onSelectionChanged: (s) => onStyle(s.first),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: FdSpace.sm),
          Wrap(
            spacing: FdSpace.sm,
            children: [
              if (content.hasSize)
                FilterChip(
                  key: const Key('share.opt.size'),
                  label: Text(l.fieldWeight),
                  selected: options.showSize,
                  onSelected: (v) => onOptions(options.copyWith(showSize: v)),
                ),
              if (content.hasGear)
                FilterChip(
                  key: const Key('share.opt.gear'),
                  label: Text(l.fieldLure),
                  selected: options.showGear,
                  onSelected: (v) => onOptions(options.copyWith(showGear: v)),
                ),
              if (content.hasPlace)
                FilterChip(
                  key: const Key('share.opt.place'),
                  avatar: const Icon(Icons.place_outlined, size: 18),
                  label: Text(l.fieldPlace),
                  selected: options.showPlace,
                  onSelected: (v) => onOptions(options.copyWith(showPlace: v)),
                ),
              if (content.caughtAt != null)
                FilterChip(
                  key: const Key('share.opt.date'),
                  label: Text(l.fieldWhen),
                  selected: options.showDate,
                  onSelected: (v) => onOptions(options.copyWith(showDate: v)),
                ),
            ],
          ),
          if (content.hasPlace && !options.showPlace)
            Padding(
              padding: const EdgeInsets.only(top: FdSpace.xs),
              child: Text(l.sharePlaceHidden, style: const TextStyle(color: FdColors.mist, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}
