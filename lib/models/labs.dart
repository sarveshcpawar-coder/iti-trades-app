/// Digital labs a trainee can practise in, task by task. The lab itself is a
/// bundled HTML page; it reports each Check back to the app.
library;

import 'dart:convert';

class LabTask {
  const LabTask(this.key, this.title, this.titleMr);

  /// The task's name inside the lab page.
  final String key;
  final String title;
  final String titleMr;
}

class Lab {
  const Lab({
    required this.id,
    required this.tradeIds,
    required this.title,
    required this.about,
    required this.asset,
    required this.art,
    required this.tint,
    required this.tasks,
    this.hint = 'Press Check when you finish',
  });
  final String id;

  /// Trades that practise in this lab.
  final List<String> tradeIds;
  final String title;
  final String about;
  final String asset;
  final String art;

  /// Background colour of the lab's card, as 0xAARRGGBB.
  final int tint;

  /// What the trainee must do to get a score, shown above the lab.
  final String hint;
  final List<LabTask> tasks;

  /// Where the best score of [t] is kept.
  String scoreKey(LabTask t) => '$id/${t.key}';
}

/// A task passes at this score. One red mistake costs 12 points, so a pass
/// also means no mistakes.
const labPass = 90;

/// 3 stars for a perfect 100, 2 for a pass, 1 for close.
int labStars(int score) => score >= 100
    ? 3
    : score >= labPass
    ? 2
    : score >= 70
    ? 1
    : 0;

enum IssueLevel { mistake, warning, tip }

class LabIssue {
  const LabIssue(this.level, this.text, this.textMr);
  final IssueLevel level;
  final String text;
  final String textMr;
}

/// What the lab found when the trainee pressed Check.
class LabResult {
  const LabResult({
    required this.task,
    required this.score,
    this.issues = const [],
  });
  final String task;
  final int score;
  final List<LabIssue> issues;

  bool get passed => score >= labPass;

  /// Reads the lab page's message; null if it is not one.
  static LabResult? parse(String text) {
    try {
      final j = jsonDecode(text) as Map;
      final task = j['task'], score = j['score'];
      if (task is! String || score is! num) return null;
      return LabResult(
        task: task,
        score: score.toInt().clamp(0, 100),
        issues: [
          for (final i in (j['issues'] ?? const []) as List)
            LabIssue(
              switch (i['sev']) {
                'err' => IssueLevel.mistake,
                'warn' => IssueLevel.warning,
                _ => IssueLevel.tip,
              },
              '${i['en'] ?? ''}',
              '${i['mr'] ?? ''}',
            ),
        ],
      );
    } catch (_) {
      return null;
    }
  }
}

const labs = <Lab>[
  Lab(
    id: 'pipe_fitting',
    tradeIds: ['plumber'],
    title: 'Pipe Fitting Lab',
    about: 'Join pipes on screen and check for leaks',
    asset: 'assets/content/plumber_lab.html',
    art: 'pipe',
    tint: 0xFFE2F7EE,
    tasks: [
      LabTask('task1', 'Tank to two taps', 'टाकीपासून दोन नळ'),
      LabTask('task2', 'Geyser line', 'गिझर लाईन'),
      LabTask('task3', 'Bathroom drainage', 'बाथरूम ड्रेनेज'),
      LabTask('task4', 'Reduce the main line', 'मुख्य लाईन कमी करणे'),
      LabTask('task5', 'GI threaded line', 'GI थ्रेडेड लाईन'),
      LabTask('task6', 'PPR hot water', 'PPR गरम पाणी'),
      LabTask('task7', 'Farm line over 6 m', '6 m पेक्षा लांब शेती लाईन'),
      LabTask('task8', '45° offset', '45° ऑफसेट'),
      LabTask('task9', 'Old GI to new CPVC', 'जुना GI ते नवीन CPVC'),
      LabTask('task10', 'Repair the leaks', 'गळती दुरुस्त करा'),
      LabTask('task11', 'Two-floor soil stack', 'दोन मजली सॉईल स्टॅक'),
      LabTask('task12', 'Basin and floor trap', 'बेसिन व नाहणी ट्रॅप'),
      LabTask('task13', 'Kitchen sink', 'किचन सिंक'),
      LabTask('task14', 'Fewest fittings', 'कमीत कमी फिटिंग्ज'),
      LabTask('task15', 'Complete bathroom', 'संपूर्ण बाथरूम'),
    ],
  ),
  Lab(
    id: 'electrical',
    tradeIds: ['electrician', 'wireman'],
    title: 'Electrical Trades Lab',
    about: 'Wire the board, switch on and test it',
    asset: 'assets/content/electrical_lab.html',
    art: 'elec',
    tint: 0xFFE3F4FF,
    tasks: [
      LabTask(
        'b1',
        "Ohm's law, series and parallel",
        'ओहमचा नियम, सिरीज व पॅरलल',
      ),
      LabTask('b2', "Kirchhoff's laws", 'किर्चॉफचे नियम'),
      LabTask(
        'b3',
        'Star/delta lamp load, broken neutral',
        'स्टार/डेल्टा लॅम्प लोड, तुटलेला न्यूट्रल',
      ),
      LabTask('b4', 'Cell and solar cell grouping', 'सेल व सोलर सेल ग्रुपिंग'),
      LabTask('t5', 'One lamp from two places', 'दोन ठिकाणांहून एक दिवा'),
      LabTask('t6', 'One lamp from three places', 'तीन ठिकाणांहून एक दिवा'),
      LabTask(
        't7',
        'Energy meter board and main board',
        'एनर्जी मीटर बोर्ड व मेन बोर्ड',
      ),
      LabTask(
        't8',
        'Fault finding in domestic wiring',
        'घरगुती वायरिंगमधील दोष शोधणे',
      ),
      LabTask('t9', 'Earthing and RCCB test', 'अर्थिंग व RCCB चाचणी'),
      LabTask(
        'b10',
        'Multimeter and wattmeter measurement',
        'मल्टिमीटर व वॅटमीटर मापन',
      ),
      LabTask(
        'b11',
        'Three-phase transformer connections',
        'तीन फेज ट्रान्सफॉर्मर जोडणी',
      ),
      LabTask('b12a', 'DOL starter', 'DOL स्टार्टर'),
      LabTask('b12b', 'Star-delta starter', 'स्टार-डेल्टा स्टार्टर'),
      LabTask(
        'b13',
        'Forward/reverse control panel',
        'फॉरवर्ड/रिव्हर्स कंट्रोल पॅनेल',
      ),
      LabTask(
        'b14',
        'Bridge rectifier and colour code',
        'ब्रिज रेक्टिफायर व कलर कोड',
      ),
      LabTask(
        't15',
        'Inverter and solar in house wiring',
        'घरगुती वायरिंगमध्ये इन्व्हर्टर व सोलर',
      ),
    ],
  ),
  Lab(
    id: 'measuring',
    tradeIds: ['fitter'],
    title: 'Measuring & Fitting Lab',
    about: 'Read instruments, gauges and lathe settings',
    asset: 'assets/content/measuring_lab.html',
    art: 'vice',
    tint: 0xFFFFF3C4,
    hint: 'Answer every round to get your score',
    tasks: [
      LabTask('m1', 'Vernier caliper reading', 'व्हर्निअर कॅलिपर वाचन'),
      LabTask('m2', 'Outside micrometer reading', 'आउटसाइड मायक्रोमीटर वाचन'),
      LabTask(
        'm3',
        'Vernier height gauge marking',
        'व्हर्निअर हाईट गेज मार्किंग',
      ),
      LabTask(
        'm4',
        'Vernier bevel protractor reading',
        'व्हर्निअर बेव्हल प्रोट्रॅक्टर वाचन',
      ),
      LabTask(
        'm5',
        'Dial test indicator: run-out',
        'डायल टेस्ट इंडिकेटर: रन-आउट',
      ),
      LabTask(
        'm6',
        'Building a size with slip gauges',
        'स्लिप गेजने माप तयार करणे',
      ),
      LabTask('m7', 'Sine bar setting', 'साइन बार सेटिंग'),
      LabTask('m8', 'Limits and fits', 'लिमिट्स व फिट्स'),
      LabTask(
        'm9',
        'Tap drill size and drilling speed',
        'टॅप ड्रिल साईज व ड्रिलिंग स्पीड',
      ),
      LabTask(
        'm10',
        'Cutting speed, rpm and machining time',
        'कटिंग स्पीड, rpm व मशिनिंग वेळ',
      ),
      LabTask(
        'm11',
        'Taper turning: compound angle and tailstock offset',
        'टेपर टर्निंग: कंपाऊंड कोन व टेलस्टॉक ऑफसेट',
      ),
      LabTask(
        'm12',
        'Thread cutting: change gears',
        'थ्रेड कटिंग: चेंज गिअर्स',
      ),
      LabTask(
        'm13',
        'Thread measurement: three-wire method',
        'थ्रेड मापन: थ्री-वायर पद्धत',
      ),
      LabTask(
        'm14',
        'Indexing on a dividing head',
        'डिव्हायडिंग हेडवर इंडेक्सिंग',
      ),
      LabTask(
        'm15',
        'Eccentric turning setup (4-jaw chuck)',
        'एक्सेन्ट्रिक टर्निंग सेटअप (4-जॉ चक)',
      ),
    ],
  ),
  Lab(
    id: 'welding',
    tradeIds: ['welder'],
    title: 'Welding & Fabrication Lab',
    about: 'Set the plant, weld and inspect on screen',
    asset: 'assets/content/welding_lab.html',
    art: 'weld',
    tint: 0xFFFFE6F0,
    hint: 'Answer every round to get your score',
    tasks: [
      LabTask(
        'w1',
        'Arc welding setup: electrode and current',
        'आर्क वेल्डिंग सेटअप: इलेक्ट्रोड व करंट',
      ),
      LabTask('w2', 'Bead simulator', 'बीड सिम्युलेटर'),
      LabTask(
        'w3',
        'Electrode coding and selection',
        'इलेक्ट्रोड कोडिंग व निवड',
      ),
      LabTask(
        'w4',
        'Joint types and edge preparation',
        'जॉईंट प्रकार व एज प्रिपरेशन',
      ),
      LabTask('w5', 'Welding positions', 'वेल्डिंग स्थिती'),
      LabTask(
        'w6',
        'Oxy-acetylene plant: setup and shut-down',
        'ऑक्सि-ॲसिटिलीन प्लांट: सेटअप व बंद करणे',
      ),
      LabTask('w7', 'Flame setting', 'फ्लेम सेटिंग'),
      LabTask('w8', 'Nozzle size and gas pressure', 'नोझल साईज व गॅस दाब'),
      LabTask(
        'w9',
        'Gas cutting: reading the cut face',
        'गॅस कटिंग: कट फेस वाचन',
      ),
      LabTask('w10', 'Weld defects: identify, cause', 'वेल्ड दोष: ओळख व कारण'),
      LabTask(
        'w11',
        'Fillet weld gauge: leg and throat',
        'फिलेट वेल्ड गेज: लेग व थ्रोट',
      ),
      LabTask('w12', 'Welding symbols', 'वेल्डिंग चिन्हे'),
      LabTask('w13', 'Distortion control', 'डिस्टॉर्शन नियंत्रण'),
      LabTask(
        'w14',
        'Weld testing: DPT and bend test',
        'वेल्ड टेस्टिंग: DPT व बेंड टेस्ट',
      ),
      LabTask('w15', 'MIG and TIG setup', 'MIG व TIG सेटअप'),
    ],
  ),
];

List<Lab> labsFor(String tradeId) => [
  for (final l in labs)
    if (l.tradeIds.contains(tradeId)) l,
];
