import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/tokens.dart';
import '../../../design_system/widgets/feedback.dart';
import '../../../design_system/widgets/rarity_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../share/share_models.dart';
import '../data/journal_models.dart';
import '../journal_providers.dart';
import 'entry_image.dart';
import 'journal_format.dart';

/// One journal entry: the photo (tap for full screen) and everything logged about it.
class EntryDetailScreen extends ConsumerWidget {
  const EntryDetailScreen({super.key, required this.entryId});

  final String entryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final entry = ref.watch(journalEntryProvider(entryId));
    void edit() => context.push('/encounters/$entryId/edit');

    return Scaffold(
      appBar: AppBar(
        title: Text(entry.value == null ? l.navJournal : entryName(context, entry.value!)),
        actions: [
          if (entry.hasValue)
            IconButton(
              key: const Key('entry.share'),
              tooltip: l.share,
              onPressed: () =>
                  context.push('/share', extra: ShareContent.fromEntry(entry.value!, locale: Localizations.localeOf(context).languageCode)),
              icon: const Icon(Icons.ios_share_rounded),
            ),
          if (entry.hasValue)
            IconButton(key: const Key('entry.edit'), tooltip: l.edit, onPressed: edit, icon: const Icon(Icons.edit_rounded)),
        ],
      ),
      body: AsyncValueView(
        value: entry,
        onRetry: () => ref.invalidate(journalEntryProvider(entryId)),
        data: (e) => RefreshIndicator(
          onRefresh: () => ref.refresh(journalEntryProvider(entryId).future),
          child: ListView(
            padding: const EdgeInsets.all(FdSpace.lg),
            children: [
              _PhotoHeader(entry: e),
              const SizedBox(height: FdSpace.lg),
              Row(
                children: [
                  Expanded(
                    child: Text(entryName(context, e), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  ),
                  RarityBadge(rarity: e.species?.rarity),
                ],
              ),
              if (e.species != null)
                Text(
                  e.species!.scientificName,
                  style: const TextStyle(color: FdColors.mist, fontStyle: FontStyle.italic),
                ),
              const SizedBox(height: FdSpace.sm),
              Wrap(
                spacing: FdSpace.sm,
                runSpacing: FdSpace.xs,
                children: [
                  Chip(
                    avatar: Icon(e.isCatch ? Icons.phishing_rounded : Icons.visibility_outlined, size: 18),
                    label: Text(e.isCatch ? l.typeCaught : l.typeSeen),
                  ),
                  if (e.caughtAt != null) Chip(avatar: const Icon(Icons.event_rounded, size: 18), label: Text(entryWhen(context, e))),
                ],
              ),
              const SizedBox(height: FdSpace.lg),
              if (e.hasDetails) _Details(entry: e) else _NoDetails(onAdd: edit),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoHeader extends StatelessWidget {
  const _PhotoHeader({required this.entry});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    final photos = entry.photos.isNotEmpty ? entry.photos : [?entry.photo];
    final viewable = photos.map((p) => p.best?.url).whereType<String>().toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(FdRadius.card),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            EntryImage(entry: entry, large: true),
            if (viewable.isEmpty && entry.species?.thumbnailUrl == null)
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(FdSpace.md),
                  child: Text(AppLocalizations.of(context).photoNotAvailable, style: const TextStyle(color: FdColors.mist)),
                ),
              ),
            if (viewable.isNotEmpty)
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: const Key('entry.photo'),
                  onTap: () => context.push('/photo-viewer', extra: PhotoViewerArgs(urls: viewable)),
                ),
              ),
            if (viewable.length > 1)
              Positioned(
                right: FdSpace.sm,
                bottom: FdSpace.sm,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(99)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.photo_library_outlined, size: 14),
                      const SizedBox(width: 4),
                      Text('${viewable.length}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NoDetails extends StatelessWidget {
  const _NoDetails({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(FdSpace.lg),
      decoration: BoxDecoration(
        color: FdColors.deep,
        borderRadius: BorderRadius.circular(FdRadius.card),
        border: Border.all(color: FdColors.current),
      ),
      child: Column(
        children: [
          Text(
            l.noDetailsYet,
            textAlign: TextAlign.center,
            style: const TextStyle(color: FdColors.mist, height: 1.4),
          ),
          const SizedBox(height: FdSpace.md),
          FilledButton.icon(
            key: const Key('entry.addDetails'),
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: Text(l.addDetails),
          ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.entry});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final e = entry;
    final method = e.method;

    final rows = <Widget>[
      if (e.dayPart != null) _InfoRow(icon: dayPartIcon(e.dayPart!), label: l.fieldTimeOfDay, value: dayPartLabel(l, e.dayPart!)),
      if (e.locationName != null)
        _InfoRow(icon: Icons.place_outlined, label: e.isCatch ? l.fieldPlace : l.fieldSightedAt, value: e.locationName!),
      if (e.pin != null) _InfoRow(icon: Icons.my_location_rounded, label: l.fieldPlace, value: l.locationPinned),
      if (e.isCatch && e.weightKg != null)
        _InfoRow(icon: Icons.scale_outlined, label: l.fieldWeight, value: '${trimNumber(e.weightKg!)} kg'),
      if (e.isCatch && e.lengthCm != null)
        _InfoRow(icon: Icons.straighten_rounded, label: l.fieldLength, value: '${trimNumber(e.lengthCm!)} cm'),
      if (e.isCatch && method != null && method != 'observation')
        _InfoRow(icon: Icons.phishing_rounded, label: l.fieldMethod, value: methodLabel(l, method)),
    ];

    final gear = <Widget>[
      if (e.gear.rod != null) _InfoRow(icon: Icons.linear_scale_rounded, label: l.fieldRod, value: e.gear.rod!),
      if (e.gear.reel != null) _InfoRow(icon: Icons.settings_input_component_outlined, label: l.fieldReel, value: e.gear.reel!),
      if (e.gear.lure != null) _InfoRow(icon: Icons.bug_report_outlined, label: l.fieldLure, value: e.gear.lure!),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rows.isNotEmpty) _Section(title: e.isCatch ? l.catchDetails : l.sightingDetails, children: rows),
        if (e.isCatch && gear.isNotEmpty) ...[const SizedBox(height: FdSpace.md), _Section(title: l.gearTitle, children: gear)],
        if (e.notes != null) ...[
          const SizedBox(height: FdSpace.md),
          _Section(
            title: l.fieldNotes,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: FdSpace.xs),
                child: Text(e.notes!, style: const TextStyle(height: 1.4)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(FdSpace.lg, FdSpace.md, FdSpace.lg, FdSpace.md),
    decoration: BoxDecoration(
      color: FdColors.deep,
      borderRadius: BorderRadius.circular(FdRadius.card),
      border: Border.all(color: FdColors.current),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w800, color: FdColors.sand),
        ),
        const SizedBox(height: FdSpace.xs),
        ...children,
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: FdColors.lagoon),
        const SizedBox(width: FdSpace.md),
        SizedBox(
          width: 96,
          child: Text(label, style: const TextStyle(color: FdColors.mist)),
        ),
        Expanded(
          child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
      ],
    ),
  );
}

class PhotoViewerArgs {
  const PhotoViewerArgs({required this.urls, this.initialIndex = 0});
  final List<String> urls;
  final int initialIndex;
}

/// Full-screen photos: pinch to zoom, swipe between photos.
class PhotoViewerScreen extends StatefulWidget {
  const PhotoViewerScreen({super.key, required this.args});

  final PhotoViewerArgs args;

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final _pages = PageController(initialPage: widget.args.initialIndex);
  late int _index = widget.args.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.args.urls;
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, title: urls.length > 1 ? Text('${_index + 1} / ${urls.length}') : null),
      body: PageView.builder(
        controller: _pages,
        itemCount: urls.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (_, i) {
          final image = CachedNetworkImage(
            imageUrl: urls[i],
            cacheKey: urls[i].split('?').first,
            fit: BoxFit.contain,
            placeholder: (_, _) => const Center(child: CircularProgressIndicator()),
            errorWidget: (_, _, _) => const Icon(Icons.broken_image_outlined, color: FdColors.mist, size: 48),
          );
          return InteractiveViewer(minScale: 1, maxScale: 5, child: Center(child: image));
        },
      ),
    );
  }
}
