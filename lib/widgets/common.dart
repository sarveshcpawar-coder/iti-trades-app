import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';

/// App bar with the signed-in user's menu.
AppBar mainBar(BuildContext context, String title) {
  final app = AppScope.of(context);
  return AppBar(
    title: Text(title),
    actions: [
      PopupMenuButton<String>(
        icon: const Icon(Icons.account_circle),
        onSelected: (v) async {
          if (v == 'out') {
            Navigator.of(context).popUntil((r) => r.isFirst);
            await app.signOut();
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            enabled: false,
            child: Text(
              '${app.user?.name ?? ''}\n+91 ${app.user?.phone ?? ''}',
            ),
          ),
          const PopupMenuItem(value: 'out', child: Text('Sign out')),
        ],
      ),
    ],
  );
}

class PreviewBanner extends StatelessWidget {
  const PreviewBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFFF3E0),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: const Text(
        'Preview version: purchases are free test unlocks. No money is taken.',
        style: TextStyle(fontSize: 13),
      ),
    );
  }
}
