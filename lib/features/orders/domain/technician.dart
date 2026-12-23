/// Nivel del técnico: mientras más alto, menos tarifa cobra CHAMBA.
enum TechnicianLevel {
  base('BASE', 0.20),
  pro('PRO', 0.15),
  elite('ÉLITE', 0.10);

  const TechnicianLevel(this.label, this.feeRate);

  final String label;

  /// Sobre la mano de obra y sin IGV.
  final double feeRate;
}

class Technician {
  const Technician({
    required this.id,
    required this.name,
    required this.initials,
    required this.level,
    required this.rating,
    required this.jobs,
    required this.trades,
    this.district,
    this.about,
    this.verifications = const [],
    this.metrics = const [],
    this.inYourBuilding,
    this.verifiedJobs = 0,
    this.works = const [],
    this.reviews = const [],
  });

  final String id;
  final String name;
  final String initials;
  final TechnicianLevel level;
  final String rating;
  final int jobs;
  final List<String> trades;
  final String? district;
  final String? about;
  final List<String> verifications;
  final List<({String label, String value})> metrics;
  final ({String title, String detail})? inYourBuilding;
  final int verifiedJobs;
  final List<TechnicianWork> works;
  final List<TechnicianReview> reviews;

  /// Con pocos trabajos se muestra como nuevo en vez de su nivel.
  bool get isNew => jobs < 10;

  String get firstName => name.split(' ').first;
}

class TechnicianWork {
  const TechnicianWork(this.title, this.trade, this.detail);

  final String title;
  final String trade;
  final String detail;
}

class TechnicianReview {
  const TechnicianReview(this.stars, this.author, this.text, this.tags);

  final int stars;
  final String author;
  final String text;
  final List<String> tags;
}
