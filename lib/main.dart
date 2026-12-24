import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

const navy = Color(0xFF13244A);
const cyan = Color(0xFF00C3ED);
const teal = Color(0xFF0095B6); // 'against it', numbers, mobile links
const slate = Color(0xFF4F5F7E);
const ice = Color(0xFFF4FAFD); // beat/surface/soft

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final json = jsonDecode(await rootBundle.loadString('assets/content/news.json')) as Map<String, dynamic>;
  final data = json['articles'] as List;
  final news = data
      .map((e) => News.fromJson(e as Map<String, dynamic>))
      .where((n) => n.id.isNotEmpty && n.title.isNotEmpty && n.image.isNotEmpty)
      .toList();
  runApp(BeatApp(news: news));
}

class News {
  News({required this.id, required this.category, required this.date,
    required this.title, required this.summary, required this.headline,
    required this.standfirst, required this.image, required this.body,
    required this.links, this.articleImage, this.articleDate,
    this.findingsHeading, this.findings = const []});
  final String id, category, date, title, summary, headline, standfirst, image;
  final String? articleImage, articleDate, findingsHeading;
  final List<String> findings;
  final List<String> body;
  final List<Map<String, String>> links;
  factory News.fromJson(Map<String, dynamic> j) => News(
    id: j['id'] as String? ?? '',
    category: j['category'] as String? ?? '',
    date: j['date'] as String? ?? '',
    title: j['title'] as String? ?? '',
    summary: j['summary'] as String? ?? '',
    headline: j['headline'] as String? ?? '',
    standfirst: j['standfirst'] as String? ?? '',
    image: j['image'] as String? ?? '',
    articleImage: j['articleImage'] as String?,
    articleDate: j['articleDate'] as String?,
    findingsHeading: j['findingsHeading'] as String?,
    findings: (j['findings'] as List? ?? const []).cast<String>(),
    body: (j['body'] as List? ?? const []).cast<String>(),
    links: (j['links'] as List? ?? const []).map((e) => Map<String, String>.from(e as Map)).toList(),
  );
}

Future<void> openExternal(String url) async {
  final uri = Uri.tryParse(url);
  if (uri != null && ['https', 'mailto'].contains(uri.scheme)) {
    await launchUrl(uri, mode: LaunchMode.platformDefault, webOnlyWindowName: uri.scheme == 'https' ? '_blank' : '_self');
  }
}

class BeatApp extends StatelessWidget {
  const BeatApp({super.key, required this.news});
  final List<News> news;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'BEAT Therapeutics | First-in-class cancer therapeutics',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
      colorScheme: ColorScheme.fromSeed(seedColor: cyan, primary: navy),
      textTheme: GoogleFonts.figtreeTextTheme(),
    ),
    onGenerateRoute: (settings) {
      final path = (settings.name ?? '/').split('?').first;
      if (path == '/news') return MaterialPageRoute<void>(builder: (_) => NewsArchive(news: news), settings: settings);
      if (path == '/privacy') return MaterialPageRoute<void>(builder: (_) => const PrivacyPage(), settings: settings);
      if (path.startsWith('/news/')) {
        final id = path.substring('/news/'.length);
        for (final article in news) {
          if (article.id == id) return MaterialPageRoute<void>(builder: (_) => NewsArticle(article: article), settings: settings);
        }
        return MaterialPageRoute<void>(builder: (_) => NewsArchive(news: news));
      }
      return MaterialPageRoute<void>(builder: (_) => HomePage(news: news), settings: settings);
    },
  );
}

TextStyle displayStyle(double size, {Color color = navy, double? letterSpacing, FontWeight weight = FontWeight.w300}) =>
  GoogleFonts.newsreader(fontSize: size, fontWeight: weight, color: color, height: 1.1, letterSpacing: letterSpacing ?? (size > 50 ? -0.5 : 0));
TextStyle bodyStyle(double size, {Color color = slate, FontWeight weight = FontWeight.w400}) =>
  GoogleFonts.figtree(fontSize: size, fontWeight: weight, color: color, height: 1.55);

class FrameContainer extends StatelessWidget {
  const FrameContainer({super.key, required this.child, this.paddingTop = 72, this.paddingBottom = 76});
  final Widget child;
  final double paddingTop, paddingBottom;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
    final isMobile = c.maxWidth < 760;
    return Padding(
      padding: EdgeInsets.fromLTRB(isMobile ? 24 : 56, isMobile ? paddingTop * .65 : paddingTop,
          isMobile ? 24 : 56, isMobile ? paddingBottom * .65 : paddingBottom),
      child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1216), child: child)),
    );
  });
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(), style: GoogleFonts.figtree(
    // Figma Beat/Label: Figtree SemiBold 13px, letterSpacing 8% (1.04px), lineHeight 16
    fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 1.04, height: 16/13, color: cyan));
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.eyebrow, this.title, {super.key});
  final String eyebrow, title;
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    // Figma Beat/H2: Newsreader Light 48px desktop, mobile ~34px; lineHeight 56/48 ≈ 1.17; letterSpacing -1%
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Eyebrow(eyebrow),
      const SizedBox(height: 20),
      Text(title, style: GoogleFonts.newsreader(
        fontSize: mobile ? 34 : 48,
        fontWeight: FontWeight.w300,
        color: navy,
        height: 56/48,
        letterSpacing: mobile ? -0.34 : -0.48,
      )),
      const SizedBox(height: 32),
    ]);
  }
}

class ActionPill extends StatelessWidget {
  const ActionPill(this.text, {super.key, required this.onTap, this.filled = true, this.fullWidth = false});
  final String text;
  final VoidCallback onTap;
  final bool filled;
  final bool fullWidth;
  @override
  Widget build(BuildContext context) {
    final btn = OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: filled ? navy : Colors.transparent,
        foregroundColor: filled ? Colors.white : navy,
        side: filled ? BorderSide.none : const BorderSide(color: navy),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        minimumSize: const Size(0, 56),
        textStyle: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w600, height: 1.2),
      ),
      child: Text(text),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.news});
  final List<News> news;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final keys = List.generate(8, (_) => GlobalKey());
  final scrollController = ScrollController();
  @override
  void dispose() { scrollController.dispose(); super.dispose(); }
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted && (ModalRoute.of(context)?.settings.name ?? '').contains('section=contact')) go(7); }); }
  void go(int i) {
    if (i == 0 && scrollController.hasClients) { scrollController.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut); return; }
    final ctx = keys[i].currentContext;
    if (ctx != null) Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 550), curve: Curves.easeInOut, alignment: 0.02);
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SingleChildScrollView(controller: scrollController, child: Column(children: [
      _Navigation(go: go),
      KeyedSubtree(key: keys[0], child: _Hero(go: go)),
      KeyedSubtree(key: keys[1], child: const _Science()),
      KeyedSubtree(key: keys[2], child: const _Pipeline()),
      KeyedSubtree(key: keys[3], child: const _Story()),
      KeyedSubtree(key: keys[4], child: const _Team()),
      KeyedSubtree(key: keys[5], child: const _Partners()),
      KeyedSubtree(key: keys[6], child: _LatestNews(news: widget.news)),
      KeyedSubtree(key: keys[7], child: const _Contact()),
      const _ContactDetails(),
      const _PrrSection(),
      _Footer(onContact: () => go(7)),
    ])),
  );
}

class _Navigation extends StatefulWidget {
  const _Navigation({required this.go});
  final void Function(int) go;
  @override
  State<_Navigation> createState() => _NavigationState();
}
class _NavigationState extends State<_Navigation> {
  bool expanded = false;
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 1100;
    final items = <(String, int)>[
      ('Science', 1), ('Pipeline', 2), ('Our story', 3), ('Team', 4), ('Partners', 5), ('News', 6), ('Get in touch', 7),
    ];
    return Container(color: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13), child: Center(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1216),
      child: Column(children: [
        Row(children: [
          InkWell(onTap: () => widget.go(0), child: Image.asset('assets/brand/logo_figma.png', height: 54, width: 142, fit: BoxFit.contain)),
          const Spacer(),
          if (!mobile) ...items.map((e) => Padding(padding: const EdgeInsets.only(left: 16),
            child: e.$2 == 7 ? FilledButton(onPressed: () => widget.go(e.$2), style: FilledButton.styleFrom(backgroundColor: navy, padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 18), minimumSize: const Size(0, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: Text(e.$1, style: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white))) : TextButton(onPressed: () => widget.go(e.$2), child: Text(e.$1, style: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w500, color: navy))))),
          if (mobile) IconButton(onPressed: () => setState(() => expanded = !expanded),
            icon: Icon(expanded ? Icons.close : Icons.menu, color: navy), tooltip: 'Open menu'),
        ]),
        if (mobile && expanded) ...items.map((e) => ListTile(title: Text(e.$1), onTap: () {
          setState(() => expanded = false); WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) widget.go(e.$2); });
        })),
      ])),
    ));
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.go});
  final void Function(int) go;
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;

    if (mobile) {
      // Mobile per Figma: title wraps naturally, body 20px, full-width stacked buttons,
      // image full-width with DNA centred, top/bottom fades blend with surrounding bg.
      return Container(color: ice, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Text block has 24px side padding
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Eyebrow('First-in-class cancer therapeutics'),
            const SizedBox(height: 28),
            Text.rich(TextSpan(
              style: GoogleFonts.newsreader(fontSize: 40, fontWeight: FontWeight.w500, color: navy, height: 46/40, letterSpacing: -0.6),
              children: const [
                TextSpan(text: "Turning cancer’s instability "),
                TextSpan(text: "against it", style: TextStyle(color: teal)),
              ],
            )),
            const SizedBox(height: 28),
            Text(
              'BEAT Therapeutics is a drug discovery and development biotech company dedicated to advancing targeted therapies designed to exploit cancer vulnerabilities and address treatment resistance in hard-to-treat cancers.',
              style: bodyStyle(20).copyWith(height: 32/20),
            ),
            const SizedBox(height: 28),
            ActionPill('Get in touch', onTap: () => go(7), fullWidth: true),
            const SizedBox(height: 12),
            ActionPill('Explore the science', onTap: () => go(1), filled: false, fullWidth: true),
          ]),
        ),
        const SizedBox(height: 40),
        // Image is full-width (no side padding); DNA sits slightly left-of-centre per Figma
        Stack(children: [
          SizedBox(
            height: 420,
            width: double.infinity,
            child: Image.asset('assets/brand/hero_figma.png', fit: BoxFit.cover, alignment: const Alignment(0.55, 0)),
          ),
          // Top fade — blends from ice into image
          Positioned(top: 0, left: 0, right: 0, height: 170,
            child: Container(decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [ice, ice.withValues(alpha: 0)])))),
          // Bottom fade — blends into white (next section is Science on white)
          Positioned(bottom: 0, left: 0, right: 0, height: 90,
            child: Container(decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Colors.white.withValues(alpha: 0), Colors.white])))),
        ]),
      ]));
    }

    // Desktop — Figma Hero/Text uses gap-28 between all children
    final content = Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      const Eyebrow('First-in-class cancer therapeutics'),
      const SizedBox(height: 28),
      Text.rich(TextSpan(style: displayStyle(72, letterSpacing: -1.08, weight: FontWeight.w600), children: [
        const TextSpan(text: "Turning cancer’s\ninstability\n"),
        TextSpan(text: "against it", style: const TextStyle(color: teal)),
      ])),
      const SizedBox(height: 28),
      Text('BEAT Therapeutics is a drug discovery and development biotech company dedicated to advancing targeted therapies designed to exploit cancer vulnerabilities and address treatment resistance in hard-to-treat cancers.', style: bodyStyle(20).copyWith(height: 32/20)),
      const SizedBox(height: 28),
      Wrap(spacing: 16, runSpacing: 12, children: [
        ActionPill('Get in touch', onTap: () => go(7)),
        ActionPill('Explore the science', onTap: () => go(1), filled: false),
      ]),
    ]);
    return Container(color: ice, child: LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      // Image starts at ~42% — behind the text — and bleeds to the right edge.
      // A wide gradient fades it out on the left so it appears from under the text.
      final imageLeft = w * 0.30;
      return SizedBox(height: 680, child: Stack(children: [
        // Image behind everything, bleeds to right edge
        Positioned(left: imageLeft, top: 0, bottom: 0, right: 0,
          child: Image.asset('assets/brand/hero_figma.png', fit: BoxFit.cover, alignment: Alignment.center)),
        // Wide gradient fades the left portion of the image into the background
        Positioned(left: imageLeft, top: 0, bottom: 0, width: w * 0.28,
          child: Container(decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment.centerRight, end: Alignment.centerLeft,
            colors: [ice.withValues(alpha: 0), ice])))),
        // Content on top
        Positioned.fill(child: FrameContainer(paddingTop: 80, paddingBottom: 80,
          child: Row(children: [
            Expanded(flex: 9, child: content),
            const Expanded(flex: 8, child: SizedBox()),
          ]))),
      ]));
    }));
  }
}

class _Science extends StatefulWidget {
  const _Science();
  @override
  State<_Science> createState() => _ScienceState();
}
class _ScienceState extends State<_Science> {
  int stage = 0;
  final titles = const [
    'BRCA1–BARD1 supports DNA repair',
    'BBIT20 disrupts the BRCA1–BARD1 complex',
    'Targeting cancer survival mechanisms',
    'Restoring therapeutic sensitivity',
  ];
  final descriptions = const [
    'The BRCA1–BARD1 complex contributes to DNA repair and helps cells resist genomic stress.',
    'BBIT20 binds to BRCA1, altering its secondary structure and disrupting the BRCA1–BARD1 interaction, leading to impaired DNA repair.',
    'Beyond DNA repair, BBIT20 also affects interconnected pathways involved in tumour survival and treatment resistance, including metabolism, drug efflux and tumour cell plasticity.',
    'BBIT20 enhances cancer-cell sensitivity to anticancer therapies, supporting its potential in hard-to-treat cancers.',
  ];
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;

    // Left side: image only (no duplicate title/description below)
    final visual = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.asset(
        'assets/brand/science_stage_${stage + 1}.png',
        height: mobile ? 220 : 384,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );

    // Right side: numbered list per Figma spec — each item has fixed height
    final progress = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (int i = 0; i < titles.length; i++)
        InkWell(
          onTap: () => setState(() => stage = i),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              height: 130, // Figma: each step is ~118-130px tall regardless of selection state
              child: Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 16),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 50, child: Text('${i + 1}'.padLeft(2, '0'),
                      style: bodyStyle(15, color: teal, weight: FontWeight.w600))),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(titles[i], style: bodyStyle(19, color: navy, weight: FontWeight.w600)),
                    if (i == stage) ...[
                      const SizedBox(height: 8),
                      Text(descriptions[i], style: bodyStyle(14)),
                    ],
                  ])),
                ]),
              ),
            ),
            // Separator: 3px cyan for active, 1px light blue for inactive
            Container(height: i == stage ? 3 : 1,
              color: i == stage ? teal : const Color(0xFFD1E3ED)),
          ]),
        ),
    ]);

    // Mobile-only widgets per Figma mobile FINAL
    final mobileStageBody = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${stage + 1}'.padLeft(2, '0'),
          style: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w600, color: teal)),
        const SizedBox(width: 14),
        Expanded(child: Text(titles[stage],
          // Beat/Subheading smaller variant: Figtree SemiBold ~18-20px
          style: GoogleFonts.figtree(fontSize: 19, fontWeight: FontWeight.w600, color: navy, height: 26/19))),
      ]),
      const SizedBox(height: 14),
      Padding(
        padding: const EdgeInsets.only(left: 33),
        child: Text(descriptions[stage], style: bodyStyle(15).copyWith(height: 1.55)),
      ),
      const SizedBox(height: 24),
      // Next stage — plain text link, all cyan per Figma
      Padding(
        padding: const EdgeInsets.only(left: 33),
        child: InkWell(
          onTap: () => setState(() => stage = (stage + 1) % titles.length),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('Next stage',
              style: GoogleFonts.figtree(fontSize: 14, fontWeight: FontWeight.w500, color: teal)),
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward, size: 16, color: teal),
            const SizedBox(width: 14),
            Text('${stage + 1} / ${titles.length}',
              style: GoogleFonts.figtree(fontSize: 14, fontWeight: FontWeight.w500, color: teal)),
          ]),
        ),
      ),
    ]);

    return Container(color: Colors.white, child: FrameContainer(paddingTop: mobile ? 72 : 112, paddingBottom: mobile ? 72 : 112, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [  // science-start
      const SectionHeading('Science and technology', 'Disrupting DNA repair to expose cancer vulnerabilities'),
      const SizedBox(height: 24),
      mobile
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            visual,
            const SizedBox(height: 24),
            mobileStageBody,
          ])
        : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 10, child: visual),
            const SizedBox(width: 96),
            Expanded(flex: 9, child: progress),
          ]),
      SizedBox(height: mobile ? 32 : 96),
      // Three pillars — horizontal cards on mobile, grid of 3 on desktop
      LayoutBuilder(builder: (context, c) {
        final pillars = <(String, String, String)>[
          ('assets/brand/pillar_01.png', 'First-in-class small molecule', ''),
          ('assets/brand/pillar_02.png', 'Proprietary technology', ''),
          ('assets/brand/pillar_03.png', 'Overcoming therapeutic resistance', ''),
        ];
        if (mobile) {
          return Column(children: pillars.map((p) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: ice,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(children: [
              // Compact cyan outlined circle per Figma mobile
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: cyan, width: 1.4),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Image.asset(p.$1, fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(Icons.science_outlined, size: 20, color: cyan)),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(p.$2,
                style: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w600, color: navy, height: 1.3))),
            ]),
          )).toList());
        }
        return Wrap(
          spacing: 24,
          runSpacing: 24,
          children: pillars.map((p) => SizedBox(
            width: (c.maxWidth - 48) / 3,
            child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
              // Figma: naked icon on white (no circular background)
              SizedBox(
                width: 110, height: 110,
                child: Image.asset(p.$1, fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(Icons.science_outlined, size: 48, color: cyan)),
              ),
              const SizedBox(height: 16),
              // Beat/Subheading: Figtree SemiBold 22px, lineHeight 30
              Text(p.$2, style: GoogleFonts.figtree(fontSize: 22, fontWeight: FontWeight.w600, color: navy, height: 30/22), textAlign: TextAlign.center),
              if (p.$3.isNotEmpty) ...[
                const SizedBox(height: 10),
                // Beat/Body: Figtree Regular 16px, lineHeight 26
                Text(p.$3, style: GoogleFonts.figtree(fontSize: 16, fontWeight: FontWeight.w400, color: slate, height: 26/16), textAlign: TextAlign.center),
              ],
            ]),
          )).toList(),
        );
      }),
    ]))); // science-end
  }
}

class _Pipeline extends StatelessWidget {
  const _Pipeline();
  static const stages = [
    ('Established', 'Discovery & Mechanism', 'Identification of BBIT20 and characterisation of its BRCA1–BARD1-disrupting mechanism.'),
    ('Demonstrated', 'Preclinical Proof-of-Concept', 'Antitumour activity and therapeutic sensitisation demonstrated.'),
    ('Next development priorities', 'Developability & IND-enabling', 'Formulation, CMC, pharmacokinetics and safety studies.'),
    ('Future milestone', 'Phase I', 'First-in-human clinical evaluation.'),
  ];

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 800;
    return Container(color: ice, child: FrameContainer(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading('Pipeline', 'Advancing BBIT20 towards clinical development'),
      mobile
        // Mobile per Figma: single left-aligned column, dot sits above each stage
        // (no horizontal row, no vertical connecting line)
        ? Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: stages.asMap().entries.map((e) {
              final i = e.key; final value = e.value;
              final isLast = i == stages.length - 1;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 48),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _PipelineDot(index: i),
                  const SizedBox(height: 24),
                  Eyebrow(value.$1),
                  const SizedBox(height: 14),
                  Text(value.$2,
                    // Figma Beat/Subheading: Figtree SemiBold 22px, lineHeight 30
                    style: GoogleFonts.figtree(fontSize: 24, fontWeight: FontWeight.w600, color: navy, height: 30/24)),
                  const SizedBox(height: 16),
                  // Figma Beat/Body: Figtree Regular 16px, lineHeight 26
                  Text(value.$3, style: GoogleFonts.figtree(fontSize: 16, fontWeight: FontWeight.w400, color: slate, height: 26/16)),
                ]),
              );
            }).toList())
        : _PipelineTimeline(stages: stages),
      const SizedBox(height: 48),
      Container(height: 1, color: const Color(0xFFCED8E3)),
      const SizedBox(height: 40),
      const _TherapeuticAreas(),
    ])));
  }
}

class _PipelineDot extends StatelessWidget {
  const _PipelineDot({required this.index});
  final int index;
  @override
  Widget build(BuildContext context) {
    // Figma spec:
    // 0 & 1 (past stages): filled navy
    // 2 (current priority): outlined grey
    // 3 (future): outlined cyan
    Color fillColor;
    Color borderColor;
    if (index < 2) {
      fillColor = navy;
      borderColor = navy;
    } else if (index == 2) {
      fillColor = Colors.transparent;
      borderColor = const Color(0xFFCED8E3);
    } else {
      fillColor = Colors.transparent;
      borderColor = cyan;
    }
    return Container(
      width: 16, height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fillColor,
        border: Border.all(color: borderColor, width: 2),
      ),
    );
  }
}

class _PipelineTimeline extends StatelessWidget {
  const _PipelineTimeline({required this.stages});
  final List<(String, String, String)> stages;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(stages.length, (i) {
        final value = stages[i];
        final lineColor = i < 2 ? navy : (i == 2 ? const Color(0xFFCED8E3) : cyan);
        return Expanded(child: Padding(
          padding: const EdgeInsets.only(right: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _PipelineDot(index: i),
              if (i < stages.length - 1)
                Expanded(child: Container(height: 1, color: lineColor)),
            ]),
            const SizedBox(height: 24),
            Eyebrow(value.$1),
            const SizedBox(height: 14),
            Text(value.$2,
              // Beat/Subheading: Figtree SemiBold 22px, lineHeight 30
              style: GoogleFonts.figtree(fontSize: 22, fontWeight: FontWeight.w600, color: navy, height: 30/22)),
            const SizedBox(height: 12),
            // Beat/Body: Figtree Regular 16px, lineHeight 26
            Text(value.$3, style: GoogleFonts.figtree(fontSize: 16, fontWeight: FontWeight.w400, color: slate, height: 26/16)),
          ]),
        ));
      }),
    );
  }
}

class _TherapeuticAreas extends StatefulWidget {
  const _TherapeuticAreas();
  @override
  State<_TherapeuticAreas> createState() => _TherapeuticAreasState();
}
class _TherapeuticAreasState extends State<_TherapeuticAreas> {
  int selected = 0;
  final titles = const ['Ovarian Cancer', 'Triple-Negative Breast Cancer', 'Pancreatic Cancer', 'Advanced Prostate Cancer'];
  final texts = const [
    'Activity across different BRCA backgrounds and resistant preclinical models, including patient-derived organoids and xenografts. Therapeutic sensitisation to platinum-based chemotherapy, taxanes and PARP inhibitors.',
    'Preclinical evidence of BRCA1–BARD1 disruption, impaired DNA repair and enhanced responses to selected DNA-damaging treatments.',
    'Published evidence of antitumour activity, including in patient-derived organoids and xenografts, modulation of invasion-associated mechanisms and enhanced therapeutic responses to olaparib and gemcitabine.',
    'Research ongoing',
  ];
  List<({String label, String url, String year})> _publicationsFor(int i) {
    switch (i) {
      case 0: return [
        (label: 'Raimundo et al. — British Journal of Pharmacology', url: 'https://doi.org/10.1111/bph.15506', year: '2021'),
        (label: 'Matos et al. — Molecular Cancer', url: 'https://doi.org/10.1186/s12943-026-02847-8', year: '2026'),
      ];
      case 1: return [
        (label: 'Raimundo et al. — British Journal of Pharmacology', url: 'https://doi.org/10.1111/bph.15506', year: '2021'),
      ];
      case 2: return [
        (label: 'Calheiros et al. — Journal of Experimental & Clinical Cancer Research', url: 'https://doi.org/10.1186/s13046-025-03389-5', year: '2025'),
      ];
      default: return [];
    }
  }

  Widget _tabCard({required int index, required bool mobile}) {
    final isSelected = selected == index;
    return InkWell(
      onTap: () => setState(() => selected = index),
      child: Container(
        padding: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(
          color: isSelected ? cyan : const Color(0xFFCED8E3),
          width: isSelected ? 2 : 1,
        ))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${index+1}'.padLeft(2, '0'),
              style: GoogleFonts.figtree(fontSize: 13, fontWeight: FontWeight.w600, color: cyan)),
            const Icon(Icons.north_east, size: 16, color: cyan),
          ]),
          const SizedBox(height: 16),
          Text(titles[index],
            style: GoogleFonts.figtree(fontSize: mobile ? 16 : 17, fontWeight: FontWeight.w600, color: navy, height: 1.3)),
        ]),
      ),
    );
  }

  Widget _detail({required bool mobile}) {
    final pubs = _publicationsFor(selected);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (mobile) ...[
        Text(titles[selected],
          style: GoogleFonts.newsreader(fontSize: 26, fontWeight: FontWeight.w400, color: navy, height: 1.2)),
        const SizedBox(height: 16),
        Text(texts[selected], style: bodyStyle(16).copyWith(height: 1.6)),
        if (pubs.isNotEmpty) ...[
          const SizedBox(height: 28),
          const Eyebrow('Supporting publications'),
          const SizedBox(height: 4),
          for (final p in pubs) _pubLink(p, mobile: true),
        ],
      ] else ...[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 7, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titles[selected],
              style: GoogleFonts.newsreader(fontSize: 34, fontWeight: FontWeight.w400, color: navy, height: 1.15)),
            const SizedBox(height: 18),
            Text(texts[selected], style: bodyStyle(16).copyWith(height: 1.6)),
          ])),
          const SizedBox(width: 60),
          Expanded(flex: 6, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (pubs.isNotEmpty) ...[
              const Eyebrow('Supporting publications'),
              const SizedBox(height: 4),
              for (int idx = 0; idx < pubs.length; idx++)
                _pubLink(pubs[idx], showDivider: idx < pubs.length - 1),
            ],
          ])),
        ]),
      ],
    ]);
  }

  Widget _pubLink(({String label, String url, String year}) p, {bool showDivider = false, bool mobile = false}) {
    if (mobile) {
      // Mobile: single cyan text block "Label, Year" — tightly stacked, no divider
      return InkWell(
        onTap: () => openExternal(p.url),
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('${p.label}, ${p.year}',
            style: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w500, color: teal, height: 1.45)),
        ),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      InkWell(
        onTap: () => openExternal(p.url),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text(p.label,
                style: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w500, color: navy))),
              const SizedBox(width: 12),
              const Icon(Icons.north_east, size: 15, color: cyan),
            ]),
            const SizedBox(height: 4),
            Text(p.year, style: bodyStyle(13)),
          ]),
        ),
      ),
      if (showDivider) Container(height: 1, color: const Color(0xFFE2EAF0)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Eyebrow('Therapeutic areas'),
      const SizedBox(height: 32),
      if (mobile) ...[
        // Mobile: compact left-aligned pager ← 1/4 →, then detail
        Row(mainAxisSize: MainAxisSize.min, children: [
          InkWell(
            onTap: () => setState(() => selected = (selected + 3) % 4),
            child: const Padding(padding: EdgeInsets.all(4),
              child: Icon(Icons.arrow_back, color: cyan, size: 20)),
          ),
          const SizedBox(width: 14),
          Text('${selected + 1} / 4', style: GoogleFonts.figtree(fontSize: 14, fontWeight: FontWeight.w600, color: cyan)),
          const SizedBox(width: 14),
          InkWell(
            onTap: () => setState(() => selected = (selected + 1) % 4),
            child: const Padding(padding: EdgeInsets.all(4),
              child: Icon(Icons.arrow_forward, color: cyan, size: 20)),
          ),
        ]),
        const SizedBox(height: 28),
        _detail(mobile: true),
      ] else ...[
        // Desktop: 4 tabs in a row, detail below
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: List.generate(4, (i) =>
          Expanded(child: Padding(
            padding: EdgeInsets.only(right: i == 3 ? 0 : 24),
            child: _tabCard(index: i, mobile: false),
          )),
        )),
        const SizedBox(height: 48),
        _detail(mobile: false),
      ],
    ]);
  }
}

class _Story extends StatelessWidget {
  const _Story();
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    final copy = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading('Our story', 'A discovery with roots in Mozambique'),
      Text('Founded in 2023 as a University of Porto spin-off, BEAT Therapeutics emerged from a shared ambition to translate cancer research into new therapeutic opportunities.', style: bodyStyle(17)),
      const SizedBox(height: 22),
      Text('Our scientific journey is connected to Tabernaemontana elegans, a plant found in Mozambique and a natural source of dregamine, a monoterpene indole alkaloid.', style: bodyStyle(17)),
      const SizedBox(height: 22),
      Text('Dregamine provided the chemical foundation for the development of BBIT20, a semisynthetic derivative that is now being investigated for its ability to interfere with cancer-cell DNA repair.', style: bodyStyle(17)),
      const SizedBox(height: 22),
      Text('Today, BEAT Therapeutics brings together scientific, pharmaceutical and clinical expertise to advance this research towards the development of new treatment strategies for hard-to-treat cancers.', style: bodyStyle(17)),
    ]);
    final officialPlant = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        'assets/brand/our_story_plant.jpg',
        width: double.infinity,
        height: mobile ? 340 : 440,
        fit: BoxFit.cover,
        // Per Figma: little sky on top, more trunk/roots visible at the bottom
        alignment: const Alignment(0, 0.4),
        errorBuilder: (context, error, stack) => Container(
          height: mobile ? 340 : 440, color: ice, alignment: Alignment.center,
          child: Text('Approved Tabernaemontana elegans photograph\nExport from Figma (Our story)',
            textAlign: TextAlign.center, style: bodyStyle(14)),
        ),
      ),
    );
    return FrameContainer(child: mobile
      ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [officialPlant, const SizedBox(height: 28), copy])
      // Desktop: image's top edge sits at the vertical middle of the headline.
      : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Padding(
            padding: const EdgeInsets.only(top: 96),
            child: officialPlant,
          )),
          const SizedBox(width: 36),
          Expanded(child: copy),
        ]));
  }
}

class _Team extends StatefulWidget {
  const _Team();
  @override
  State<_Team> createState() => _TeamState();
}
class _TeamState extends State<_Team> {
  final Set<int> expanded = {};
  static const members = [
    (
      'Ana Catarina Matos', 'Chief Operating Officer (COO)', 'assets/photos/ana.png',
      'PhD in Molecular and Cellular Biotechnology from the University of Porto, with a strong background in biochemistry, pharmacology and cancer research. Combines scientific expertise with experience in translational research, biotechnology innovation, project management and business development.',
      'https://www.linkedin.com/in/ana-catarina-matos-772a73198/', 'https://orcid.org/0000-0002-5330-1005', 'mailto:catarina.matos@beattherapeutics.com'
    ),
    (
      'Lucília Saraiva', 'Co-founder & Chief Scientific Officer (CSO)', 'assets/photos/lucilia.png',
      'Associate Professor with Habilitation at the Faculty of Pharmacy of the University of Porto and an expert in drug discovery and cancer pharmacology. Her expertise has led to the development of 3 candidate therapeutics, 6 patents and over 150 scientific articles.',
      'https://www.linkedin.com/in/luc%C3%ADlia-saraiva-765127284/', 'https://orcid.org/0000-0002-9531-4939', 'mailto:lucilia.saraiva@beattherapeutics.com'
    ),
    (
      'Hugo Prazeres', 'Co-founder & Chief Business Development Officer (CBDO)', 'assets/photos/hugo.png',
      'PhD in Biomedicine, MBA, entrepreneur. Deep scientific background in cancer. Over 8 years of experience as head of a precision medicine testing lab at a reference oncology hospital, and over 15 years transitioning innovation to industry.',
      'https://www.linkedin.com/in/hugo-prazeres-890b5830/', 'https://orcid.org/0000-0002-5504-6642', 'mailto:hugo.prazeres@beattherapeutics.com'
    ),
    (
      'Ângela Carvalho', 'Co-founder & Non-executive Director', 'assets/photos/angela.png',
      'Biotech entrepreneur with a background in cancer precision medicine and a PhD in Biomedical Engineering. With over 5 years of diverse management experience, Carvalho also holds expertise in tech transfer and supporting early-stage start-ups. Committed to translating scientific innovations into impactful solutions that improve patient outcomes.',
      'https://www.linkedin.com/in/angela-carvalho-phd/', 'https://orcid.org/0000-0002-4837-6539', 'mailto:angela.carvalho@beattherapeutics.com'
    ),
    (
      'Maria-José Umbelino', 'Co-founder & Chemistry Officer', 'assets/photos/majose.png',
      'Full Professor of Medicinal and Organic Chemistry at the Faculty of Pharmacy, University of Lisbon. Large experience in the discovery of anticancer plant-derived compounds, through isolation and molecular derivatisation. Has authored more than 200 scientific articles and book chapters.',
      'https://www.linkedin.com/in/maria-jos%C3%A9-u-81494237/', 'https://orcid.org/0000-0002-8742-1486', 'mailto:mjuferreira@beattherapeutics.com'
    ),
    (
      'Lúcio Lara Santos', 'Co-founder & Clinical Officer', 'assets/photos/lucio.png',
      'Surgical Oncologist. Head of the Surgical Oncology Department and the Experimental Pathology and Therapeutics research group at IPO-Porto. Conducts translational oncology research and is responsible for 2 preclinical and clinical research projects.',
      'https://www.linkedin.com/in/lucio-lara-santos-aaba7517/', 'https://orcid.org/0000-0002-0521-5655', 'mailto:lucio.santos@beattherapeutics.com'
    ),
  ];
  Widget _buildCard(int i, {required bool mobile}) {
    final m = members[i];
    final isExpanded = expanded.contains(i);

    final icons = Row(mainAxisSize: MainAxisSize.min, children: [
      IconButton(tooltip: 'LinkedIn — ${m.$1}', onPressed: () => openExternal(m.$5),
        padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
        icon: const Text('in', style: TextStyle(color: navy, fontSize: 16, fontWeight: FontWeight.bold))),
      const SizedBox(width: 18),
      IconButton(tooltip: 'ORCID — ${m.$1}', onPressed: () => openExternal(m.$6),
        padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
        icon: const Text('iD', style: TextStyle(color: Color(0xFF668B17), fontSize: 15, fontWeight: FontWeight.bold))),
      const SizedBox(width: 18),
      IconButton(tooltip: 'Email — ${m.$1}', onPressed: () => openExternal(m.$7),
        padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
        icon: const Icon(Icons.mail_outline, color: slate, size: 17)),
    ]);

    final moreButton = TextButton(
      onPressed: () => setState(() => expanded.add(i)),
      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      child: Text('More  +', style: GoogleFonts.figtree(fontSize: 14, fontWeight: FontWeight.w500, color: teal)),
    );

    final closeButton = TextButton(
      onPressed: () => setState(() => expanded.remove(i)),
      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      child: Text('Close  ×', style: GoogleFonts.figtree(fontSize: 14, fontWeight: FontWeight.w500, color: teal)),
    );

    final headerRow = Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
      CircleAvatar(radius: 43, backgroundColor: const Color(0xFFE8F0F5),
        backgroundImage: m.$3.isNotEmpty ? AssetImage(m.$3) : null,
        child: m.$3.isEmpty ? const Icon(Icons.person_outline, size: 34, color: slate) : null),
      const SizedBox(width: 18),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(m.$1, style: GoogleFonts.figtree(fontSize: 18, fontWeight: FontWeight.w700, color: navy)),
        const SizedBox(height: 6),
        Text(m.$2, style: GoogleFonts.figtree(fontSize: 14, fontWeight: FontWeight.w400, color: slate, height: 22/14)),
      ])),
      // Desktop: icons sit at the top-right next to name/role.
      // Mobile: icons stay in the footer row (rendered below).
      if (!mobile) Padding(padding: const EdgeInsets.only(left: 12), child: icons),
    ]);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        headerRow,
        const SizedBox(height: 18),
        if (!mobile || isExpanded) ...[
          Text(m.$4, style: GoogleFonts.figtree(fontSize: 14, fontWeight: FontWeight.w400, color: slate, height: 22/14)),
          const SizedBox(height: 18),
        ],
        // Mobile footer: More/Close left, icons right. Desktop: none (icons are up top).
        if (mobile) ...[
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(left: 104),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              isExpanded ? closeButton : moreButton,
              icons,
            ]),
          ),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    return Container(color: ice, child: FrameContainer(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading('Team', 'The people advancing BBIT20'),
      if (mobile)
        Column(children: [
          for (int i = 0; i < members.length; i++) Padding(
            padding: EdgeInsets.only(bottom: i == members.length - 1 ? 0 : 17),
            child: _buildCard(i, mobile: true),
          ),
        ])
      else
        // Desktop: 2 rows of 3 cards, each row IntrinsicHeight so cards align
        Column(children: [
          for (int r = 0; r < (members.length / 3).ceil(); r++) Padding(
            padding: EdgeInsets.only(bottom: r == (members.length / 3).ceil() - 1 ? 0 : 17),
            child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (int c = 0; c < 3; c++) ...[
                if (r * 3 + c < members.length)
                  Expanded(child: _buildCard(r * 3 + c, mobile: false))
                else
                  const Expanded(child: SizedBox()),
                if (c < 2) const SizedBox(width: 17),
              ],
            ])),
          ),
        ]),
    ])));
  }
}

class _Partners extends StatelessWidget {
  const _Partners();
  static const awards = [
    '00_portugal_ventures.png', '01_womentecheu.png', '02_gilead_genese.jpg',
    '03_bluepharma_innovation_award.png', '04_eit_health_innostars.png',
    '05_startup_ole.png', '06_bip_acceleration.png', '07_ready2scale.jpg',
    '08_ui_can.png', '09_iup25k.png', '10_innov_id.jpg',
    '11_premio_jovem_empreendedor.jpg', '12_prr.png', '13_born_from_knowledge.png',
    '14_os_melhores_as_maiores.png',
    // NOTE: '15_eit_health_european.png' removed from rotation — not in current
    // Figma design. Asset file kept in assets/partners/figma/ for future reuse.
  ];
  static const network = [
    '16_ffup.png', '17_i3s.png', '18_fful.png', '19_uptec.png',
    '20_u_porto_spin_off.png', '21_universidade_pedagogica_de_maputo.png',
    '22_mog.png',
  ];
  Widget logoRail(List<String> items) => SizedBox(
    height: 110,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(width: 40),
      // Figma exports came in at ~108px tall (1x). Use their natural size
      // via BoxFit.contain inside a 180×110 slot so wide and vertical marks
      // (Os Melhores is 62×108) both fit without upscaling or overflow.
      itemBuilder: (context, i) => SizedBox(
        width: 180,
        child: Center(child: Image.asset(
          'assets/partners/figma/${items[i]}',
          fit: BoxFit.contain,
        )),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => FrameContainer(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('Investment, Funding & Awards', style: bodyStyle(18, color: navy, weight: FontWeight.w700)),
    const SizedBox(height: 12),
    logoRail(awards),
    const SizedBox(height: 44),
    Text('Research & Innovation Network', style: bodyStyle(18, color: navy, weight: FontWeight.w700)),
    const SizedBox(height: 12),
    logoRail(network),
  ]));
}

class NewsArtwork extends StatelessWidget {
  const NewsArtwork({super.key, required this.article, this.height = 215, this.full = false});
  final News article;
  final double height;
  final bool full;
  @override
  Widget build(BuildContext context) => Container(height: height, width: double.infinity, color: Colors.white,
    child: Image.asset(full ? (article.articleImage ?? article.image) : article.image, fit: BoxFit.contain, errorBuilder: (context, error, stack) =>
      Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.image_outlined, color: slate, size: 28), const SizedBox(height: 8),
        Text(article.title,
          textAlign: TextAlign.center, style: bodyStyle(14, color: navy)),
        Text('Image could not be loaded', style: bodyStyle(10)),
      ])),
    ));
}

class NewsCard extends StatelessWidget {
  const NewsCard({super.key, required this.article, this.width = 360});
  final News article;
  final double width;
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    return SizedBox(width: width, child: Material(
      color: Colors.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE3EAF1), width: 1),
        ),
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, '/news/${article.id}'),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Edge-to-edge image; outer card clips the top corners
            NewsArtwork(article: article, height: mobile ? 220 : 260),
            Padding(
              padding: const EdgeInsets.fromLTRB(26, 28, 26, 28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${article.category.toUpperCase()}   ·   ${article.date.toUpperCase()}',
                  style: GoogleFonts.figtree(fontSize: 12, fontWeight: FontWeight.w600, color: cyan, letterSpacing: 1.0)),
                const SizedBox(height: 18),
                Text(article.title,
                  style: GoogleFonts.newsreader(fontSize: mobile ? 24 : 26, fontWeight: FontWeight.w500, color: navy, height: 32/26)),
                const SizedBox(height: 14),
                Text(article.summary,
                  style: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w400, color: slate, height: 24/15)),
                const SizedBox(height: 22),
                Row(children: [
                  Text('Read story',
                    style: GoogleFonts.figtree(fontSize: 14, fontWeight: FontWeight.w600, color: navy)),
                  const SizedBox(width: 8),
                  const Icon(Icons.north_east, color: cyan, size: 15),
                ]),
              ]),
            ),
          ]),
        ),
      ),
    ));
  }
}

class NewsGrid extends StatelessWidget {
  const NewsGrid({super.key, required this.news});
  final List<News> news;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final columns = constraints.maxWidth >= 1000 ? 3 : (constraints.maxWidth >= 690 ? 2 : 1);
    final width = (constraints.maxWidth - (columns - 1) * 22) / columns;
    return Wrap(spacing: 22, runSpacing: 22, children: [for (final article in news) SizedBox(height: columns == 1 ? (width < 312 ? 580 : 520) : 550, child: NewsCard(article: article, width: width))]);
  });
}

class _LatestNews extends StatefulWidget {
  const _LatestNews({required this.news});
  final List<News> news;
  @override
  State<_LatestNews> createState() => _LatestNewsState();
}
class _LatestNewsState extends State<_LatestNews> {
  final controller = PageController();
  int selected = 0;
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    final count = widget.news.length;

    final viewAllLink = InkWell(
      onTap: () => Navigator.pushNamed(context, '/news'),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.north_east, color: cyan, size: 16),
        const SizedBox(width: 8),
        Text('View all',
          style: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w500, color: navy)),
      ]),
    );

    return Container(color: ice, child: FrameContainer(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (mobile) ...[
        const Eyebrow('Newsroom'),
        const SizedBox(height: 20),
        // Mobile uses the shorter headline "Latest News"
        Text('Latest News',
          style: GoogleFonts.newsreader(fontSize: 34, fontWeight: FontWeight.w300, color: navy, height: 42/34, letterSpacing: -0.34)),
        const SizedBox(height: 28),
        SizedBox(height: MediaQuery.sizeOf(context).width < 360 ? 580 : 540, child: PageView.builder(
          controller: controller,
          onPageChanged: (i) => setState(() => selected = i),
          itemCount: count,
          itemBuilder: (context, i) => NewsCard(article: widget.news[i], width: double.infinity),
        )),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          InkWell(
            onTap: () => controller.animateToPage((selected - 1 + count) % count,
              duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
            child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.chevron_left, color: cyan, size: 22)),
          ),
          const SizedBox(width: 20),
          Text('${(selected+1).toString().padLeft(2, '0')} / ${count.toString().padLeft(2, '0')}',
            style: GoogleFonts.figtree(fontSize: 14, fontWeight: FontWeight.w600, color: cyan)),
          const SizedBox(width: 20),
          InkWell(
            onTap: () => controller.animateToPage((selected + 1) % count,
              duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
            child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.chevron_right, color: cyan, size: 22)),
          ),
        ]),
        const SizedBox(height: 24),
        viewAllLink,
      ] else ...[
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          const Expanded(child: SectionHeading('Newsroom', 'Latest News from BEAT Therapeutics')),
          Padding(padding: const EdgeInsets.only(bottom: 44), child: viewAllLink),
        ]),
        NewsGrid(news: widget.news.take(3).toList()),
      ],
    ])));
  }
}

class _Contact extends StatefulWidget {
  const _Contact();
  @override
  State<_Contact> createState() => _ContactState();
}
class _ContactState extends State<_Contact> {
  final keyForm = GlobalKey<FormState>();
  final name = TextEditingController(), email = TextEditingController(), organisation = TextEditingController(), message = TextEditingController();
  bool sending = false;
  String feedback = '';
  @override
  void dispose() {
    name.dispose(); email.dispose(); organisation.dispose(); message.dispose(); super.dispose();
  }
  Future<void> submit() async {
    if (!(keyForm.currentState?.validate() ?? false)) {
      setState(() => feedback = 'Please complete the required fields.'); return;
    }
    setState(() { sending = true; feedback = ''; });
    try {
      final response = await http.post(Uri.base.resolve('/api/contact'), headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name':name.text.trim(),'email':email.text.trim(),'organisation':organisation.text.trim(),
          'message':message.text.trim(),'consent':true,'website':''}));
      if (!mounted) return;
      setState(() => feedback = response.statusCode == 200 ?
        'Thank you for contacting BEAT Therapeutics. Your message has been received, and our team will get back to you.' :
        'The form is not available yet. Please email info@beattherapeutics.com.');
      if (response.statusCode == 200) { keyForm.currentState?.reset(); name.clear(); email.clear(); organisation.clear(); message.clear(); }
    } catch (_) { if (mounted) setState(() => feedback = 'Please contact us directly at info@beattherapeutics.com.'); }
    if (mounted) setState(() => sending = false);
  }
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    Widget field(String label, String placeholder, TextEditingController ctrl,
        {bool required = false, int lines = 1, TextInputType? keyboard}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.toUpperCase(), style: GoogleFonts.figtree(
              fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 1.04, color: slate)),
          const SizedBox(height: 8),
          TextFormField(
            controller: ctrl, maxLines: lines, keyboardType: keyboard,
            style: GoogleFonts.figtree(fontSize: 15, color: navy),
            validator: (s) {
              if (required && (s == null || s.trim().isEmpty)) return 'Required field';
              if (keyboard == TextInputType.emailAddress &&
                  !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(s ?? ''))
                return 'Enter a valid email address';
              return null;
            },
            decoration: InputDecoration(
              hintText: placeholder,
              hintStyle: GoogleFonts.figtree(fontSize: 15, color: const Color(0xFFB1BCCC)),
              filled: true, fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCDD5DF))),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: cyan)),
              errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.redAccent)),
              focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.redAccent)),
            ),
          ),
        ]),
      );

    final form = Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Form(key: keyForm, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        field('Name', 'Your name', name, required: true),
        field('Email', 'you@company.com', email, required: true, keyboard: TextInputType.emailAddress),
        field('Organisation (optional)', 'Your organisation', organisation),
        field('Message', 'How can we help?', message, required: true, lines: 5),
        const SizedBox(height: 4),
        RichText(text: TextSpan(style: bodyStyle(13), children: [
          const TextSpan(text: 'By sending this message you agree that BEAT Therapeutics may use your details to reply to you. See our '),
          WidgetSpan(child: GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/privacy'),
            child: Text('Privacy Policy', style: bodyStyle(13, color: navy, weight: FontWeight.w600)),
          )),
          const TextSpan(text: '.'),
        ])),
        const SizedBox(height: 22),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton(
            onPressed: sending ? null : submit,
            style: FilledButton.styleFrom(
              backgroundColor: navy,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              minimumSize: const Size(0, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              textStyle: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            child: Text(sending ? 'Sending...' : 'Send message'),
          ),
        ),
        if (feedback.isNotEmpty) Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Text(feedback, style: GoogleFonts.figtree(fontSize: 14, color: slate, height: 22/14)),
        ),
      ])),
    );

    final copy = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Eyebrow('Contact'),
      const SizedBox(height: 20),
      // Beat/H2 but on dark bg
      Text("Let's advance the next generation of cancer therapies",
        style: GoogleFonts.newsreader(
          fontSize: mobile ? 34 : 48,
          fontWeight: FontWeight.w300,
          color: Colors.white,
          height: 56/48,
          letterSpacing: mobile ? -0.34 : -0.48,
        )),
      const SizedBox(height: 32),
      Text('We welcome discussions with investors, pharmaceutical companies and potential strategic partners interested in supporting the development of BBIT20.',
          style: GoogleFonts.figtree(fontSize: 16, fontWeight: FontWeight.w400, color: const Color(0xFFBDCAD9), height: 26/16)),
      const SizedBox(height: 22),
      Text("Interested in investment, collaboration or partnership opportunities? We'd love to hear from you.",
          style: GoogleFonts.figtree(fontSize: 16, fontWeight: FontWeight.w400, color: const Color(0xFFBDCAD9), height: 26/16)),
    ]);

    return Container(
      color: navy,
      child: FrameContainer(
        child: mobile
          ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [copy, const SizedBox(height: 40), form])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: copy),
              const SizedBox(width: 70),
              Expanded(child: form),
            ]),
      ),
    );
  }
}

class _ContactDetails extends StatelessWidget {
  const _ContactDetails();
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    final valueStyle = GoogleFonts.figtree(fontSize: 16, fontWeight: FontWeight.w600, color: navy, height: 24/16);
    // Mobile uses a tighter gap between eyebrow and value (per Figma).
    final gapEyebrowValue = mobile ? 6.0 : 14.0;
    final entries = <Widget>[
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Eyebrow('Address'),
        SizedBox(height: gapEyebrowValue),
        Text('Rua Alfredo Allen 455/461\n4200-135 Porto, Portugal', style: valueStyle),
      ]),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Eyebrow('Email'),
        SizedBox(height: gapEyebrowValue),
        InkWell(
          onTap: () => openExternal('mailto:info@beattherapeutics.com'),
          child: Text('info@beattherapeutics.com', style: valueStyle),
        ),
      ]),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Eyebrow('Follow us'),
        SizedBox(height: gapEyebrowValue),
        InkWell(
          onTap: () => openExternal('https://www.linkedin.com/company/beat-therapeutics/'),
          child: Text('BEAT Therapeutics on LinkedIn', style: valueStyle),
        ),
      ]),
    ];
    return Container(color: ice, child: FrameContainer(
      paddingTop: mobile ? 48 : 64,
      paddingBottom: mobile ? 24 : 48,
      child: mobile
        // SizedBox forces the Column to use full width (otherwise FrameContainer's
        // Center would centre narrow content horizontally and offset it from the
        // 24px side margin used by the rest of the footer).
        ? SizedBox(
            width: double.infinity,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (int i = 0; i < entries.length; i++) Padding(
                padding: EdgeInsets.only(bottom: i == entries.length - 1 ? 0 : 16),
                child: entries[i],
              ),
            ]),
          )
        // Desktop: 3 equal columns; last column right-aligns its contents so
        // FOLLOW US ends flush with the right edge of the frame (per Figma).
        : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: entries[0]),
            Expanded(child: entries[1]),
            Expanded(child: Align(alignment: Alignment.centerRight, child: entries[2])),
          ]),
    ));
  }
}

class _PrrSection extends StatelessWidget {
  const _PrrSection();
  static String get _fichaPdfUrl => Uri.base.resolve('/assets/files/ficha_de_projeto.pdf').toString();
  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 900;
    final linkStyle = GoogleFonts.figtree(fontSize: 13, color: cyan, height: 20/13);
    final links = Column(
      crossAxisAlignment: narrow ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () => openExternal('https://recuperarportugal.gov.pt/'),
          child: Text('Mais informação em recuperarportugal.gov.pt', style: linkStyle),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () => openExternal(_fichaPdfUrl),
          child: Text('Ficha de Projeto', style: linkStyle.copyWith(fontWeight: FontWeight.w600)),
        ),
      ],
    );
    return Container(
      width: double.infinity,
      color: ice,
      child: FrameContainer(
        paddingTop: 24,
        paddingBottom: 24,
        child: narrow
            ? SizedBox(
                width: double.infinity,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Image.asset('assets/prr/BARRA_LOGOS-01.png', height: 44, fit: BoxFit.contain),
                  ),
                  const SizedBox(height: 16),
                  links,
                ]),
              )
            : Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.center, children: [
                Image.asset('assets/prr/BARRA_LOGOS-01.png', height: 56),
                links,
              ]),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({this.onContact});
  final VoidCallback? onContact;

  Widget _link(BuildContext context, String label, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: Text(label,
      style: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w500, color: navy)),
  );

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    final sep = Text(' · ',
      style: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w400, color: slate));

    final rightCol = Column(
      crossAxisAlignment: mobile ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text('BEAT Therapeutics · A University of Porto spin-off',
          style: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w400, color: navy, height: 24/15)),
        const SizedBox(height: 2),
        Text("Turning cancer's instability against it.",
          style: GoogleFonts.figtree(fontSize: 15, fontWeight: FontWeight.w400, color: navy, height: 24/15)),
        const SizedBox(height: 16),
        Wrap(
          alignment: mobile ? WrapAlignment.start : WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _link(context, 'Contact', onContact ?? () => Navigator.pushNamed(context, '/?section=contact')),
            sep,
            _link(context, 'LinkedIn', () => openExternal('https://www.linkedin.com/company/beat-therapeutics/')),
            sep,
            _link(context, 'Privacy Policy', () => Navigator.pushNamed(context, '/privacy')),
          ],
        ),
        const SizedBox(height: 10),
        Text('© 2026 BEAT Therapeutics. All rights reserved.',
          style: GoogleFonts.figtree(fontSize: 14, fontWeight: FontWeight.w400, color: slate, height: 22/14)),
      ],
    );

    return Container(
      color: ice,
      child: FrameContainer(
        paddingTop: 48,
        paddingBottom: 56,
        child: mobile
          ? SizedBox(
              width: double.infinity,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Image.asset('assets/brand/logo_figma.png', width: 150, height: 60, fit: BoxFit.contain),
                const SizedBox(height: 28),
                rightCol,
              ]),
            )
          : Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Image.asset('assets/brand/logo_figma.png', width: 170, height: 68, fit: BoxFit.contain),
              const Spacer(),
              rightCol,
            ]),
      ),
    );
  }
}

class NewsArchive extends StatelessWidget {
  const NewsArchive({super.key, required this.news});
  final List<News> news;
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Image.asset('assets/brand/logo_figma.png', width: 160, height: 56, fit: BoxFit.contain),
    leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pushNamed(context, '/'))),
    body: SingleChildScrollView(child: Column(children: [
      FrameContainer(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionHeading('Newsroom', 'Latest News'),
        NewsGrid(news: news),
      ])),
    ])));
}

class NewsArticle extends StatelessWidget {
  const NewsArticle({super.key, required this.article});
  final News article;
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 760;
    return Scaffold(appBar: AppBar(automaticallyImplyLeading: false, backgroundColor: Colors.white, title: InkWell(onTap: () => Navigator.pushNamed(context, '/'), child: Image.asset('assets/brand/logo_figma.png', width: 160, height: 56, fit: BoxFit.contain)), actions: [TextButton.icon(onPressed: () => Navigator.pushNamed(context, '/news'), icon: const Icon(Icons.arrow_back, size: 15), label: const Text('All news')), const SizedBox(width: 24)]),
      body: SingleChildScrollView(child: Column(children: [FrameContainer(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [
        Eyebrow('${article.category} · ${article.articleDate ?? article.date}'), const SizedBox(height: 16),
        Text(article.headline, style: displayStyle(mobile ? 38 : 58)), const SizedBox(height: 24),
        Text.rich(TextSpan(style: bodyStyle(mobile ? 16 : 20, color: const Color(0xFF505F7C)), children: [
          if (article.standfirst.contains('Molecular Cancer')) ...[TextSpan(text: article.standfirst.split('Molecular Cancer').first), const TextSpan(text: 'Molecular Cancer', style: TextStyle(fontStyle: FontStyle.italic)), TextSpan(text: article.standfirst.split('Molecular Cancer').last)] else TextSpan(text: article.standfirst),
        ])),
        const SizedBox(height: 38), NewsArtwork(article: article, full: true, height: article.articleImage != null ? (mobile ? 428 : 750) : (mobile ? 205 : 330)),
        const SizedBox(height: 40),
        for (int i = 0; i < article.body.length; i++) ...[
          if (i == 1 && article.findings.isNotEmpty) ...[
            Text(article.findingsHeading ?? '', style: bodyStyle(mobile ? 15 : 18, weight: FontWeight.w600)),
            const SizedBox(height: 16),
            for (final finding in article.findings) Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('•  ', style: bodyStyle(mobile ? 15 : 18)), Expanded(child: Text(finding, style: bodyStyle(mobile ? 15 : 18)))])),
            const SizedBox(height: 16),
          ],
          Padding(padding: const EdgeInsets.only(bottom: 20), child: Text(article.body[i], style: bodyStyle(mobile ? 15 : 18))),
        ],
        if (article.id != 'ena-2026') ...[
          const SizedBox(height: 20),
          for (final link in article.links) TextButton(onPressed: () => openExternal(link['url'] ?? ''), child: Text('${link['label']}  ↗', style: bodyStyle(15, color: navy, weight: FontWeight.w600))),
        ] else if (article.links.isNotEmpty) ...[
          const SizedBox(height: 25), const Eyebrow('Presented research'),
          const SizedBox(height: 15),
          for (final link in article.links)
            Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: ice, borderRadius: BorderRadius.circular(8)),
              child: InkWell(onTap: () => openExternal(link['url'] ?? ''), child: Row(children: [Expanded(child: Text(link['label'] ?? 'Read more', style: bodyStyle(15, color: navy))),
                const Icon(Icons.north_east, color: cyan)]))),
        ],
      ]))])));
  }
}

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Privacy Policy')),
    body: SingleChildScrollView(child: FrameContainer(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SectionHeading('Legal', 'Privacy Policy — review required before publication'),
      Text('This page is an editorial placeholder. BEAT Therapeutics must approve a complete GDPR-compliant privacy policy covering the legal basis, data controller, recipients, retention, data subject rights, contact details and cookie/analytics practices before the site is made public.', style: bodyStyle(17)),
      const SizedBox(height: 18),
      Text('The contact form currently collects name, email address, optional organisation, message and confirmation that the privacy notice was acknowledged. It sends this information to a configured email service after successful submission.', style: bodyStyle(16)),
      const SizedBox(height: 18),
      TextButton(onPressed: () => openExternal('mailto:info@beattherapeutics.com'), child: const Text('Contact BEAT Therapeutics')),
    ]))));
}
