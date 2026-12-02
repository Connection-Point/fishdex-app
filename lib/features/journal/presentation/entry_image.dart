import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/tokens.dart';
import '../data/journal_models.dart';

/// The angler's own photo; falls back to the species card art, then to a fish icon.
class EntryImage extends StatelessWidget {
  const EntryImage({super.key, required this.entry, this.large = false, this.fit = BoxFit.cover});

  final JournalEntry entry;

  /// Use the bigger "card" rendition instead of the thumbnail.
  final bool large;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final own = large ? entry.photo?.best : (entry.photo?.thumb ?? entry.photo?.card);
    final url = own?.url ?? entry.species?.thumbnailUrl;
    if (url == null) return const FishPlaceholder();
    return CachedNetworkImage(
      imageUrl: url,
      // Signed URLs change on every request; cache by the object path instead.
      cacheKey: url.split('?').first,
      fit: fit,
      placeholder: (_, _) => const ColoredBox(color: FdColors.reef),
      errorWidget: (_, _, _) => const FishPlaceholder(),
    );
  }
}

class FishPlaceholder extends StatelessWidget {
  const FishPlaceholder({super.key});

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: FdColors.reef,
    child: Center(child: Icon(Icons.set_meal_rounded, color: FdColors.mist, size: 36)),
  );
}
