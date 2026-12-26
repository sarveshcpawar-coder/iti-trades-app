import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/app_state.dart';
import '../theme.dart';
import 'mock_test/parts.dart' show TestsPage;

const privacyPolicyUrl = 'https://claude.ai/artifact/2mhURi92x5Cswng6eM8RyZ';

Future<void> _open(BuildContext context, Uri uri, String orElse) async {
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(orElse)));
}

/// Official government pages for the information the app uses. Google Play
/// asks apps with government information to link to its source.
const officialSources = [
  (
    'srcDgt',
    'DGT, Government of India',
    'dgt.gov.in',
    'https://dgt.gov.in',
  ),
  (
    'srcCts',
    'CTS syllabus and guidelines (DGT)',
    'dgt.gov.in/en/cts-guidelines-details',
    'https://dgt.gov.in/en/cts-guidelines-details',
  ),
  (
    'srcBharatSkills',
    'Bharat Skills (DGT)',
    'bharatskills.gov.in',
    'https://bharatskills.gov.in',
  ),
];

Future<void> openPrivacyPolicy(BuildContext context) => _open(
  context,
  Uri.parse(privacyPolicyUrl),
  'Could not open the page. Check your internet.',
);

/// The app's page on Google Play.
Future<void> openPlayStore(BuildContext context) => _open(
  context,
  Uri.parse('https://play.google.com/store/apps/details?id=com.kaushalya.iti'),
  'Could not open Google Play. Check your internet.',
);

/// Opens the phone's mail app with a message to support, started with what
/// is needed to find a problem. The person sees it all before sending.
Future<void> mailSupport(
  BuildContext context,
  String subject,
  String ask, {
  String about = '',
}) {
  final app = AppScope.of(context);
  final lines = [
    ask,
    '',
    '',
    '---',
    if (about.isNotEmpty) about,
    'App: ${K.name} ${K.version}',
    'Phone: ${kIsWeb ? 'browser' : defaultTargetPlatform.name}',
    'Using it as: ${app.user?.role.name ?? 'not logged in'}',
  ];
  // Not queryParameters: that writes spaces as "+", which mail apps show.
  final uri = Uri.parse(
    'mailto:${K.supportEmail}'
    '?subject=${Uri.encodeComponent(subject)}'
    '&body=${Uri.encodeComponent(lines.join('\n'))}',
  );
  return _open(context, uri, 'Write to ${K.supportEmail}');
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _answers = [
    (
      'A video does not play',
      'Check your internet and open the video again. If it still does not '
          'play, tap "Report a problem" and tell us its name.',
    ),
    (
      'A PDF does not open',
      'The first time, a PDF is downloaded, so it needs internet. After that '
          'it opens without internet on this phone.',
    ),
    (
      'I chose the wrong trade',
      'Open Profile and tap Change next to your trade.',
    ),
    (
      'The app closed during my test',
      'Open Tests again and tap "Continue". Your answers and your time are '
          'kept.',
    ),
    (
      'A question or its answer is wrong',
      'Under the question, on the page with the answers, tap "Report this '
          'question".',
    ),
    (
      'I cannot print a test',
      'Finish the test first. "Print answer paper" is on the page with your '
          'marks.',
    ),
  ];

  @override
  Widget build(BuildContext context) => TestsPage(
    title: 'Help',
    children: [
      LinkRow(
        key: const Key('reportProblem'),
        icon: Icons.bug_report_outlined,
        color: K.pink,
        title: 'Report a problem',
        line: 'Something is wrong or not working',
        onTap: () => mailSupport(
          context,
          'Problem in Kaushalya',
          'What went wrong, and on which screen?',
        ),
      ),
      LinkRow(
        key: const Key('askUs'),
        icon: Icons.mail_outline,
        color: K.sky,
        title: 'Ask us',
        line: K.supportEmail,
        onTap: () => mailSupport(
          context,
          'Question about Kaushalya',
          'Write your question here:',
        ),
      ),
      const SizedBox(height: 12),
      const Text('COMMON QUESTIONS', style: K.label),
      const SizedBox(height: 8),
      for (final (q, a) in _answers)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkBox(
            radius: 18,
            shadow: 0,
            child: ExpansionTile(
              shape: const Border(),
              title: Text(
                q,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(a)],
            ),
          ),
        ),
    ],
  );
}

class PoliciesScreen extends StatelessWidget {
  const PoliciesScreen({super.key});

  @override
  Widget build(BuildContext context) => TestsPage(
    title: 'Policies',
    children: [
      LinkRow(
        key: const Key('privacyPolicy'),
        icon: Icons.privacy_tip_outlined,
        color: K.mint,
        title: 'Privacy policy',
        line: 'What the app keeps and how to delete it',
        onTap: () => openPrivacyPolicy(context),
      ),
      const SizedBox(height: 14),
      Text('Buying and refunds', style: K.serifStyle(20)),
      const SizedBox(height: 8),
      const Text(
        'The app is in testing now. Everything opens free and no money is '
        'taken.\n\n'
        'When paid items start, they are bought through Google Play. You pay '
        'once for an item and it stays in your account.\n\n'
        'If an item you paid for has a fault, for example it does not open or '
        'its content is missing, and we cannot put it right, you can ask for '
        'a refund within 15 days of buying it. We do not refund an item '
        'because you changed your mind.\n\n'
        'To ask, write to ${K.supportEmail} with your Google Play order '
        'number and what is wrong. The money goes back the way you paid, and '
        'the item is locked again.\n\n'
        'Google Play has its own refund rules, and the law gives you rights. '
        'This policy does not take away either of them.',
        style: TextStyle(height: 1.5),
      ),
      const SizedBox(height: 18),
      Text('About the app', style: K.serifStyle(20)),
      const SizedBox(height: 8),
      const Text(K.notGovt, style: TextStyle(height: 1.5)),
      const SizedBox(height: 18),
      Text('Official sources', style: K.serifStyle(20)),
      const SizedBox(height: 8),
      const Text(
        'Trade syllabi, the CTS exam pattern and other government '
        'information in this app come from the Directorate General of '
        'Training (DGT), Government of India. Check the official pages '
        'below for the latest versions.',
        style: TextStyle(height: 1.5),
      ),
      const SizedBox(height: 10),
      for (final (key, title, line, url) in officialSources)
        LinkRow(
          key: Key(key),
          icon: Icons.account_balance_outlined,
          color: K.sky,
          title: title,
          line: line,
          onTap: () => _open(
            context,
            Uri.parse(url),
            'Could not open the page. Check your internet.',
          ),
        ),
    ],
  );
}

/// One tappable line: icon, name, short note.
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.line,
    required this.onTap,
    this.trailing = '',
  });
  final IconData icon;
  final Color color;
  final String title, line, trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: InkBox(
      radius: 18,
      shadow: 3,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          ModuleIcon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15.5,
                  ),
                ),
                Text(
                  line,
                  style: const TextStyle(color: K.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          if (trailing.isNotEmpty)
            Text(
              trailing,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            ),
          const Icon(Icons.chevron_right),
        ],
      ),
    ),
  );
}
