import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';

/// Trainee home. Question bank, mock tests and batch joining come next.
class TraineeHome extends StatelessWidget {
  const TraineeHome({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    Widget tile(IconData i, String title, String sub) => Card(
      child: ListTile(
        leading: Icon(i, size: 32, color: t.colorScheme.primary),
        title: Text(title),
        subtitle: Text(sub),
        trailing: const Text('Soon'),
      ),
    );
    return Scaffold(
      appBar: mainBar(context, 'My practice'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: t.colorScheme.primaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Have a batch code from your instructor? You will be able '
                'to join your class here.',
              ),
            ),
          ),
          tile(Icons.quiz, 'Question bank', 'Chapter-wise MCQs with answers'),
          tile(Icons.timer, 'Mock tests', 'Timed tests like the CBT exam'),
          tile(
            Icons.science,
            'Lab tasks',
            'Practicals your instructor assigns',
          ),
          tile(Icons.insights, 'My progress', 'Scores and weak chapters'),
        ],
      ),
    );
  }
}
