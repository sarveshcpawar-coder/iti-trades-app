import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/catalog.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/layout.dart';

/// Choose your trade: right after the first login, and later from Profile.
/// Instructors may pick several trades; trainees pick one.
class TradePickerScreen extends StatefulWidget {
  const TradePickerScreen({super.key, this.firstTime = false});
  final bool firstTime;

  @override
  State<TradePickerScreen> createState() => _TradePickerScreenState();
}

class _TradePickerScreenState extends State<TradePickerScreen> {
  Set<String>? _picked;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final p = app.profile;
    final many = p?.role != Role.trainee;
    final picked = _picked ??= {...?p?.trades};

    void toggle(String id) => setState(() {
      if (!many) picked.clear();
      if (!picked.remove(id)) picked.add(id);
    });

    Future<void> save() async {
      final ids = [
        for (final t in trades)
          if (picked.contains(t.id)) t.id,
      ];
      if (!widget.firstTime) Navigator.of(context).pop();
      await app.setTrades(ids);
    }

    return Scaffold(
      backgroundColor: K.cream,
      body: SafeArea(
        child: MaxWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Row(
                  children: [
                    if (!widget.firstTime) ...[
                      SquareButton(
                        icon: Icons.arrow_back,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.firstTime
                                ? 'Welcome, ${p?.first ?? ''}'
                                : 'My trades',
                            style: const TextStyle(color: K.muted),
                          ),
                          Text(
                            many ? 'Which trades do you teach?' : 'Your trade',
                            style: K.serifStyle(26),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  many
                      ? 'Pick one or more. You can change this any time in Profile.'
                      : 'Pick the trade you are learning. You can change it in Profile.',
                  style: const TextStyle(color: K.muted),
                ),
              ),
              Expanded(
                child: GridView.extent(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  maxCrossAxisExtent: 200,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1,
                  children: [
                    for (final t in trades)
                      InkBox(
                        key: Key('pick_${t.id}'),
                        color: picked.contains(t.id) ? K.sun : K.paper,
                        onTap: () => toggle(t.id),
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            Expanded(child: Art(t.art)),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: K.serifStyle(16),
                                      ),
                                      Text(t.nameMr, style: K.mrStyle(12.5)),
                                    ],
                                  ),
                                ),
                                Icon(
                                  picked.contains(t.id)
                                      ? Icons.check_circle
                                      : Icons.circle_outlined,
                                  color: picked.contains(t.id)
                                      ? K.green
                                      : K.muted,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: InkButton(
                  key: const Key('saveTrades'),
                  label: picked.isEmpty
                      ? 'Pick a trade'
                      : picked.length == 1
                      ? 'Continue with ${trades.firstWhere((t) => picked.contains(t.id)).name}'
                      : 'Continue with ${picked.length} trades',
                  color: K.green,
                  onPressed: picked.isEmpty ? null : save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
