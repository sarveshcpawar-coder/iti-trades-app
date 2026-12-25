import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Text;

import '../../l10n/tr.dart';
import '../../models/account.dart';
import '../../models/register.dart';
import '../../state/app_state.dart';
import '../../theme.dart';
import '../../widgets/layout.dart';

/// A strip on the Attendance tab: the class code and how many trainees are
/// waiting to join.
class JoinBar extends StatelessWidget {
  const JoinBar({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final code = app.profile?.code ?? '';
    if (code.isEmpty) return const SizedBox.shrink();
    final waiting = app.joinRequests
        .where((r) => r.status == JoinStatus.pending)
        .length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: InkBox(
        key: const Key('openRequests'),
        color: waiting > 0 ? K.sun : K.paper,
        shadow: 2,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const JoinRequestsScreen()),
        ),
        child: Row(
          children: [
            const Icon(Icons.qr_code_2),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: tr(context, 'Class code ')),
                    TextSpan(
                      text: code,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    TextSpan(
                      text: tr(
                        context,
                        waiting == 0
                            ? '  ·  trainees join with this'
                            : '  ·  $waiting waiting to join',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

/// Instructor: trainees who entered the class code. Link each one to a name
/// already in a batch (their past attendance then shows on their phone), add
/// them as a new name, or decline. Linked trainees can be unlinked.
class JoinRequestsScreen extends StatefulWidget {
  const JoinRequestsScreen({super.key});

  @override
  State<JoinRequestsScreen> createState() => _JoinRequestsScreenState();
}

class _JoinRequestsScreenState extends State<JoinRequestsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => AppScope.of(context).refreshLinks(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final code = app.profile?.code ?? '';
    final pending = app.joinRequests
        .where((r) => r.status == JoinStatus.pending)
        .toList();
    final linked = [
      for (final b in app.batches)
        for (final t in b.trainees)
          if (t.linked) (b, t),
    ];
    String appName(String uid) {
      for (final r in app.joinRequests) {
        if (r.trainee.uid == uid) return r.trainee.nameWithMr;
      }
      return 'linked';
    }

    return Scaffold(
      backgroundColor: K.cream,
      appBar: AppBar(
        backgroundColor: K.cream,
        title: Text('Join requests', style: K.serifStyle(22)),
      ),
      body: SafeArea(
        child: MaxWidth(
          width: 820,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            children: [
              InkBox(
                color: K.green,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'YOUR CLASS CODE',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            code,
                            key: const Key('classCode'),
                            style: K.serifStyle(34, color: K.sun),
                          ),
                          const Text(
                            'Write it on the board. Trainees enter it in their '
                            'app under "Join your class".',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: tr(context, 'Copy'),
                      color: Colors.white,
                      icon: const Icon(Icons.copy),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: code));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Class code copied')),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text('WAITING (${pending.length})', style: K.label),
              const SizedBox(height: 8),
              if (pending.isEmpty)
                const Text(
                  'Nobody is waiting. When a trainee enters your code, they '
                  'appear here.',
                  style: TextStyle(color: K.muted),
                ),
              if (pending.isNotEmpty && app.batches.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Create a batch first (Attendance → + Batch), then link '
                    'trainees to it.',
                    style: TextStyle(
                      color: Color(0xFF8B1E1E),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              for (final r in pending)
                _RequestCard(key: ValueKey(r.trainee.phone), request: r),
              const SizedBox(height: 18),
              Text('LINKED (${linked.length})', style: K.label),
              const SizedBox(height: 8),
              if (linked.isEmpty)
                const Text(
                  'No trainee is linked yet.',
                  style: TextStyle(color: K.muted),
                ),
              for (final (b, t) in linked)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkBox(
                    shadow: 0,
                    padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                    child: Row(
                      children: [
                        const Icon(Icons.link, color: K.green),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${b.name} · app: ${appName(t.uid)}',
                                style: const TextStyle(
                                  color: K.muted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          key: Key('unlink_${t.id}'),
                          onPressed: () => _tell(context, app.unlink(b, t)),
                          child: const Text('Unlink'),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows what [action] says went wrong, if anything.
Future<void> _tell(BuildContext context, Future<String?> action) async {
  final bar = ScaffoldMessenger.of(context);
  final problem = await action;
  if (problem != null) bar.showSnackBar(SnackBar(content: Text(problem)));
}

class _RequestCard extends StatefulWidget {
  const _RequestCard({super.key, required this.request});
  final JoinRequest request;

  @override
  State<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<_RequestCard> {
  Batch? _batch;

  /// Trainee id to link to; '' = add as a new name.
  String? _to;

  static const _newName = '';

  List<Trainee> _free(Batch b) => b.trainees.where((t) => !t.linked).toList();

  void _pickBatch(Batch b) {
    final free = _free(b);
    final i = bestMatch([for (final t in free) t.name], widget.request.trainee);
    _batch = b;
    _to = i < 0 ? _newName : free[i].id;
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final r = widget.request;
    final p = r.trainee;
    if (app.batches.isNotEmpty &&
        (_batch == null || !app.batches.contains(_batch))) {
      // Start with the batch whose names match best.
      var best = app.batches.first, score = -1;
      for (final b in app.batches) {
        final free = _free(b);
        final i = bestMatch([for (final t in free) t.name], p);
        final s = i < 0 ? 0 : nameScore(free[i].name, p);
        if (s > score) {
          best = b;
          score = s;
        }
      }
      _pickBatch(best);
    }
    final b = _batch;
    final free = b == null ? const <Trainee>[] : _free(b);
    final suggested = b == null
        ? -1
        : bestMatch([for (final t in free) t.name], p);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkBox(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(p.nameWithMr, style: K.serifStyle(19)),
            Text(
              '${p.iti} · +91 ${p.phone}\n${p.email}',
              style: const TextStyle(color: K.muted, fontSize: 13),
            ),
            if (b != null) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (app.batches.length > 1)
                    DropdownButton<Batch>(
                      key: Key('batchFor_${p.phone}'),
                      value: b,
                      items: [
                        for (final x in app.batches)
                          DropdownMenuItem(value: x, child: Text(x.name)),
                      ],
                      onChanged: (x) => setState(() => _pickBatch(x!)),
                    ),
                  DropdownButton<String>(
                    key: Key('linkTo_${p.phone}'),
                    value: _to,
                    items: [
                      for (var i = 0; i < free.length; i++)
                        DropdownMenuItem(
                          value: free[i].id,
                          child: Text(
                            i == suggested
                                ? '${free[i].name}  ★ matches'
                                : free[i].name,
                          ),
                        ),
                      const DropdownMenuItem(
                        value: _newName,
                        child: Text('+ Add as a new trainee'),
                      ),
                    ],
                    onChanged: (v) => setState(() => _to = v),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    key: Key('link_${p.phone}'),
                    style: FilledButton.styleFrom(backgroundColor: K.green),
                    onPressed: b == null
                        ? null
                        : () => _tell(
                            context,
                            app.linkRequest(
                              r,
                              b,
                              traineeId: _to == _newName ? null : _to,
                            ),
                          ),
                    icon: const Icon(Icons.link),
                    label: Text(_to == _newName ? 'Add and link' : 'Link'),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  key: Key('decline_${p.phone}'),
                  onPressed: () => _tell(context, app.declineRequest(r)),
                  child: const Text('Decline'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
