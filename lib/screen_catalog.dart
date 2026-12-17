import 'package:material_ui/material_ui.dart';

enum Workspace { worker, employer }

enum Layout { standard, welcome, explore, search, job, saved, employer }

enum Tone { violet, lime, success, warning, danger, dark }

enum FieldKind { text, phone, number, date, multiline }

class ActionSpec {
  const ActionSpec(
    this.label,
    this.route, {
    this.icon = Icons.arrow_forward_rounded,
    this.tone = Tone.dark,
    this.outline = false,
  });
  final String label;
  final String route;
  final IconData icon;
  final Tone tone;
  final bool outline;
}

sealed class Block {
  const Block();
}

class Field extends Block {
  const Field(this.label, this.value, this.icon, {this.kind = FieldKind.text});
  final String label;
  final String value;
  final IconData icon;
  final FieldKind kind;
}

class Status extends Block {
  const Status(this.label, this.tone, [this.icon = Icons.circle_outlined]);
  final String label;
  final Tone tone;
  final IconData icon;
}

class Info extends Block {
  const Info(
    this.title,
    this.detail, {
    this.tone = Tone.violet,
    this.icon = Icons.info_outline_rounded,
  });
  final String title;
  final String detail;
  final Tone tone;
  final IconData icon;
}

class Tile extends Block {
  const Tile(
    this.title,
    this.detail,
    this.icon,
    this.route, {
    this.tone = Tone.violet,
  });
  final String title;
  final String detail;
  final IconData icon;
  final String? route;
  final Tone tone;
}

class Details extends Block {
  const Details(
    this.firstLabel,
    this.firstValue,
    this.firstIcon,
    this.secondLabel,
    this.secondValue,
    this.secondIcon,
  );
  final String firstLabel;
  final String firstValue;
  final IconData firstIcon;
  final String secondLabel;
  final String secondValue;
  final IconData secondIcon;
}

class Section extends Block {
  const Section(this.title, this.body, {this.icon});
  final String title;
  final String body;
  final IconData? icon;
}

class Chips extends Block {
  const Chips(this.items, {this.routes = const []});
  final List<String> items;
  final List<String> routes;
}

class LinkBlock extends Block {
  const LinkBlock(this.label, this.route, {this.danger = false});
  final String label;
  final String route;
  final bool danger;
}

class InlineAction extends Block {
  const InlineAction(this.action);
  final ActionSpec action;
}

class JobPreview extends Block {
  const JobPreview(this.jobId, {this.interactive = true});
  final String jobId;
  final bool interactive;
}

class Timeline extends Block {
  const Timeline(this.events);
  final List<(String, String)> events;
}

class OtpEntry extends Block {
  const OtpEntry();
}

class LanguageOptions extends Block {
  const LanguageOptions();
}

class Steps extends Block {
  const Steps(this.active);
  final int active;
}

class Spotlight extends Block {
  const Spotlight(
    this.title,
    this.detail,
    this.icon, {
    this.caption,
    this.tone = Tone.dark,
  });
  final String title;
  final String detail;
  final IconData icon;
  final String? caption;
  final Tone tone;
}

class ScreenSpec {
  const ScreenSpec(
    this.id,
    this.name,
    this.title, {
    this.subtitle,
    this.caption,
    this.back,
    this.symbol,
    this.illustration,
    this.blocks = const [],
    this.action,
    this.footnote,
    this.workspace,
    this.layout = Layout.standard,
    this.topAction,
  });
  final String id;
  final String name;
  final String title;
  final String? subtitle;
  final String? caption;
  final String? back;
  final IconData? symbol;
  final Tone? illustration;
  final List<Block> blocks;
  final ActionSpec? action;
  final String? footnote;
  final Workspace? workspace;
  final Layout layout;
  final ActionSpec? topAction;
}

const _work = Icons.work_outline_rounded;
const _person = Icons.person_outline_rounded;
const _business = Icons.storefront_outlined;
const _calendar = Icons.calendar_today_outlined;
const _clock = Icons.schedule_rounded;
const _file = Icons.description_outlined;
const _pin = Icons.location_on_outlined;
const _pay = Icons.account_balance_wallet_outlined;
const _verify = Icons.verified_outlined;
const _shield = Icons.shield_outlined;
const _search = Icons.search_rounded;
const _saved = Icons.bookmark_border_rounded;
const _message = Icons.sms_outlined;
const _done = Icons.check_rounded;
const _language = Icons.translate_rounded;
const _flag = Icons.flag_outlined;
const _terms = Icons.fact_check_outlined;
const _phone = Icons.smartphone_rounded;

const screenCatalog = <ScreenSpec>[
  ScreenSpec(
    'welcome',
    'Welcome',
    'Good work,\nclose to home.',
    subtitle: 'Find a local job or hire people for your business.',
    layout: Layout.welcome,
    action: ActionSpec('Get started', 'phone', tone: Tone.lime),
  ),
  ScreenSpec(
    'phone',
    'Mobile sign-in',
    'Your number, your sign-in.',
    caption: 'VelaiNow',
    subtitle: 'We’ll text a 6-digit verification code to your mobile.',
    back: 'welcome',
    symbol: _phone,
    topAction: ActionSpec('EN', 'language', icon: _language),
    blocks: [
      Field('Mobile number', '+91 98765 43210', _phone, kind: FieldKind.phone),
      Section(
        'Terms and privacy',
        'By continuing, you agree to the Terms of Service and acknowledge the Privacy Policy.',
      ),
    ],
    action: ActionSpec(
      'Send verification code',
      'otp',
      icon: Icons.north_east_rounded,
    ),
  ),
  ScreenSpec(
    'otp',
    'Verification',
    'Check your SMS.',
    subtitle: 'Enter the 6-digit code sent to your mobile.',
    back: 'phone',
    symbol: _message,
    blocks: [
      OtpEntry(),
      LinkBlock('Resend code', 'otp'),
      Info('Preview code', 'Use 482610 to explore the app.'),
    ],
    action: ActionSpec('Verify and continue', 'roles', icon: _done),
  ),
  ScreenSpec(
    'roles',
    'Workspace',
    'How will you use VelaiNow?',
    subtitle: 'You can use both workspaces with one account.',
    back: 'otp',
    symbol: Icons.layers_outlined,
    topAction: ActionSpec('EN', 'language', icon: _language),
    blocks: [
      Tile(
        'Find work',
        'Apply to local jobs and track your progress.',
        _work,
        'explore',
        tone: Tone.lime,
      ),
      Tile(
        'Hire people',
        'Post jobs and manage applicants.',
        _business,
        'employer',
      ),
      Tile(
        'Set up a driver profile',
        'Add your driving experience.',
        Icons.directions_car_outlined,
        'driver',
      ),
    ],
  ),
  ScreenSpec(
    'language',
    'Language',
    'Choose a language.',
    subtitle: 'Select the language you’d like to use in VelaiNow.',
    back: 'phone',
    symbol: _language,
    blocks: [LanguageOptions()],
    action: ActionSpec('Save language', 'back', icon: _done),
  ),
  ScreenSpec(
    'otp-error',
    'Verification',
    'That code has expired.',
    subtitle: 'Request a new code to finish signing in.',
    back: 'phone',
    symbol: _clock,
    illustration: Tone.warning,
    blocks: [
      Info(
        'Verification code expired',
        'We’ll send a fresh code to your mobile.',
        tone: Tone.warning,
        icon: _clock,
      ),
    ],
    action: ActionSpec(
      'Send a new code',
      'otp',
      icon: Icons.north_east_rounded,
    ),
  ),
  ScreenSpec(
    'explore',
    'Explore',
    'Your next\nshift awaits.',
    layout: Layout.explore,
    workspace: Workspace.worker,
    topAction: ActionSpec('EN', 'language', icon: _language),
  ),
  ScreenSpec(
    'search',
    'Search',
    'Search jobs.',
    back: 'explore',
    symbol: _search,
    layout: Layout.search,
    workspace: Workspace.worker,
  ),
  ScreenSpec(
    'filters',
    'Filter jobs',
    'Refine your search.',
    back: 'search',
    symbol: Icons.tune_rounded,
    blocks: [
      Field('Location', 'Chennai, Tamil Nadu', _pin),
      Field('Category', 'Food & hospitality', Icons.restaurant_outlined),
      Field('Employment type', 'Full-time', _work),
      Field('Wage type', 'Monthly', _pay),
      Field('Minimum pay', '15000', _pay, kind: FieldKind.number),
    ],
    action: ActionSpec('Show jobs', 'search', icon: _search),
  ),
  ScreenSpec(
    'job',
    'Job details',
    '',
    back: 'search',
    layout: Layout.job,
    action: ActionSpec('Apply for this job', 'apply'),
    footnote: 'Applications close 29 January',
  ),
  ScreenSpec(
    'apply',
    'Application',
    'Apply for this job.',
    back: 'job',
    symbol: _file,
    blocks: [
      Field(
        'Available from · optional',
        '1 February 2027',
        _calendar,
        kind: FieldKind.date,
      ),
      Field(
        'Expected monthly pay · optional',
        '20000',
        _pay,
        kind: FieldKind.number,
      ),
      Field(
        'Cover note · optional',
        'I have one year of bakery counter experience and can work morning shifts.',
        _file,
        kind: FieldKind.multiline,
      ),
    ],
    action: ActionSpec('Submit application', 'applied', icon: _done),
    footnote: 'You can attach documents after applying.',
  ),
  ScreenSpec(
    'saved',
    'Saved jobs',
    'Saved jobs.',
    subtitle: 'Come back to roles you’d like to compare or apply for.',
    back: 'explore',
    symbol: _saved,
    workspace: Workspace.worker,
    layout: Layout.saved,
  ),
  ScreenSpec(
    'activity',
    'Your activity',
    'Your applications.',
    subtitle: 'Follow replies, interviews and offers in one place.',
    back: 'explore',
    symbol: _terms,
    workspace: Workspace.worker,
    blocks: [
      Chips(
        ['Applied', 'Interviews', 'Offers', 'Employment'],
        routes: ['application', 'interview', 'offer', 'worker-hired'],
      ),
      Tile(
        'Bakery assistant',
        'Grain & Kind · Interview scheduled',
        _work,
        'application',
        tone: Tone.lime,
      ),
      Tile(
        'Counter associate',
        'Chennai Fresh · Under review',
        _work,
        'application',
      ),
      Tile(
        'Packing assistant',
        'Flour District · Application sent',
        _file,
        'application',
      ),
    ],
  ),
  ScreenSpec(
    'application',
    'Application detail',
    'Bakery assistant.',
    subtitle: 'Grain & Kind · Adyar, Chennai',
    back: 'activity',
    symbol: _terms,
    blocks: [
      Status('Interview scheduled', Tone.success, _calendar),
      Tile(
        'Upcoming interview',
        '21 Jan · 10:30 am IST · In person',
        _calendar,
        'interview',
      ),
      Timeline([
        ('Interview scheduled', '16 Jan'),
        ('Shortlisted', '14 Jan'),
        ('Application submitted', '12 Jan'),
      ]),
      Tile(
        'Application documents',
        'Add a résumé or supporting document',
        _file,
        'documents',
      ),
      LinkBlock('Withdraw application', 'withdraw', danger: true),
    ],
  ),
  ScreenSpec(
    'interview',
    'Interview',
    'Meet the team.',
    subtitle: 'Bakery assistant · Grain & Kind',
    back: 'application',
    symbol: _calendar,
    blocks: [
      Spotlight(
        'Thu, 21 January',
        '10:30–11:00 am IST · Grain & Kind, Adyar, Chennai',
        _calendar,
        caption: 'In-person interview',
        tone: Tone.violet,
      ),
      Info(
        'Before you arrive',
        'Bring a copy of your résumé. Ask for Nila at the counter.',
      ),
      InlineAction(
        ActionSpec(
          'Request a different time',
          'interview-reply',
          outline: true,
          icon: _clock,
        ),
      ),
      LinkBlock('Decline interview', 'interview-reply', danger: true),
    ],
    action: ActionSpec('Accept interview', 'activity', icon: _done),
  ),
  ScreenSpec(
    'offer',
    'Offer details',
    'You have an offer.',
    subtitle: 'Bakery assistant · Grain & Kind',
    back: 'activity',
    symbol: _pay,
    blocks: [
      Spotlight(
        '₹21,000',
        'Full-time · Paid monthly',
        _pay,
        caption: 'Monthly pay',
      ),
      Details(
        'Start date',
        '1 February',
        _calendar,
        'Respond by',
        '27 January',
        _clock,
      ),
      Section(
        'Offer terms',
        'Morning shift, Monday to Saturday. One weekly rest day. Work location: Adyar, Chennai.',
        icon: _file,
      ),
      LinkBlock('Decline offer', 'offer-decline', danger: true),
    ],
    action: ActionSpec(
      'Accept offer',
      'offer-accepted',
      tone: Tone.lime,
      icon: _done,
    ),
    footnote: 'The employer will confirm your hire after acceptance.',
  ),
  ScreenSpec(
    'offer-accepted',
    'Offer status',
    'Offer accepted.',
    subtitle: 'Grain & Kind will confirm your hire.',
    back: 'activity',
    symbol: _verify,
    illustration: Tone.success,
    blocks: [
      Details(
        'Role',
        'Bakery assistant',
        _work,
        'Start date',
        '1 February',
        _calendar,
      ),
      Info(
        'Awaiting confirmation',
        'Keep checking your application for hiring confirmation.',
        icon: _clock,
      ),
    ],
    action: ActionSpec('Back to applications', 'activity'),
  ),
  ScreenSpec(
    'documents',
    'Documents',
    'Your documents.',
    subtitle: 'Share documents with the employer reviewing this application.',
    back: 'application',
    symbol: _file,
    blocks: [
      Tile('Anitha_R_resume.pdf', 'Résumé · Uploaded 12 January', _file, null),
      Info(
        'Private to this application',
        'Only authorized reviewers can access your application documents.',
        icon: Icons.lock_outline_rounded,
      ),
    ],
    action: ActionSpec(
      'Add document',
      'demo-document',
      icon: Icons.upload_rounded,
    ),
  ),
  ScreenSpec(
    'employer',
    'VelaiNow for employers',
    'Good people.\nBetter shifts.',
    back: 'roles',
    layout: Layout.employer,
    workspace: Workspace.employer,
    topAction: ActionSpec('Account', 'account', icon: _person),
  ),
  ScreenSpec(
    'employer-jobs',
    'Your jobs',
    'Your job posts.',
    subtitle: 'View drafts, moderation status and active openings.',
    back: 'employer',
    symbol: _work,
    workspace: Workspace.employer,
    blocks: [
      InlineAction(
        ActionSpec('Create a job', 'post-job', icon: Icons.add_rounded),
      ),
      Chips(['All', 'Published', 'Drafts', 'In review']),
      Tile(
        'Bakery assistant',
        'Published · 12 applicants',
        _work,
        'candidates',
        tone: Tone.success,
      ),
      Tile(
        'Bakery counter staff',
        'Pending review · Submitted today',
        _clock,
        'pending',
      ),
      Tile('Kitchen porter', 'Draft · Finish your listing', _file, 'post-job'),
    ],
  ),
  ScreenSpec(
    'post-job',
    'Create job',
    'Create a job.',
    caption: 'Job details',
    back: 'employer-jobs',
    symbol: Icons.add_business_outlined,
    blocks: [
      Steps(0),
      Field('Job title', 'Bakery counter staff', _work),
      Field('Job category', 'Food & hospitality', Icons.restaurant_outlined),
      Field('Employment type', 'Full-time', _work),
      Field('Work location', 'Adyar, Chennai', _pin),
      Field(
        'Description',
        'Serve customers and pack takeaway orders during the bakery’s morning shift.',
        _file,
        kind: FieldKind.multiline,
      ),
    ],
    action: ActionSpec('Continue to pay & schedule', 'post-pay'),
    footnote: 'Your job will be saved as a draft.',
  ),
  ScreenSpec(
    'post-pay',
    'Create job',
    'Set the terms.',
    caption: 'Pay & conditions',
    back: 'post-job',
    symbol: _pay,
    blocks: [
      Steps(1),
      Field('Wage type', 'Monthly', _pay),
      Field('Salary range', '₹16,000 to ₹19,000', _pay),
      Field('Vacancies', '2', Icons.group_outlined, kind: FieldKind.number),
      Field('Work mode', 'On-site', _work),
      Field('Work schedule', 'Monday–Saturday · 7 am–3 pm', _calendar),
    ],
    action: ActionSpec('Review job post', 'review-job'),
  ),
  ScreenSpec(
    'review-job',
    'Review job',
    'Ready to post?',
    subtitle: 'Check the role and pay before submitting for review.',
    back: 'post-pay',
    symbol: _terms,
    blocks: [
      Steps(2),
      JobPreview('counter', interactive: false),
      Details(
        'Work mode',
        'On-site',
        _pin,
        'Vacancies',
        '2 openings',
        Icons.group_outlined,
      ),
      Info(
        'Publication review',
        'Your listing becomes visible to workers after approval.',
      ),
    ],
    action: ActionSpec('Submit for review', 'pending', icon: _done),
    footnote: 'Your draft remains available in Your jobs.',
  ),
  ScreenSpec(
    'pending',
    'Job status',
    'Job submitted.',
    subtitle: 'Bakery counter staff is in the moderation queue.',
    back: 'employer-jobs',
    symbol: Icons.hourglass_empty_rounded,
    illustration: Tone.warning,
    blocks: [
      Status('Pending review', Tone.warning, _clock),
      Info(
        'What happens next',
        'The job will appear in search when approved. Check its status in Your jobs.',
      ),
    ],
    action: ActionSpec('Go to Your jobs', 'employer-jobs'),
  ),
  ScreenSpec(
    'candidates',
    'Hiring',
    'Candidates.',
    subtitle: 'Bakery assistant · Grain & Kind',
    back: 'employer',
    symbol: Icons.group_outlined,
    workspace: Workspace.employer,
    blocks: [
      Chips(['All 12', 'New 4', 'Shortlisted 3']),
      Tile(
        'Anitha R.',
        'New application · 1 year of experience',
        _person,
        'new-candidate',
        tone: Tone.lime,
      ),
      Tile(
        'Kavin S.',
        'Shortlisted · 1 year of experience',
        _person,
        'candidate',
      ),
      Tile(
        'Meena V.',
        'Under review · Available immediately',
        _person,
        'candidate',
      ),
    ],
  ),
  ScreenSpec(
    'candidate',
    'Candidate',
    'Anitha R.',
    subtitle: 'Bakery assistant · Applied 12 January',
    back: 'candidates',
    symbol: _person,
    blocks: [
      Status('Shortlisted', Tone.success, _done),
      Details(
        'Experience',
        '1 year',
        Icons.star_outline_rounded,
        'Available',
        '1 February',
        _calendar,
      ),
      Tile(
        'Résumé and documents',
        '1 document · Private to this application',
        _file,
        'employer-docs',
      ),
      Tile(
        'Schedule interview',
        'Choose a time, format and location',
        _calendar,
        'schedule',
      ),
      Tile(
        'Create offer',
        'Set pay, start date and terms',
        _file,
        'create-offer',
      ),
    ],
    action: ActionSpec('Review accepted offer', 'confirm-hire', icon: _done),
    footnote: 'Shown when an offer has been accepted.',
  ),
  ScreenSpec(
    'schedule',
    'Interview',
    'Schedule an interview.',
    subtitle: 'Anitha R. · Bakery assistant',
    back: 'candidate',
    symbol: _calendar,
    blocks: [
      Field('Format', 'In person', _person),
      Field('Date', '21 January 2027', _calendar, kind: FieldKind.date),
      Field('Start and end time', '10:30–11:00 am IST', _clock),
      Field('Location', 'Grain & Kind, 2nd Main Road, Adyar', _pin),
    ],
    action: ActionSpec(
      'Send invitation',
      'scheduled',
      icon: Icons.north_east_rounded,
    ),
  ),
  ScreenSpec(
    'create-offer',
    'Offer',
    'Build the offer.',
    subtitle: 'Anitha R. · Bakery assistant',
    back: 'candidate',
    symbol: _pay,
    blocks: [
      Field('Offered pay', '₹21,000 per month', _pay),
      Field('Employment type', 'Full-time', _work),
      Field('Joining date', '1 February 2027', _calendar, kind: FieldKind.date),
      Field('Offer expires', '27 January 2027', _clock, kind: FieldKind.date),
      Field(
        'Terms & conditions',
        'Morning shift, Monday to Saturday. One weekly rest day.',
        _file,
        kind: FieldKind.multiline,
      ),
    ],
    action: ActionSpec('Review and send', 'send-offer'),
  ),
  ScreenSpec(
    'confirm-hire',
    'Hiring',
    'Confirm the hire.',
    subtitle: 'Anitha R. · Bakery assistant',
    back: 'candidate',
    symbol: Icons.handshake_outlined,
    blocks: [
      Status('Offer accepted', Tone.success, _done),
      Details(
        'Monthly pay',
        '₹21,000',
        _pay,
        'Start date',
        '1 February',
        _calendar,
      ),
      Info(
        'Vacancy reserved',
        'Anitha has accepted the offer. Confirm the hire to create the hiring record.',
        icon: _verify,
      ),
    ],
    action: ActionSpec('Confirm hire', 'hire', icon: _done),
    footnote: 'After confirmation you can track joining status.',
  ),
  ScreenSpec(
    'hire',
    'Hiring record',
    'Anitha is hired.',
    subtitle: 'Bakery assistant · Grain & Kind',
    back: 'candidates',
    symbol: _verify,
    blocks: [
      Status('Hire confirmed', Tone.success, _done),
      Details(
        'Start date',
        '1 February',
        _calendar,
        'Status',
        'Confirmed',
        _verify,
      ),
      Tile(
        'Offer terms',
        '₹21,000 per month · Full-time',
        _file,
        'confirm-hire',
      ),
      Info(
        'Next step',
        'Mark Anitha as joined on her first day at Grain & Kind.',
      ),
    ],
    action: ActionSpec('Mark as joined', 'joined', icon: _done),
  ),
  ScreenSpec(
    'account',
    'Account',
    'Anitha R.',
    subtitle: '+91 ••••• 43210',
    back: 'explore',
    symbol: _person,
    workspace: Workspace.worker,
    topAction: ActionSpec('Switch role', 'roles', icon: Icons.layers_outlined),
    blocks: [
      Status('Phone verified', Tone.success, _verify),
      Tile(
        'Worker profile',
        'Skills, availability and wage preferences',
        _work,
        'worker-profile',
      ),
      Tile(
        'Business profile',
        'Employer workspace settings',
        _business,
        'business',
      ),
      Tile('Saved addresses', 'Home and work addresses', _pin, 'addresses'),
      Tile(
        'Language & privacy',
        'English / தமிழ் · Preferences and consents',
        _language,
        'preferences',
      ),
      Tile(
        'Device sessions',
        'Review where you are signed in',
        Icons.lock_outline_rounded,
        'sessions',
      ),
    ],
  ),
  ScreenSpec(
    'worker-profile',
    'Worker profile',
    'Your work profile.',
    back: 'account',
    symbol: _person,
    blocks: [
      Field('Full name', 'Anitha R.', _person),
      Field('Preferred work location', 'Adyar, Chennai', _pin),
      Field(
        'Experience',
        '1',
        Icons.star_outline_rounded,
        kind: FieldKind.number,
      ),
      Field('Expected monthly pay', '20000', _pay, kind: FieldKind.number),
      Chips(['Food handling', 'Order packing']),
    ],
    action: ActionSpec('Save profile', 'account', icon: _done),
  ),
  ScreenSpec(
    'business',
    'Business profile',
    'Your business.',
    back: 'account',
    symbol: _business,
    blocks: [
      Status('Verified', Tone.success, _verify),
      Field('Business name', 'Grain & Kind', _business),
      Field('Employer type', 'Business', _work),
      Field('Contact person', 'Nila R.', _person),
      Field(
        'Description',
        'Independent bakery and small-batch kitchen in Adyar.',
        _file,
        kind: FieldKind.multiline,
      ),
    ],
    action: ActionSpec('Save business profile', 'employer', icon: _done),
  ),
  ScreenSpec(
    'driver',
    'Driver profile',
    'Driver profile.',
    subtitle: 'Complete your profile for driver onboarding.',
    back: 'roles',
    symbol: Icons.directions_car_outlined,
    blocks: [
      Status('Verification pending', Tone.warning, _clock),
      Field(
        'Driving experience · years',
        '4',
        Icons.star_outline_rounded,
        kind: FieldKind.number,
      ),
      Info(
        'Verification in progress',
        'Your verification status will appear here when reviewed.',
      ),
    ],
    action: ActionSpec('Save profile', 'account', icon: _done),
  ),
  ScreenSpec(
    'addresses',
    'Saved addresses',
    'Your addresses.',
    back: 'account',
    symbol: Icons.map_outlined,
    blocks: [
      Status('Default address', Tone.success, _pin),
      Tile(
        'Home',
        '12 2nd Cross Street, Adyar, Chennai 600020',
        _pin,
        'address-edit',
      ),
      Tile(
        'Work address',
        'Mylapore, Chennai, Tamil Nadu',
        _pin,
        'address-edit',
      ),
    ],
    action: ActionSpec(
      'Add an address',
      'address-edit',
      icon: Icons.add_rounded,
    ),
  ),
  ScreenSpec(
    'sessions',
    'Security',
    'Signed-in devices.',
    subtitle: 'Review active sessions and revoke access for a device.',
    back: 'account',
    symbol: Icons.lock_outline_rounded,
    blocks: [
      Tile(
        'This phone',
        'Android · Active now',
        _phone,
        null,
        tone: Tone.success,
      ),
      Tile('iPhone', 'Last active 12 January · iOS', _phone, 'demo-revoke'),
    ],
    action: ActionSpec('Sign out on all devices', 'phone', outline: true),
    footnote: 'This will sign you out on this phone too.',
  ),
  ScreenSpec(
    'interview-reply',
    'Interview response',
    'Respond to the invite.',
    subtitle: 'Bakery assistant · Grain & Kind',
    back: 'interview',
    symbol: _calendar,
    blocks: [
      Tile(
        '21 January · 10:30 am IST',
        'In person · Adyar, Chennai',
        _calendar,
        'interview',
      ),
      Info(
        'Choose your response',
        'Accept, decline or request another time. The employer can update the schedule.',
      ),
      InlineAction(ActionSpec('Accept this time', 'activity', icon: _done)),
      InlineAction(
        ActionSpec(
          'Request a different time',
          'activity',
          outline: true,
          icon: _clock,
        ),
      ),
      InlineAction(
        ActionSpec(
          'Decline invitation',
          'activity',
          outline: true,
          icon: Icons.close_rounded,
        ),
      ),
    ],
  ),
  ScreenSpec(
    'offer-decline',
    'Offer response',
    'Decline this offer?',
    subtitle: 'Bakery assistant · Grain & Kind',
    back: 'offer',
    symbol: Icons.close_rounded,
    blocks: [
      Field(
        'Reason · optional',
        'I accepted another opportunity.',
        _file,
        kind: FieldKind.multiline,
      ),
      Info(
        'Confirm your decision',
        'Your application will show that you declined the offer.',
        tone: Tone.warning,
      ),
    ],
    action: ActionSpec(
      'Decline offer',
      'activity',
      outline: true,
      icon: Icons.close_rounded,
    ),
  ),
  ScreenSpec(
    'withdraw',
    'Application',
    'Withdraw your application?',
    subtitle: 'Bakery assistant · Grain & Kind',
    back: 'application',
    symbol: _file,
    blocks: [
      Info(
        'Confirm withdrawal',
        'The employer will see that you withdrew this application.',
        tone: Tone.warning,
      ),
      InlineAction(
        ActionSpec('Keep application', 'application', outline: true),
      ),
    ],
    action: ActionSpec(
      'Withdraw application',
      'activity',
      icon: Icons.close_rounded,
    ),
  ),
  ScreenSpec(
    'report',
    'Report job',
    'Report this job.',
    subtitle: 'Bakery assistant · Grain & Kind',
    back: 'job',
    symbol: _flag,
    blocks: [
      Field('What’s the issue?', 'Misleading salary', _flag),
      Field(
        'Additional details · optional',
        'The salary quoted in person was lower than the advertised range.',
        _file,
        kind: FieldKind.multiline,
      ),
    ],
    action: ActionSpec('Submit report', 'job', icon: _done),
    footnote: 'The moderation team will review your report.',
  ),
  ScreenSpec(
    'scheduled',
    'Interview scheduled',
    'Invitation sent.',
    subtitle: 'Anitha R. · Bakery assistant',
    back: 'candidate',
    symbol: _calendar,
    illustration: Tone.success,
    blocks: [
      Status('Scheduled', Tone.success, _done),
      Details('Date', '21 January', _calendar, 'Time', '10:30 am IST', _clock),
      Info(
        'Awaiting a response',
        'Check the candidate’s interview status for acceptance, decline or a reschedule request.',
      ),
    ],
    action: ActionSpec('Back to candidate', 'candidate'),
  ),
  ScreenSpec(
    'send-offer',
    'Review offer',
    'Send this offer?',
    subtitle: 'Anitha R. · Bakery assistant',
    back: 'create-offer',
    symbol: _message,
    blocks: [
      Status('Draft · Version 1', Tone.violet, _file),
      Details(
        'Monthly pay',
        '₹21,000',
        _pay,
        'Start date',
        '1 February',
        _calendar,
      ),
      Info(
        'Full-time · Offer expires 27 January',
        'Morning shift, Monday to Saturday. One weekly rest day.',
      ),
    ],
    action: ActionSpec(
      'Send offer',
      'candidates',
      icon: Icons.north_east_rounded,
    ),
    footnote: 'You can track its status in the candidate’s record.',
  ),
  ScreenSpec(
    'preferences',
    'Preferences',
    'Preferences & privacy.',
    back: 'account',
    symbol: Icons.settings_outlined,
    blocks: [
      Tile('App language', 'English · தமிழ் available', _language, 'language'),
      Tile(
        'Service terms & privacy',
        'Review your consent records',
        _shield,
        'demo-consents',
      ),
      Tile(
        'Marketing consent',
        'Optional communications',
        _file,
        'demo-marketing',
      ),
      Tile(
        'Delete account',
        'Requires a recent sign-in',
        Icons.lock_outline_rounded,
        'demo-delete',
        tone: Tone.danger,
      ),
    ],
  ),
  ScreenSpec(
    'address-edit',
    'Address',
    'Address details.',
    back: 'addresses',
    symbol: _pin,
    blocks: [
      Field('Label', 'Home', _file),
      Field('Street address', '12 2nd Cross Street, Adyar', _pin),
      Field('City and district', 'Chennai', _pin),
      Field('State', 'Tamil Nadu', _pin),
      Field('Postal code', '600020', _pin, kind: FieldKind.number),
    ],
    action: ActionSpec('Save address', 'addresses', icon: _done),
  ),
  ScreenSpec(
    'admin',
    'Platform admin',
    'Job moderation.',
    subtitle: 'Review employer listings before publication.',
    back: 'gallery',
    symbol: _shield,
    topAction: ActionSpec('Job reports', 'reports', icon: _flag),
    blocks: [
      Spotlight('4 job posts', 'Awaiting publication review', _work),
      Tile(
        'Bakery counter staff',
        'Grain & Kind · Pending review',
        _work,
        'moderation',
      ),
      Tile(
        'Packing associate',
        'Flour District · Pending review',
        _work,
        'moderation',
      ),
      Tile('Job reports', 'Review submitted reports', _shield, 'reports'),
    ],
  ),
  ScreenSpec(
    'moderation',
    'Job review',
    'Bakery counter staff.',
    subtitle: 'Grain & Kind · Adyar, Chennai',
    back: 'admin',
    symbol: _terms,
    blocks: [
      Status('Pending review', Tone.warning, _clock),
      Details(
        'Monthly pay',
        '₹16k–19k',
        _pay,
        'Employment',
        'Full-time',
        _work,
      ),
      Info(
        'Listing summary',
        'Serve customers and pack takeaway orders during the bakery’s morning shift.',
      ),
      Field('Rejection reason · if needed', '', _file),
      InlineAction(
        ActionSpec(
          'Reject listing',
          'admin',
          outline: true,
          icon: Icons.close_rounded,
        ),
      ),
    ],
    action: ActionSpec('Approve publication', 'admin', icon: _done),
  ),
  ScreenSpec(
    'reports',
    'Job reports',
    'Job reports.',
    subtitle: 'Review reports and record the moderation outcome.',
    back: 'admin',
    symbol: _flag,
    blocks: [
      Status('Under review', Tone.warning, _clock),
      Section(
        'Bakery assistant',
        'Reported reason: misleading salary.',
        icon: _flag,
      ),
      Field('Resolution note', '', _file, kind: FieldKind.multiline),
      InlineAction(ActionSpec('Mark resolved', 'admin', icon: _done)),
      InlineAction(ActionSpec('Dismiss report', 'admin', outline: true)),
    ],
  ),
  ScreenSpec(
    'no-results',
    'Search',
    'No jobs match these filters.',
    subtitle: 'Try another search or widen the area you’re searching.',
    back: 'search',
    symbol: _search,
    illustration: Tone.violet,
    blocks: [
      Info(
        'Current filters',
        'Bakery · Chennai · ₹30,000 minimum monthly pay',
        icon: Icons.tune_rounded,
      ),
      InlineAction(
        ActionSpec('Edit filters', 'filters', icon: Icons.tune_rounded),
      ),
      InlineAction(ActionSpec('Browse all jobs', 'explore', outline: true)),
    ],
  ),
  ScreenSpec(
    'applied',
    'Application submitted',
    'Application sent.',
    subtitle: 'Bakery assistant · Grain & Kind',
    back: 'activity',
    symbol: _file,
    illustration: Tone.success,
    blocks: [
      Info(
        'What happens next',
        'Track the application and any replies in Your applications.',
      ),
      Tile(
        'Add a supporting document',
        'Attach a résumé to this application',
        _file,
        'documents',
      ),
    ],
    action: ActionSpec('Go to applications', 'activity'),
  ),
  ScreenSpec(
    'profile-required',
    'Application',
    'Complete your worker profile.',
    subtitle: 'A complete profile is required before you can apply.',
    back: 'job',
    symbol: _person,
    illustration: Tone.warning,
    blocks: [
      Info(
        'Get your profile ready',
        'Add your work preferences, experience and availability, then return to this job.',
      ),
    ],
    action: ActionSpec('Edit worker profile', 'worker-profile'),
  ),
  ScreenSpec(
    'worker-hired',
    'Employment',
    'You’re hired.',
    subtitle: 'Bakery assistant · Grain & Kind',
    back: 'activity',
    symbol: Icons.handshake_outlined,
    blocks: [
      Status('Hire confirmed', Tone.success, _done),
      Details(
        'Start date',
        '1 February',
        _calendar,
        'Monthly pay',
        '₹21,000',
        _pay,
      ),
      Info(
        'Work location',
        'Grain & Kind, 2nd Main Road, Adyar, Chennai',
        icon: _pin,
      ),
      Tile(
        'Application history',
        'See the steps that led to your hire',
        _terms,
        'application',
      ),
    ],
    action: ActionSpec('Back to applications', 'activity'),
  ),
  ScreenSpec(
    'new-candidate',
    'Candidate review',
    'Anitha R.',
    subtitle: 'Bakery assistant · Applied 12 January',
    back: 'candidates',
    symbol: _person,
    blocks: [
      Status('Under review', Tone.violet, _terms),
      Details(
        'Experience',
        '1 year',
        Icons.star_outline_rounded,
        'Available',
        '1 February',
        _calendar,
      ),
      Info(
        'Cover note',
        'I have one year of bakery counter experience and can work morning shifts.',
        icon: _file,
      ),
      Tile(
        'Candidate documents',
        '1 résumé · Private to this application',
        _file,
        'employer-docs',
      ),
    ],
    action: ActionSpec('Shortlist candidate', 'candidate', icon: _done),
  ),
  ScreenSpec(
    'employer-docs',
    'Candidate documents',
    'Application documents.',
    subtitle: 'Anitha R. · Bakery assistant',
    back: 'candidate',
    symbol: _file,
    blocks: [
      Tile('Anitha_R_resume.pdf', 'Résumé · Added 12 January', _file, null),
      Info(
        'Private attachment',
        'Access is limited to reviewers for this application.',
        icon: Icons.lock_outline_rounded,
      ),
    ],
  ),
  ScreenSpec(
    'joined',
    'Hiring record',
    'Joining recorded.',
    subtitle: 'Anitha R. · Bakery assistant',
    back: 'hire',
    symbol: _done,
    illustration: Tone.success,
    blocks: [
      Status('Joined', Tone.success, _done),
      Details(
        'Joined on',
        '1 February',
        _calendar,
        'Status',
        'Joined',
        _verify,
      ),
      Info(
        'Hiring record updated',
        'Anitha’s employment is now marked as joined.',
      ),
    ],
    action: ActionSpec('Back to hiring', 'candidates'),
  ),
];

final screensById = {for (final screen in screenCatalog) screen.id: screen};
