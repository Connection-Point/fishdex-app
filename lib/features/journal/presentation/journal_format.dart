import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/journal_models.dart';

String dayPartLabel(AppLocalizations l, DayPart d) => switch (d) {
  DayPart.dawn => l.dayPartDawn,
  DayPart.morning => l.dayPartMorning,
  DayPart.afternoon => l.dayPartAfternoon,
  DayPart.evening => l.dayPartEvening,
  DayPart.night => l.dayPartNight,
};

IconData dayPartIcon(DayPart d) => switch (d) {
  DayPart.dawn => Icons.wb_twilight_rounded,
  DayPart.morning => Icons.wb_sunny_outlined,
  DayPart.afternoon => Icons.wb_sunny_rounded,
  DayPart.evening => Icons.nights_stay_outlined,
  DayPart.night => Icons.dark_mode_rounded,
};

String methodLabel(AppLocalizations l, String method) => switch (method) {
  'casting_lure' => l.methodCastingLure,
  'bait' => l.methodBait,
  'fly' => l.methodFly,
  'jigging' => l.methodJigging,
  'trolling' => l.methodTrolling,
  'net' => l.methodNet,
  'handline' => l.methodHandline,
  _ => l.methodOther,
};

/// "4.25" / "4" — no trailing zeros.
String trimNumber(num v) {
  final s = v.toStringAsFixed(v is int || v == v.roundToDouble() ? 0 : 2);
  return s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;
}

String entryName(BuildContext context, JournalEntry e) {
  final locale = Localizations.localeOf(context).languageCode;
  return e.species?.names.primary(locale) ?? AppLocalizations.of(context).unidentifiedFish;
}

/// "30 Nov 2026 · Evening"
String entryWhen(BuildContext context, JournalEntry e, {bool withYear = true}) {
  final l = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).languageCode;
  final date = e.caughtAt == null ? null : (withYear ? DateFormat.yMMMd(locale) : DateFormat.MMMd(locale)).format(e.caughtAt!.toLocal());
  return [?date, if (e.dayPart != null) dayPartLabel(l, e.dayPart!)].join(' · ');
}
