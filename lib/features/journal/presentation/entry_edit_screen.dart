import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../design_system/tokens.dart';
import '../../../design_system/widgets/feedback.dart';
import '../../../l10n/app_localizations.dart';
import '../../dex/dex_providers.dart';
import '../data/journal_models.dart';
import '../data/location_source.dart';
import '../journal_providers.dart';
import 'journal_format.dart';

/// Add or change what was logged: catch vs sighting, time of day, place, and — for catches —
/// size, method and gear.
class EntryEditScreen extends ConsumerWidget {
  const EntryEditScreen({super.key, required this.entryId});

  final String entryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(journalEntryProvider(entryId));
    final loaded = entry.value;
    // Keep the form on screen while the entry refreshes after a save.
    if (loaded != null) return _EditForm(key: ValueKey(loaded.id), entry: loaded);
    return Scaffold(
      appBar: AppBar(),
      body: AsyncValueView(
        value: entry,
        onRetry: () => ref.invalidate(journalEntryProvider(entryId)),
        data: (_) => const SizedBox.shrink(),
      ),
    );
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm({super.key, required this.entry});

  final JournalEntry entry;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  final _form = GlobalKey<FormState>();
  late String _type = widget.entry.isCatch ? 'catch' : 'observation';
  late DayPart? _dayPart = widget.entry.dayPart;
  late String? _method = catchMethods.contains(widget.entry.method) ? widget.entry.method : null;
  late GeoPin? _pin = widget.entry.pin;
  bool _pinChanged = false;
  bool _locating = false;
  bool _saving = false;

  late final _place = TextEditingController(text: widget.entry.locationName);
  late final _weight = TextEditingController(text: _num(widget.entry.weightKg));
  late final _length = TextEditingController(text: _num(widget.entry.lengthCm));
  late final _rod = TextEditingController(text: widget.entry.gear.rod);
  late final _reel = TextEditingController(text: widget.entry.gear.reel);
  late final _lure = TextEditingController(text: widget.entry.gear.lure);
  late final _notes = TextEditingController(text: widget.entry.notes);

  static String _num(double? v) => v == null ? '' : trimNumber(v);

  bool get _isCatch => _type == 'catch';

  @override
  void dispose() {
    for (final c in [_place, _weight, _length, _rod, _reel, _lure, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  static double? _parse(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

  static String? _text(TextEditingController c) {
    final t = c.text.trim();
    return t.isEmpty ? null : t;
  }

  String? Function(String?) _numberIn(double min, double max) => (v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = _parse(v);
    if (n == null || n < min || n > max) return AppLocalizations.of(context).invalidNumber;
    return null;
  };

  Future<void> _locate() async {
    final l = AppLocalizations.of(context);
    setState(() => _locating = true);
    try {
      final pin = await ref.read(locationSourceProvider).current();
      if (mounted) {
        setState(() {
          _pin = pin;
          _pinChanged = true;
        });
      }
    } on LocationException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(switch (e.problem) {
              LocationProblem.denied => l.locationDenied,
              LocationProblem.off => l.locationOff,
              LocationProblem.failed => l.locationFailed,
            }),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Map<String, dynamic> _changes() => {
    'encounter_type': _type,
    'time_of_day': _dayPart?.name,
    'location_name': _text(_place),
    'notes': _text(_notes),
    if (_isCatch) ...{
      'weight_kg': _parse(_weight.text),
      'length_cm': _parse(_length.text),
      'method': _method,
      'gear_rod': _text(_rod),
      'gear_reel': _text(_reel),
      'gear_lure': _text(_lure),
    },
    if (_pinChanged && _pin != null) ...{'lat': _pin!.lat, 'lng': _pin!.lng, 'accuracy_m': ?_pin!.accuracyM},
    if (_pinChanged && _pin == null) 'clear_location': true,
  };

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final l = AppLocalizations.of(context);
    final id = widget.entry.id;
    setState(() => _saving = true);
    try {
      await ref.read(journalRepositoryProvider).update(id, _changes());
      ref
        ..invalidate(journalEntryProvider(id))
        ..invalidate(journalListProvider)
        ..invalidate(gearSuggestionsProvider)
        ..invalidate(dexBinderProvider)
        ..invalidate(dexCardProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.saved)));
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/journal/$id');
      }
    } on ApiException catch (e) {
      if (mounted) showErrorSnack(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final gear = ref.watch(gearSuggestionsProvider).value ?? const GearSuggestions();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isCatch ? l.catchDetails : l.sightingDetails),
        actions: [TextButton(key: const Key('edit.saveTop'), onPressed: _saving ? null : _save, child: Text(l.save))],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(FdSpace.lg),
          children: [
            Text(l.entryTypeQuestion, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: FdSpace.sm),
            SegmentedButton<String>(
              key: const Key('edit.type'),
              segments: [
                ButtonSegment(value: 'catch', icon: const Icon(Icons.phishing_rounded), label: Text(l.typeCaught)),
                ButtonSegment(value: 'observation', icon: const Icon(Icons.visibility_outlined), label: Text(l.typeSeen)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: FdSpace.xl),
            Text(l.fieldTimeOfDay, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: FdSpace.sm),
            Wrap(
              spacing: FdSpace.sm,
              runSpacing: FdSpace.sm,
              children: [
                for (final d in DayPart.values)
                  ChoiceChip(
                    key: Key('edit.dayPart.${d.name}'),
                    showCheckmark: false,
                    avatar: Icon(dayPartIcon(d), size: 18),
                    label: Text(dayPartLabel(l, d)),
                    selected: _dayPart == d,
                    onSelected: (on) => setState(() => _dayPart = on ? d : null),
                  ),
              ],
            ),
            const SizedBox(height: FdSpace.xl),
            TextFormField(
              key: const Key('edit.place'),
              controller: _place,
              maxLength: 120,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: _isCatch ? l.fieldPlace : l.fieldSightedAt,
                hintText: l.fieldPlaceHint,
                prefixIcon: const Icon(Icons.place_outlined),
              ),
            ),
            _PinRow(
              pin: _pin,
              locating: _locating,
              onLocate: _locate,
              onRemove: () => setState(() {
                _pin = null;
                _pinChanged = true;
              }),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              alignment: Alignment.topCenter,
              child: _isCatch
                  ? Column(
                      key: const Key('edit.catchFields'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: FdSpace.lg),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextFormField(
                                key: const Key('edit.weight'),
                                controller: _weight,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                                validator: _numberIn(0.001, 2000),
                                decoration: InputDecoration(labelText: l.fieldWeightKg, prefixIcon: const Icon(Icons.scale_outlined)),
                              ),
                            ),
                            const SizedBox(width: FdSpace.md),
                            Expanded(
                              child: TextFormField(
                                key: const Key('edit.length'),
                                controller: _length,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                                validator: _numberIn(0.5, 5000),
                                decoration: InputDecoration(labelText: l.fieldLengthCm, prefixIcon: const Icon(Icons.straighten_rounded)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: FdSpace.lg),
                        DropdownButtonFormField<String?>(
                          key: const Key('edit.method'),
                          initialValue: _method,
                          decoration: InputDecoration(labelText: l.fieldMethod, prefixIcon: const Icon(Icons.phishing_rounded)),
                          items: [
                            const DropdownMenuItem<String?>(value: null, child: Text('—')),
                            for (final m in catchMethods) DropdownMenuItem<String?>(value: m, child: Text(methodLabel(l, m))),
                          ],
                          onChanged: (v) => setState(() => _method = v),
                        ),
                        const SizedBox(height: FdSpace.xl),
                        Text(l.gearTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: FdSpace.sm),
                        _GearField(
                          fieldKey: const Key('edit.rod'),
                          controller: _rod,
                          label: l.fieldRod,
                          icon: Icons.linear_scale_rounded,
                          suggestions: gear.rod,
                        ),
                        const SizedBox(height: FdSpace.md),
                        _GearField(
                          fieldKey: const Key('edit.reel'),
                          controller: _reel,
                          label: l.fieldReel,
                          icon: Icons.settings_input_component_outlined,
                          suggestions: gear.reel,
                        ),
                        const SizedBox(height: FdSpace.md),
                        _GearField(
                          fieldKey: const Key('edit.lure'),
                          controller: _lure,
                          label: l.fieldLure,
                          icon: Icons.bug_report_outlined,
                          suggestions: gear.lure,
                        ),
                      ],
                    )
                  : const SizedBox(width: double.infinity),
            ),
            const SizedBox(height: FdSpace.xl),
            TextFormField(
              key: const Key('edit.notes'),
              controller: _notes,
              minLines: 3,
              maxLines: 8,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l.fieldNotes, alignLabelWithHint: true),
            ),
            const SizedBox(height: FdSpace.lg),
            FilledButton(
              key: const Key('edit.save'),
              onPressed: _saving ? null : _save,
              child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5)) : Text(l.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinRow extends StatelessWidget {
  const _PinRow({required this.pin, required this.locating, required this.onLocate, required this.onRemove});

  final GeoPin? pin;
  final bool locating;
  final VoidCallback onLocate;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (pin != null) {
      return Row(
        children: [
          const Icon(Icons.my_location_rounded, size: 18, color: FdColors.lagoon),
          const SizedBox(width: FdSpace.sm),
          Expanded(
            child: Text(l.locationPinned, style: const TextStyle(color: FdColors.mist)),
          ),
          TextButton(key: const Key('edit.pinRemove'), onPressed: onRemove, child: Text(l.locationRemove)),
        ],
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key: const Key('edit.pin'),
        onPressed: locating ? null : onLocate,
        icon: locating
            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.my_location_rounded),
        label: Text(l.useMyLocation),
      ),
    );
  }
}

/// Free text with the angler's own previous gear offered as suggestions.
class _GearField extends StatefulWidget {
  const _GearField({required this.fieldKey, required this.controller, required this.label, required this.icon, required this.suggestions});

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final List<String> suggestions;

  @override
  State<_GearField> createState() => _GearFieldState();
}

class _GearFieldState extends State<_GearField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawAutocomplete<String>(
    textEditingController: widget.controller,
    focusNode: _focus,
    optionsBuilder: (value) {
      final q = value.text.trim().toLowerCase();
      return widget.suggestions.where((s) => s.toLowerCase() != q && (q.isEmpty || s.toLowerCase().contains(q)));
    },
    fieldViewBuilder: (context, controller, focus, onSubmitted) => TextFormField(
      key: widget.fieldKey,
      controller: controller,
      focusNode: focus,
      maxLength: 120,
      textCapitalization: TextCapitalization.words,
      onFieldSubmitted: (_) => onSubmitted(),
      decoration: InputDecoration(labelText: widget.label, prefixIcon: Icon(widget.icon), counterText: ''),
    ),
    optionsViewBuilder: (context, onSelected, options) => Align(
      alignment: Alignment.topLeft,
      child: Material(
        color: FdColors.reef,
        elevation: 6,
        borderRadius: BorderRadius.circular(FdRadius.field),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: 220, maxWidth: MediaQuery.sizeOf(context).width - FdSpace.lg * 2),
          child: ListView(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            children: [
              for (final o in options)
                ListTile(dense: true, leading: const Icon(Icons.history_rounded, size: 18), title: Text(o), onTap: () => onSelected(o)),
            ],
          ),
        ),
      ),
    ),
  );
}
