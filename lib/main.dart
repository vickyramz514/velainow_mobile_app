import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'blocks.dart';
import 'demo_data.dart';
import 'design_system.dart';
import 'screen_catalog.dart';

const showGallery = bool.fromEnvironment(
  'VELAINOW_SCREEN_GALLERY',
  defaultValue: kDebugMode,
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  runApp(VelaiNowApp());
}

class VelaiNowApp extends StatefulWidget {
  const VelaiNowApp({super.key, this.initialScreen = 'welcome'});
  final String initialScreen;

  @override
  State<VelaiNowApp> createState() => _VelaiNowAppState();
}

class _VelaiNowAppState extends State<VelaiNowApp> {
  final store = DemoStore();

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  Route<void> _route(String id) {
    final spec = screensById[id] ?? screenCatalog.first;
    return MaterialPageRoute<void>(
      settings: RouteSettings(name: id),
      builder: (_) => id == 'gallery'
          ? const ScreenGallery()
          : MobileScreen(spec: spec, store: store),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VelaiNow',
      debugShowCheckedModeBanner: false,
      theme: Vela.theme(),
      onGenerateInitialRoutes: (_) => [_route(widget.initialScreen)],
      onGenerateRoute: (settings) => _route(settings.name ?? 'welcome'),
    );
  }
}

class MobileScreen extends StatefulWidget {
  const MobileScreen({super.key, required this.spec, required this.store});
  final ScreenSpec spec;
  final DemoStore store;

  @override
  State<MobileScreen> createState() => _MobileScreenState();
}

class _MobileScreenState extends State<MobileScreen> {
  final _form = GlobalKey<FormState>();
  late String _language = store.language;
  late final _otp = TextEditingController(text: store.otp);

  ScreenSpec get spec => widget.spec;
  DemoStore get store => widget.store;

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  void _open(String route, {bool tab = false}) {
    if (route == spec.id) return;
    if (route == 'employer') store.workspace = Workspace.employer;
    if (route == 'explore') store.workspace = Workspace.worker;
    final navigator = Navigator.of(context);
    if (route == 'back') {
      if (navigator.canPop()) {
        navigator.pop();
      } else {
        navigator.pushReplacementNamed(spec.back ?? 'welcome');
      }
    } else if (tab) {
      navigator.pushNamedAndRemoveUntil(route, (current) => current.isFirst);
    } else {
      navigator.pushNamed(route);
    }
  }

  void _back() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else if (spec.back != null) {
      navigator.pushReplacementNamed(spec.back!);
    }
  }

  void _notice(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _demoAction(String route) async {
    switch (route) {
      case 'demo-document':
        store.addDocument();
        _notice('Sample supporting document added.');
      case 'demo-marketing':
        store.toggleMarketing();
        _notice(
          store.marketing
              ? 'Marketing consent enabled in this preview.'
              : 'Marketing consent disabled in this preview.',
        );
      case 'demo-revoke':
        _notice('Device revocation is a preview action.');
      case 'demo-consents':
        await showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (_) => const SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Consent records', style: Vela.title),
                  SizedBox(height: 10),
                  Text(
                    'Terms of Service · v1.0\nPrivacy Policy · v1.0',
                    style: Vela.body,
                  ),
                ],
              ),
            ),
          ),
        );
      case 'demo-delete':
        await showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (_) => const SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Delete account', style: Vela.title),
                  SizedBox(height: 10),
                  Text(
                    'Account deletion requires a fresh verified sign-in. You’re viewing a demo profile.',
                    style: Vela.body,
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }

  Future<void> _act(ActionSpec action) async {
    final route = action.route;
    if (route.startsWith('demo-')) {
      await _demoAction(route);
      return;
    }
    if (_form.currentState?.validate() == false) return;
    if (spec.id == 'otp') {
      if (_otp.text != '482610') {
        _notice('Enter the six-digit preview code 482610.');
        return;
      }
      store.otp = _otp.text;
    }
    if (spec.id == 'language') store.saveLanguage(_language);
    if (spec.id == 'filters') {
      final raw = store.fields['filters/Minimum pay'] ?? '15000';
      final category = store.fields['filters/Category']?.trim().toLowerCase();
      final demoCategory = switch (category) {
        'hospitality' || 'food & hospitality' => 'Hospitality',
        'retail' => 'Retail',
        'delivery' => 'Delivery',
        _ => '',
      };
      store.searchJobs(
        minimumPay: int.tryParse(raw) ?? 0,
        category: demoCategory,
      );
    }
    if (route == 'applied') store.submitSelectedJob();
    FocusScope.of(context).unfocus();
    _open(route);
  }

  Widget _gap() => const SizedBox(height: 13);

  Widget _block(Block data) => switch (data) {
    Field() => FormCard(
      data,
      key: ValueKey(data.label),
      initialValue: store.fields['${spec.id}/${data.label}'] ?? data.value,
      onChanged: (input) => store.fields['${spec.id}/${data.label}'] = input,
      validator: spec.id == 'phone'
          ? (value) {
              final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
              if (RegExp(r'^(91)?[6-9]\d{9}$').hasMatch(digits)) return null;
              return 'Enter a valid Indian mobile number.';
            }
          : null,
    ),
    Status() => Align(
      alignment: Alignment.centerLeft,
      child: StatusPill(data.label, icon: data.icon, tone: data.tone),
    ),
    Info() => InfoCard(data),
    Tile() => MenuCard(
      data,
      onTap: data.route == null
          ? null
          : () {
              final route = data.route!;
              if (route.startsWith('demo-')) {
                _demoAction(route);
              } else {
                _open(route);
              }
            },
    ),
    Details() => DetailsCard(data),
    Section() => Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (data.icon != null) ...[
                Icon(data.icon, size: 17, color: Vela.purple),
                const SizedBox(width: 7),
              ],
              Expanded(child: Text(data.title, style: Vela.cardTitle)),
            ],
          ),
          const SizedBox(height: 6),
          Text(data.body, style: Vela.body),
        ],
      ),
    ),
    Chips() => Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        for (final (index, label) in data.items.indexed)
          StatusPill(
            label,
            onTap: index < data.routes.length
                ? () => _open(data.routes[index])
                : null,
          ),
      ],
    ),
    LinkBlock() => Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: data.label == 'Resend code'
            ? () {
                _otp.clear();
                store.otp = '';
                _notice('A fresh preview code is ready: 482610.');
              }
            : () => _open(data.route),
        style: TextButton.styleFrom(
          foregroundColor: data.danger
              ? Vela.paint(Tone.danger).$2
              : Vela.purple,
          padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 7),
        ),
        child: Text(data.label),
      ),
    ),
    InlineAction() => ActionButton(
      data.action,
      onPressed: () => _act(data.action),
    ),
    JobPreview() => _jobCard(
      jobById(data.jobId),
      interactive: data.interactive,
    ),
    Timeline() => TimelineCard(data),
    OtpEntry() => _otpInput(),
    LanguageOptions() => _languageOptions(),
    Steps() => StepStrip(data.active),
    Spotlight() => SpotlightCard(data),
  };

  Widget _otpInput() {
    return Surface(
      child: TextField(
        controller: _otp,
        textAlign: TextAlign.center,
        maxLength: 6,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: Vela.title.copyWith(fontSize: 26, letterSpacing: 10),
        decoration: const InputDecoration(
          labelText: 'Verification code',
          hintText: '000000',
          counterText: '',
          border: InputBorder.none,
          prefixIcon: Icon(Icons.sms_outlined, color: Vela.purple),
        ),
        onChanged: (value) => store.otp = value,
      ),
    );
  }

  Widget _languageOptions() {
    return Column(
      children: [
        for (final (code, title, detail) in [
          ('en', 'English', 'English'),
          ('ta', 'தமிழ்', 'Tamil'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              selected: _language == code,
              child: MenuCard(
                Tile(
                  title,
                  detail,
                  _language == code
                      ? Icons.check_circle_outline
                      : Icons.translate_rounded,
                  null,
                  tone: _language == code ? Tone.success : Tone.violet,
                ),
                onTap: () => setState(() => _language = code),
              ),
            ),
          ),
      ],
    );
  }

  Widget _jobCard(DemoJob job, {bool interactive = true}) {
    final saved = store.saved.contains(job.id);
    return Surface(
      onTap: !interactive
          ? null
          : () {
              store.selectJob(job.id);
              _open('job');
            },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(
                job.icon,
                tone: job.category == 'Retail' ? Tone.success : Tone.violet,
                size: 41,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(job.title, style: Vela.cardTitle),
                    const SizedBox(height: 3),
                    Text(job.employer, style: Vela.small),
                  ],
                ),
              ),
              if (interactive)
                IconButton(
                  tooltip: saved ? 'Remove saved job' : 'Save job',
                  color: Vela.purple,
                  icon: Icon(
                    saved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 20,
                  ),
                  onPressed: () => store.toggleSaved(job.id),
                ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 15,
                color: Vela.purple,
              ),
              const SizedBox(width: 4),
              Expanded(child: Text(job.location, style: Vela.small)),
              StatusPill(job.employment),
            ],
          ),
          const Divider(height: 13, color: Vela.line),
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 15,
                color: Vela.purple,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${job.wage} / month',
                  style: Vela.cardTitle.copyWith(fontSize: 13),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _explore() {
    return [
      PhotoHero(
        asset: 'assets/images/discovery.jpg',
        title: spec.title,
        caption: 'Jobs in Chennai',
        action: StatusPill(
          'See nearby jobs',
          icon: Icons.location_on_outlined,
          tone: Tone.lime,
          onTap: () {
            store.searchJobs(query: '', category: '', minimumPay: 0);
            _open('search');
          },
        ),
      ),
      _gap(),
      MenuCard(
        const Tile(
          'Search jobs',
          'Job title, skill or employer',
          Icons.search_rounded,
          'search',
        ),
        onTap: () => _open('search'),
      ),
      _gap(),
      Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          for (final (label, icon) in [
            ('All jobs', Icons.grid_view_rounded),
            ('Hospitality', Icons.restaurant_outlined),
            ('Retail', Icons.shopping_bag_outlined),
            ('Delivery', Icons.delivery_dining_outlined),
          ])
            StatusPill(
              label,
              icon: icon,
              onTap: () {
                store.searchJobs(
                  query: '',
                  category: label == 'All jobs' ? '' : label,
                  minimumPay: 0,
                );
                _open('search');
              },
            ),
        ],
      ),
      _gap(),
      Row(
        children: [
          const Expanded(
            child: Text(
              'Jobs near Adyar',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          TextButton(
            onPressed: () => _open('search'),
            child: const Text('View all ↗'),
          ),
        ],
      ),
      for (final job in demoJobs.take(2)) ...[_gap(), _jobCard(job)],
    ];
  }

  List<Widget> _search() {
    final jobs = store.results.toList();
    return [
      ScreenHeading(spec),
      _gap(),
      Surface(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 2),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: Vela.purple),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                initialValue: store.search,
                onChanged: (query) => store.searchJobs(query: query),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Job title, skill or employer',
                ),
              ),
            ),
            IconButton(
              tooltip: 'Filter jobs',
              icon: const Icon(Icons.tune_rounded, color: Vela.purple),
              onPressed: () => _open('filters'),
            ),
          ],
        ),
      ),
      _gap(),
      Wrap(
        spacing: 7,
        runSpacing: 7,
        children: [
          StatusPill(
            'Chennai',
            icon: Icons.location_on_outlined,
            onTap: () => _open('filters'),
          ),
          if (store.category.isNotEmpty)
            StatusPill(store.category, onTap: () => _open('filters')),
          if (store.minimumPay > 0)
            StatusPill(
              '₹${store.minimumPay} minimum',
              onTap: () => _open('filters'),
            ),
        ],
      ),
      _gap(),
      Text(
        '${jobs.length} ${jobs.length == 1 ? 'job' : 'jobs'}',
        style: Vela.cardTitle,
      ),
      if (jobs.isEmpty) ...[
        _gap(),
        const FeatureArt(Icons.search_off_rounded, large: true),
        _gap(),
        const Text('No jobs match your search.', style: Vela.cardTitle),
        const Text(
          'Try a different search or change your filters.',
          style: Vela.body,
        ),
        _gap(),
        ActionButton(
          const ActionSpec('Edit filters', 'filters', icon: Icons.tune_rounded),
          onPressed: () => _open('filters'),
        ),
      ],
      for (final job in jobs) ...[_gap(), _jobCard(job)],
    ];
  }

  List<Widget> _jobDetails() {
    final job = store.activeJob;
    return [
      Surface(
        color: Vela.violet,
        border: false,
        radius: 22,
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconTile(job.icon, tone: Tone.lime, size: 45, iconSize: 23),
                StatusPill(job.employment, tone: Tone.lime),
              ],
            ),
            const SizedBox(height: 11),
            Text(job.title, style: Vela.title),
            const SizedBox(height: 6),
            Text('${job.employer} · Chennai', style: Vela.cardTitle),
            const SizedBox(height: 3),
            Text('On-site · ${job.location} · 2 vacancies', style: Vela.small),
          ],
        ),
      ),
      _gap(),
      DetailsCard(
        Details(
          'Monthly wage',
          job.wage,
          Icons.account_balance_wallet_outlined,
          'Experience',
          job.experience,
          Icons.star_outline_rounded,
        ),
      ),
      _gap(),
      _block(Section('About the role', job.description)),
      _gap(),
      _block(
        const Section(
          'Skills & schedule',
          'Mon–Sat · 7:00 am–3:00 pm IST',
          icon: Icons.schedule_rounded,
        ),
      ),
      _gap(),
      _block(const LinkBlock('Report this job', 'report', danger: true)),
    ];
  }

  List<Widget> _employer() {
    return [
      PhotoHero(
        asset: 'assets/images/employer.jpg',
        title: spec.title,
        caption: 'Grain & Kind',
        detail: 'Adyar, Chennai',
      ),
      _gap(),
      ActionButton(
        const ActionSpec('Create a job', 'post-job', icon: Icons.add_rounded),
        onPressed: () => _open('post-job'),
      ),
      _gap(),
      Row(
        children: [
          Expanded(
            child: _metric(
              '2',
              'Live jobs',
              Icons.work_outline_rounded,
              Tone.violet,
              'employer-jobs',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _metric(
              '12',
              'Applicants',
              Icons.group_outlined,
              Tone.success,
              'candidates',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _metric(
              '3',
              'Shortlisted',
              Icons.fact_check_outlined,
              Tone.lime,
              'candidates',
            ),
          ),
        ],
      ),
      _gap(),
      const Text(
        'Needs your attention',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      _gap(),
      _block(
        const Tile(
          'Review new applications',
          'Bakery assistant · 4 new',
          Icons.inbox_outlined,
          'candidates',
        ),
      ),
      _gap(),
      _block(
        const Tile(
          'Check a job in moderation',
          'Bakery counter staff · Pending review',
          Icons.schedule_rounded,
          'pending',
        ),
      ),
    ];
  }

  Widget _metric(
    String count,
    String label,
    IconData icon,
    Tone tone,
    String route,
  ) {
    final (background, foreground) = Vela.paint(tone);
    return Surface(
      color: background,
      border: false,
      onTap: () => _open(route),
      padding: const EdgeInsets.all(9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                count,
                style: Vela.title.copyWith(fontSize: 26, color: foreground),
              ),
              Icon(icon, size: 15, color: foreground),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: Vela.small.copyWith(fontSize: 11, color: foreground),
          ),
        ],
      ),
    );
  }

  List<Widget> _standard() {
    final job = store.activeJob;
    final steps = spec.blocks.whereType<Steps>();
    final newApplication =
        spec.id == 'application' && store.submitted.contains(job.id);
    final activeTitle = switch (spec.id) {
      'apply' => 'Apply for ${job.title}.',
      'application' when newApplication => '${job.title}.',
      _ => null,
    };
    final activeSubtitle = switch (spec.id) {
      'applied' || 'report' => '${job.title} · ${job.employer}',
      'application' when newApplication => '${job.employer} · ${job.location}',
      _ => null,
    };
    return [
      for (final step in steps) ...[_block(step), _gap()],
      if (spec.id == 'account')
        SpotlightCard(
          Spotlight(
            store.fields['worker-profile/Full name'] ?? spec.title,
            spec.subtitle!,
            Icons.person_outline_rounded,
            caption: 'Your account',
          ),
        )
      else
        ScreenHeading(spec, title: activeTitle, subtitle: activeSubtitle),
      if (spec.id == 'apply') ...[
        _gap(),
        InfoCard(
          Info(
            job.employer,
            '${job.location} · ${job.employment}',
            icon: Icons.work_outline_rounded,
          ),
        ),
      ],
      if (spec.id == 'activity')
        for (final id in store.submitted) ...[
          _gap(),
          MenuCard(
            Tile(
              jobById(id).title,
              '${jobById(id).employer} · Application sent',
              Icons.work_outline_rounded,
              'application',
              tone: Tone.lime,
            ),
            onTap: () {
              store.selectJob(id);
              _open('application');
            },
          ),
        ],
      if (newApplication) ...[
        _gap(),
        const StatusPill(
          'Application sent',
          tone: Tone.success,
          icon: Icons.check_rounded,
        ),
        _gap(),
        const TimelineCard(Timeline([('Application submitted', 'Today')])),
        _gap(),
        _block(
          const Tile(
            'Application documents',
            'Add a résumé or supporting document',
            Icons.description_outlined,
            'documents',
          ),
        ),
      ] else
        for (final entry in spec.blocks.where((block) => block is! Steps)) ...[
          _gap(),
          _block(entry),
        ],
      if (spec.id == 'documents' && store.sampleDocumentAdded) ...[
        _gap(),
        const MenuCard(
          Tile(
            'Sample_experience.pdf',
            'Experience certificate · Added in this preview',
            Icons.description_outlined,
            null,
          ),
        ),
      ],
    ];
  }

  List<Widget> _saved() => [
    ScreenHeading(spec),
    _gap(),
    if (store.saved.isEmpty)
      const InfoCard(
        Info(
          'No saved jobs yet',
          'Tap the bookmark on any job to find it here later.',
          icon: Icons.bookmark_border_rounded,
        ),
      ),
    for (final job in demoJobs.where(
      (job) => store.saved.contains(job.id),
    )) ...[_jobCard(job), _gap()],
  ];

  ActionSpec? get _bottomAction {
    if (spec.layout == Layout.job &&
        store.submitted.contains(store.activeJobId)) {
      return const ActionSpec(
        'View application',
        'application',
        icon: Icons.assignment_outlined,
      );
    }
    return spec.action;
  }

  Widget _welcome() {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Vela.ink,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final height = constraints.maxHeight;
                return Stack(
                  children: [
                    Positioned(
                      top: 0,
                      right: 0,
                      left: 0,
                      height: height * .72,
                      child: Image.asset(
                        'assets/images/bakery.jpg',
                        fit: BoxFit.cover,
                        alignment: const Alignment(.55, -.22),
                        excludeFromSemantics: true,
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0x4219152d),
                              Colors.transparent,
                              Vela.ink,
                              Vela.ink,
                            ],
                            stops: [0, .29, .72, 1],
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 15, 24, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const IconTile(
                                  Icons.auto_awesome_rounded,
                                  tone: Tone.lime,
                                  size: 30,
                                  iconSize: 15,
                                ),
                                const SizedBox(width: 7),
                                const Text(
                                  'VelaiNow',
                                  style: TextStyle(
                                    color: Vela.lime,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                if (showGallery)
                                  IconButton(
                                    tooltip: 'Screen gallery',
                                    color: Vela.white,
                                    icon: const Icon(Icons.grid_view_rounded),
                                    onPressed: () => _open('gallery'),
                                  ),
                              ],
                            ),
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        spec.title,
                                        style: Vela.title.copyWith(
                                          color: Vela.white,
                                          fontSize: 40,
                                          letterSpacing: -1.5,
                                        ),
                                      ),
                                      const SizedBox(height: 11),
                                      Text(
                                        spec.subtitle!,
                                        style: Vela.body.copyWith(
                                          color: Vela.pale,
                                        ),
                                      ),
                                      const SizedBox(height: 23),
                                      ActionButton(
                                        spec.action!,
                                        onPressed: () => _open('phone'),
                                      ),
                                      Center(
                                        child: TextButton(
                                          onPressed: () => _open('explore'),
                                          style: TextButton.styleFrom(
                                            foregroundColor: Vela.white,
                                          ),
                                          child: const Text(
                                            'Explore jobs first ↗',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: height > 700 ? 34 : 7),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    final explore = spec.layout == Layout.explore;
    final job = spec.layout == Layout.job;
    final topAction = spec.topAction;
    final saved = store.saved.contains(store.activeJobId);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 7),
      child: Row(
        children: [
          if (explore)
            const IconTile(Icons.location_on_outlined, size: 39)
          else if (spec.back != null)
            Surface(
              onTap: _back,
              padding: EdgeInsets.zero,
              radius: 14,
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Tooltip(
                  message: 'Back',
                  child: Icon(
                    Icons.arrow_back_rounded,
                    size: 19,
                    color: Vela.purple,
                  ),
                ),
              ),
            )
          else
            const IconTile(Icons.work_outline_rounded, size: 39),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              explore ? 'Chennai, Tamil Nadu' : spec.name,
              style: Vela.cardTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (job) ...[
            const SizedBox(width: 6),
            StatusPill(
              saved ? 'Saved' : 'Save job',
              icon: saved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              onTap: () => store.toggleSaved(store.activeJobId),
            ),
          ] else if (topAction != null) ...[
            const SizedBox(width: 6),
            StatusPill(
              topAction.route == 'language'
                  ? store.language.toUpperCase()
                  : topAction.label,
              icon: topAction.icon,
              onTap: () => _open(topAction.route),
            ),
          ],
        ],
      ),
    );
  }

  Widget _footer() {
    final action = _bottomAction;
    if (action != null) {
      return DecoratedBox(
        decoration: const BoxDecoration(
          color: Vela.white,
          border: Border(top: BorderSide(color: Vela.line)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 9),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ActionButton(action, onPressed: () => _act(action)),
              if (spec.footnote != null && action.route != 'application') ...[
                const SizedBox(height: 6),
                Text(
                  spec.footnote!,
                  textAlign: TextAlign.center,
                  style: Vela.small.copyWith(fontSize: 11),
                ),
              ],
            ],
          ),
        ),
      );
    }
    if (spec.workspace case final workspace?) {
      return WorkspaceNavigation(
        workspace: spec.id == 'account' ? store.workspace : workspace,
        active: spec.id,
        onTap: (route) => _open(route, tab: true),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    if (spec.layout == Layout.welcome) return _welcome();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final contents = switch (spec.layout) {
          Layout.explore => _explore(),
          Layout.search => _search(),
          Layout.job => _jobDetails(),
          Layout.saved => _saved(),
          Layout.employer => _employer(),
          _ => _standard(),
        };
        return Scaffold(
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topRight,
                    radius: 1.03,
                    colors: [Color(0xffeeebf9), Vela.canvas],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      _topBar(),
                      Expanded(
                        child: Form(
                          key: _form,
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(24, 13, 24, 22),
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            children: contents,
                          ),
                        ),
                      ),
                      _footer(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class WorkspaceNavigation extends StatelessWidget {
  const WorkspaceNavigation({
    super.key,
    required this.workspace,
    required this.active,
    required this.onTap,
  });
  final Workspace workspace;
  final String active;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final tabs = switch (workspace) {
      Workspace.worker => [
        ('Explore', Icons.search_rounded, 'explore'),
        ('Saved', Icons.bookmark_border_rounded, 'saved'),
        ('Activity', Icons.assignment_outlined, 'activity'),
        ('Account', Icons.person_outline_rounded, 'account'),
      ],
      Workspace.employer => [
        ('Home', Icons.grid_view_rounded, 'employer'),
        ('Jobs', Icons.work_outline_rounded, 'employer-jobs'),
        ('Hiring', Icons.group_outlined, 'candidates'),
        ('Account', Icons.person_outline_rounded, 'account'),
      ],
    };
    final index = tabs.indexWhere((tab) => tab.$3 == active);
    return NavigationBar(
      backgroundColor: Vela.white,
      indicatorColor: Vela.violet,
      height: 66,
      selectedIndex: index < 0 ? 0 : index,
      onDestinationSelected: (index) => onTap(tabs[index].$3),
      destinations: [
        for (final (label, icon, _) in tabs)
          NavigationDestination(icon: Icon(icon, size: 21), label: label),
      ],
    );
  }
}

class ScreenGallery extends StatelessWidget {
  const ScreenGallery({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Screen gallery'), centerTitle: false),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 26),
            itemCount: screenCatalog.length,
            separatorBuilder: (_, _) => const SizedBox(height: 9),
            itemBuilder: (context, index) {
              final screen = screenCatalog[index];
              final title = screen.title.replaceAll('\n', ' ');
              return MenuCard(
                Tile(
                  screen.name,
                  title.isEmpty ? 'Job details' : title,
                  screen.symbol ?? Icons.layers_outlined,
                  screen.id,
                ),
                onTap: () => Navigator.of(context).pushNamed(screen.id),
              );
            },
          ),
        ),
      ),
    );
  }
}
