import 'package:material_ui/material_ui.dart' hide Text;

import '../l10n/tr.dart';
import '../theme.dart';

/// Shown while something is downloaded for the first time, or with a button
/// to try again when that failed.
class DownloadMessage extends StatelessWidget {
  const DownloadMessage({super.key, required this.what, this.onRetry});

  /// "lesson", "questions".
  final String what;

  /// Set when the download failed.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (onRetry == null)
            const CircularProgressIndicator(color: K.green)
          else
            const Icon(Icons.cloud_off, size: 48, color: K.muted),
          const SizedBox(height: 18),
          Text(
            onRetry == null ? 'Getting the $what…' : 'Could not get the $what',
            textAlign: TextAlign.center,
            style: K.serifStyle(20),
          ),
          const SizedBox(height: 8),
          Text(
            onRetry == null
                ? 'It needs internet only the first time.'
                : 'Check your internet connection and try again.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: K.muted),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 18),
            FilledButton(
              key: const Key('retryDownload'),
              style: FilledButton.styleFrom(backgroundColor: K.green),
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ],
      ),
    ),
  );
}

/// A strip above the tabs that asks for something to be done.
class TopNotice extends StatelessWidget {
  const TopNotice({
    super.key,
    required this.text,
    required this.action,
    required this.onTap,
    this.onClose,
  });
  final String text, action;
  final VoidCallback? onTap, onClose;

  @override
  Widget build(BuildContext context) => Material(
    color: K.sun,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: K.green),
            onPressed: onTap,
            child: Text(action),
          ),
          if (onClose != null)
            IconButton(
              tooltip: tr(context, 'Later'),
              onPressed: onClose,
              icon: const Icon(Icons.close),
            ),
        ],
      ),
    ),
  );
}
