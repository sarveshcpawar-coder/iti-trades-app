import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/register.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/register_paper.dart';

const _wd = [
  'सोमवार',
  'मंगळवार',
  'बुधवार',
  'गुरुवार',
  'शुक्रवार',
  'शनिवार',
  'रविवार',
];
const _mon = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String weekdayMr(DateTime d) => _wd[d.weekday - 1];
String dmy(DateTime d) => '${d.day} ${_mon[d.month - 1]} ${d.year}';
String dm(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

const monthsEn = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Sets what kind of day a date is (working, holiday with its name, off)
/// and the instructor's own status. Used by attendance and the diary, so a
/// holiday entered in one shows in the other.
class DaySettings extends StatefulWidget {
  const DaySettings({super.key, required this.batch, required this.date});
  final Batch batch;
  final DateTime date;

  @override
  State<DaySettings> createState() => _DaySettingsState();
}

class _DaySettingsState extends State<DaySettings> {
  late final _name = TextEditingController(
    text: widget.batch.recordOf(widget.date)?.holiday ?? '',
  );

  @override
  void didUpdateWidget(covariant DaySettings old) {
    super.didUpdateWidget(old);
    if (old.date != widget.date) {
      _name.text = widget.batch.recordOf(widget.date)?.holiday ?? '';
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final b = widget.batch;
    final d = widget.date;
    final kind = b.kindOf(d);
    final st = b.statusOf(d);
    void save() {
      b.tidy(d);
      app.saveRegister();
    }

    Widget choice(String label, bool on, VoidCallback tap, {Key? key}) =>
        Padding(
          padding: const EdgeInsets.only(right: 8, bottom: 8),
          child: ChoiceChip(
            key: key,
            label: Text(label),
            selected: on,
            onSelected: (_) => tap(),
            selectedColor: K.green,
            labelStyle: TextStyle(
              color: on ? Colors.white : K.ink,
              fontWeight: FontWeight.w700,
            ),
            side: const BorderSide(color: R.line),
            showCheckmark: false,
          ),
        );

    final statuses = kind == DayKind.working
        ? InstructorStatus.values
              .where((s) => s != InstructorStatus.workedHoliday)
              .toList()
        : const [InstructorStatus.present, InstructorStatus.workedHoliday];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('दिवस (Day)', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Wrap(
          children: [
            choice('Working day', kind == DayKind.working, () {
              b.edit(d).kind = defaultOffLabel(d) == null
                  ? null
                  : DayKind.working;
              save();
            }, key: const Key('kind_working')),
            choice('Holiday (सुट्टी)', kind == DayKind.holiday, () {
              b.edit(d)
                ..kind = DayKind.holiday
                ..status = InstructorStatus.present;
              save();
            }, key: const Key('kind_holiday')),
            choice('Off', kind == DayKind.off, () {
              b.edit(d)
                ..kind = defaultOffLabel(d) != null ? null : DayKind.off
                ..status = InstructorStatus.present;
              save();
            }, key: const Key('kind_off')),
          ],
        ),
        if (kind == DayKind.holiday) ...[
          TextField(
            key: const Key('holidayName'),
            controller: _name,
            decoration: InputDecoration(
              hintText: tr(context, 'सुट्टीचे नाव, e.g. दिवाळी'),
              isDense: true,
            ),
            onChanged: (v) {
              b.edit(d).holiday = v.trim();
              save();
            },
          ),
          const SizedBox(height: 10),
        ],
        const Text(
          'शिल्प निदेशक (Your status)',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Wrap(
          children: [
            for (final s in statuses)
              choice(s.title, st == s, () {
                b.edit(d).status = s;
                save();
              }, key: Key('status_${s.name}')),
          ],
        ),
        if (kind == DayKind.working && st.away)
          const Text(
            'Trainee attendance is still marked today. Their diary shows '
            'self study.',
            style: TextStyle(color: K.muted, fontSize: 12.5),
          ),
      ],
    );
  }
}

/// Opens [DaySettings] in a sheet. From the [diary], with its other work.
Future<void> showDaySettings(
  BuildContext context,
  Batch b,
  DateTime d, {
  bool diary = false,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: R.paper,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (ctx) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      18,
      20,
      20 + MediaQuery.viewInsetsOf(ctx).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${weekdayMr(d)}, ${dmy(d)}', style: K.serifStyle(22)),
        const SizedBox(height: 12),
        DaySettings(batch: b, date: d),
        if (diary) ...[
          const SizedBox(height: 12),
          TextFormField(
            key: Key('other_${isoDate(d)}'),
            initialValue: b.recordOf(d)?.otherWork ?? '',
            maxLines: null,
            decoration: InputDecoration(
              labelText: tr(context, 'इतर कामे (Other work)'),
            ),
            onChanged: (v) {
              b.edit(d).otherWork = v;
              b.tidy(d);
              AppScope.read(context).saveRegister();
            },
          ),
        ],
      ],
    ),
  ),
);
