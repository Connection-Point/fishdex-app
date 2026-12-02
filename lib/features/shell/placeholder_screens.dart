import 'package:material_ui/material_ui.dart';

import '../../design_system/widgets/feedback.dart';
import '../../l10n/app_localizations.dart';

/// FishDex grid — built in the next milestone (M5).
class DexPlaceholderScreen extends StatelessWidget {
  const DexPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.navDex)),
      body: EmptyState(icon: Icons.style_outlined, message: l.comingSoon),
    );
  }
}
