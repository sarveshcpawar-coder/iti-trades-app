import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/catalog.dart';
import '../../models/register.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/layout.dart';
import '../../widgets/register_paper.dart';
import 'day_settings.dart';

/// Creates a batch, or edits its name, dates and trainee list.
class BatchFormScreen extends StatefulWidget {
  const BatchFormScreen({super.key, this.batch});
  final Batch? batch;

  @override
  State<BatchFormScreen> createState() => _BatchFormScreenState();
}

class _BatchFormScreenState extends State<BatchFormScreen> {
  late final _name = TextEditingController(text: widget.batch?.name ?? '');
  late final _inst = TextEditingController(text: widget.batch?.institute ?? '');
  late final _day = TextEditingController(
    text: '${widget.batch?.splitStartDay ?? 1}',
  );
  late final _trainees = TextEditingController(
    text: widget.batch?.trainees.map((t) => t.name).join('\n') ?? '',
  );
  late DateTime _start = widget.batch?.start ?? dateOnly(DateTime.now());
  String? _picked;
  String? _error;

  /// The instructor's own trade to begin with.
  String get _trade => _picked ??=
      widget.batch?.tradeId ??
      AppScope.of(context).profile?.trades.firstOrNull ??
      'plumber';

  @override
  void dispose() {
    for (final c in [_name, _inst, _day, _trainees]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Asks whether changed lines are corrected spellings or new people.
  /// Null: go back to the form.
  Future<bool?> _askSame(List<String> names, Map<int, Trainee> maybe) =>
      showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: K.cream,
          title: Text(maybe.length == 1 ? 'Same trainee?' : 'Same trainees?'),
          content: SingleChildScrollView(
            child: Text(
              [
                for (final e in maybe.entries)
                  '${e.value.name}  →  ${names[e.key]}',
                '',
                'Same: attendance and app link are kept.',
                'New: they start from today.',
              ].join('\n'),
            ),
          ),
          actions: [
            TextButton(
              key: const Key('nameNew'),
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('New trainee'),
            ),
            FilledButton(
              key: const Key('nameSame'),
              style: FilledButton.styleFrom(backgroundColor: K.green),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Same, name corrected'),
            ),
          ],
        ),
      );

  Future<void> _delete(Batch b) async {
    final app = AppScope.read(context);
    final nav = Navigator.of(context);
    final n = b.trainees.length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: K.cream,
        title: Text('Delete ${b.name}?'),
        content: Text(
          'All attendance and the diary of this batch '
          '($n ${n == 1 ? 'trainee' : 'trainees'}) are deleted from all your '
          'devices. Linked trainees no longer see their part. It cannot be '
          'undone.\n\nTo keep a copy, first print the monthly sheets and '
          'download the diary.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            key: const Key('confirmDeleteBatch'),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final problem = await app.removeBatch(b);
    if (!mounted) return;
    problem == null ? nav.pop() : setState(() => _error = problem);
  }

  Future<void> _save() async {
    final names = _trainees.text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Give the batch a name, e.g. Plumber 2026-27');
      return;
    }
    final app = AppScope.of(context);
    final old = widget.batch;
    var renamed = old?.maybeRenamed(names) ?? const <int, Trainee>{};
    if (renamed.isNotEmpty) {
      final same = await _askSame(names, renamed);
      if (same == null || !mounted) return;
      if (!same) renamed = const {};
    }
    final day = (int.tryParse(_day.text) ?? 1).clamp(1, 999);
    if (old == null) {
      app.addBatch(
        Batch(
          id: 'b${DateTime.now().microsecondsSinceEpoch}',
          name: _name.text.trim(),
          tradeId: _trade,
          institute: _inst.text.trim(),
          start: _start,
          splitStartDay: day,
        )..setNames(names, DateTime.now()),
      );
    } else {
      old
        ..name = _name.text.trim()
        ..tradeId = _trade
        ..institute = _inst.text.trim()
        ..start = _start
        ..splitStartDay = day;
      old.setNames(names, DateTime.now(), renamed: renamed);
      app.saveRegister();
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: R.paper,
    body: Column(
      children: [
        RegisterHeader(
          titleMr: 'बॅच नोंदणी',
          title: widget.batch == null ? 'New batch' : 'Edit batch',
          lines: const ['Trainees, start date and split-up'],
          onBack: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: MaxWidth(
            width: 640,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(28, 16, 20, 40),
              children: [
                TextField(
                  key: const Key('batchName'),
                  controller: _name,
                  decoration: InputDecoration(
                    labelText: tr(context, 'Batch name'),
                    hintText: tr(context, 'e.g. Plumber 2026-27'),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _inst,
                  decoration: InputDecoration(
                    labelText: tr(
                      context,
                      'Institute name (printed on the register)',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _trade,
                  decoration: InputDecoration(labelText: tr(context, 'Trade')),
                  items: [
                    for (final t in trades)
                      DropdownMenuItem(value: t.id, child: Text(t.name)),
                  ],
                  onChanged: (v) => setState(() => _picked = v ?? _trade),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final p = await showDatePicker(
                            context: context,
                            initialDate: _start,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                          );
                          if (p != null) setState(() => _start = p);
                        },
                        icon: const Icon(Icons.event),
                        label: Text('Start: ${dmy(_start)}'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 150,
                      child: TextField(
                        controller: _day,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: tr(context, 'Split-up day'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (tradeById(_trade).years == 2 && _trade != 'employability')
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final (y, day) in const [('1st', 1), ('2nd', 241)])
                        InkChip(
                          'Starts in $y year',
                          key: Key('startYear_$day'),
                          on: (int.tryParse(_day.text) ?? 1) == day,
                          onTap: () => setState(() => _day.text = '$day'),
                        ),
                    ],
                  ),
                const SizedBox(height: 6),
                Text(
                  _trade == 'employability'
                      ? 'Employability has no day-wise split-up yet, so its '
                            'diary shows only holidays, leave and other work.'
                      : 'Split-up day: the lesson day you teach on the start '
                            'date. It is 1 for a new batch.',
                  style: const TextStyle(color: K.muted, fontSize: 12.5),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('traineeNames'),
                  controller: _trainees,
                  minLines: 8,
                  maxLines: 20,
                  decoration: InputDecoration(
                    labelText: tr(context, 'Trainees: one name per line'),
                    alignLabelWithHint: true,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: R.maroon)),
                ],
                const SizedBox(height: 18),
                InkButton(
                  key: const Key('saveBatch'),
                  label: 'Save batch',
                  color: K.green,
                  onPressed: _save,
                ),
                if (widget.batch case final b?)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: TextButton.icon(
                      key: const Key('deleteBatch'),
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      label: const Text(
                        'Delete this batch',
                        style: TextStyle(color: Colors.red),
                      ),
                      onPressed: () => _delete(b),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
