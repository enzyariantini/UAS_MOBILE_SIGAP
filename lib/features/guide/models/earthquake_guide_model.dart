enum GuidePhaseType {
  before,
  during,
  after,
}

class EarthquakeGuideStep {
  final String title;
  final String description;

  const EarthquakeGuideStep({
    required this.title,
    required this.description,
  });
}

class EarthquakeGuideSection {
  final String id;
  final GuidePhaseType phase;
  final String title;
  final String subtitle;
  final List<EarthquakeGuideStep> steps;

  const EarthquakeGuideSection({
    required this.id,
    required this.phase,
    required this.title,
    required this.subtitle,
    required this.steps,
  });
}
