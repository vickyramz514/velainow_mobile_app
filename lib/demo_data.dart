import 'package:material_ui/material_ui.dart';

import 'screen_catalog.dart';

class DemoJob {
  const DemoJob(
    this.id,
    this.title,
    this.employer,
    this.location,
    this.wage,
    this.monthlyMin,
    this.category,
    this.icon, {
    this.employment = 'Full-time',
    this.experience = '0–1 year',
    this.description = 'Help prepare fresh bakes, pack orders, and keep the counter ready for the morning rush.',
  });

  final String id;
  final String title;
  final String employer;
  final String location;
  final String wage;
  final int monthlyMin;
  final String category;
  final IconData icon;
  final String employment;
  final String experience;
  final String description;

  String get searchText =>
      '$title $employer $location $category $employment'.toLowerCase();
}

const demoJobs = [
  DemoJob(
    'bakery',
    'Bakery assistant',
    'Grain & Kind',
    'Adyar · 2.4 km',
    '₹18,000–22,000',
    18000,
    'Hospitality',
    Icons.bakery_dining_outlined,
  ),
  DemoJob(
    'counter',
    'Counter associate',
    'Chennai Fresh',
    'Besant Nagar · 3.1 km',
    '₹15,000–18,000',
    15000,
    'Retail',
    Icons.storefront_outlined,
    description: 'Help customers find what they need, restock the counter, and close out daily sales.',
  ),
  DemoJob(
    'butter',
    'Bakery counter staff',
    'Butter & Mill',
    'Mylapore · 4.0 km',
    '₹16,000–19,000',
    16000,
    'Hospitality',
    Icons.shopping_bag_outlined,
    description: 'Serve customers and pack takeaway orders during the bakery’s morning shift.',
  ),
  DemoJob(
    'flour',
    'Production assistant',
    'Flour District',
    'Guindy · 5.2 km',
    '₹17,000–20,000',
    17000,
    'Hospitality',
    Icons.kitchen_outlined,
    description: 'Prepare ingredients, assist with baking, and organize dispatch orders.',
  ),
  DemoJob(
    'delivery',
    'Delivery partner',
    'Neighbour Parcel',
    'Adyar · 2.9 km',
    '₹16,000–23,000',
    16000,
    'Delivery',
    Icons.delivery_dining_outlined,
    description:
        'Collect and deliver local parcels in Adyar and nearby neighbourhoods.',
  ),
];

DemoJob jobById(String id) =>
    demoJobs.firstWhere((job) => job.id == id, orElse: () => demoJobs.first);

class DemoStore extends ChangeNotifier {
  final saved = <String>{'bakery', 'butter'};
  final submitted = <String>{};
  final fields = <String, String>{};
  Workspace workspace = Workspace.worker;
  String language = 'en';
  String search = '';
  String category = '';
  String otp = '';
  String activeJobId = 'bakery';
  int minimumPay = 0;
  bool sampleDocumentAdded = false;
  bool marketing = false;

  DemoJob get activeJob => jobById(activeJobId);

  Iterable<DemoJob> get results => demoJobs.where((job) {
    final query = search.trim().toLowerCase();
    return (query.isEmpty || job.searchText.contains(query)) &&
        (category.isEmpty || job.category == category) &&
        job.monthlyMin >= minimumPay;
  });

  void toggleSaved(String id) {
    if (!saved.remove(id)) saved.add(id);
    notifyListeners();
  }

  void selectJob(String id) {
    activeJobId = id;
    notifyListeners();
  }

  void searchJobs({String? query, String? category, int? minimumPay}) {
    if (query != null) search = query;
    if (category != null) this.category = category;
    if (minimumPay != null) this.minimumPay = minimumPay;
    notifyListeners();
  }

  void saveLanguage(String value) {
    language = value;
    notifyListeners();
  }

  void submitSelectedJob() {
    submitted.add(activeJobId);
    notifyListeners();
  }

  void addDocument() {
    sampleDocumentAdded = true;
    notifyListeners();
  }

  void toggleMarketing() {
    marketing = !marketing;
    notifyListeners();
  }
}
