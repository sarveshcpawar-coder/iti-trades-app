import 'package:material_ui/material_ui.dart';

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
  late String _trade = widget.batch?.tradeId ?? 'plumber';
  late DateTime _start = widget.batch?.start ?? dateOnly(DateTime.now());
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _inst, _day, _trainees]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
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
    // Keep each trainee's id (and so their attendance) when the name stays.
    final pool = [...?old?.trainees];
    var n = DateTime.now().microsecondsSinceEpoch;
    final list = [
      for (final name in names)
        () {
          final i = pool.indexWhere((t) => t.name == name);
          if (i >= 0) return pool.removeAt(i);
          return Trainee(id: 't${n++}', name: name);
        }(),
    ];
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
          trainees: list,
        ),
      );
    } else {
      old
        ..name = _name.text.trim()
        ..tradeId = _trade
        ..institute = _inst.text.trim()
        ..start = _start
        ..splitStartDay = day;
      old.trainees
        ..clear()
        ..addAll(list);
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
                  decoration: const InputDecoration(
                    labelText: 'Batch name',
                    hintText: 'e.g. Plumber 2026-27',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _inst,
                  decoration: const InputDecoration(
                    labelText: 'Institute name (printed on the register)',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _trade,
                  decoration: const InputDecoration(labelText: 'Trade'),
                  items: [
                    for (final t in trades)
                      DropdownMenuItem(value: t.id, child: Text(t.name)),
                  ],
                  onChanged: (v) => setState(() => _trade = v ?? _trade),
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
                        decoration: const InputDecoration(
                          labelText: 'Split-up day',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Split-up day: which day of the split-up you teach on the '
                  'first working day: 1 for a new batch, 241 for a batch '
                  'starting its 2nd year.',
                  style: TextStyle(color: K.muted, fontSize: 12.5),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('traineeNames'),
                  controller: _trainees,
                  minLines: 8,
                  maxLines: 20,
                  decoration: const InputDecoration(
                    labelText: 'Trainees: one name per line',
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
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
