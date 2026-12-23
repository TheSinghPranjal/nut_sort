/// Something the player can build on the island.
class IslandItem {
  const IslandItem({
    required this.id,
    required this.cost,
    required this.levelsRequired,
    required this.x,
    required this.y,
    required this.size,
  });

  /// Also the name of its artwork file.
  final String id;

  /// Price in screws.
  final int cost;

  /// Completed levels needed before it can be built.
  final int levelsRequired;

  /// Centre of the base, as a fraction of the island picture.
  final double x;
  final double y;

  /// Width, as a fraction of the island picture.
  final double size;
}

abstract final class IslandCatalog {
  /// In build order. Costs add up to slightly less than levels 1-100 pay,
  /// so the island can be finished without perfect scores.
  static const items = [
    IslandItem(
      id: 'palm',
      cost: 10,
      levelsRequired: 1,
      x: .17,
      y: .54,
      size: .22,
    ),
    IslandItem(
      id: 'beach',
      cost: 14,
      levelsRequired: 4,
      x: .22,
      y: .74,
      size: .20,
    ),
    IslandItem(
      id: 'garden',
      cost: 18,
      levelsRequired: 8,
      x: .62,
      y: .70,
      size: .18,
    ),
    IslandItem(
      id: 'cottage',
      cost: 24,
      levelsRequired: 13,
      x: .33,
      y: .56,
      size: .22,
    ),
    IslandItem(
      id: 'bridge',
      cost: 28,
      levelsRequired: 20,
      x: .80,
      y: .68,
      size: .24,
    ),
    IslandItem(
      id: 'fountain',
      cost: 34,
      levelsRequired: 28,
      x: .46,
      y: .70,
      size: .16,
    ),
    IslandItem(
      id: 'pine',
      cost: 36,
      levelsRequired: 36,
      x: .74,
      y: .46,
      size: .17,
    ),
    IslandItem(
      id: 'windmill',
      cost: 44,
      levelsRequired: 45,
      x: .66,
      y: .52,
      size: .22,
    ),
    IslandItem(
      id: 'statue',
      cost: 48,
      levelsRequired: 55,
      x: .34,
      y: .82,
      size: .13,
    ),
    IslandItem(
      id: 'lighthouse',
      cost: 56,
      levelsRequired: 66,
      x: .85,
      y: .53,
      size: .16,
    ),
    IslandItem(
      id: 'balloon',
      cost: 60,
      levelsRequired: 80,
      x: .22,
      y: .36,
      size: .18,
    ),
    IslandItem(
      id: 'castle',
      cost: 70,
      levelsRequired: 92,
      x: .47,
      y: .47,
      size: .28,
    ),
  ];
}

class IslandProgress {
  const IslandProgress({this.built = const {}});

  final Set<String> built;

  double get fraction => built.length / IslandCatalog.items.length;

  IslandProgress withItem(String id) => IslandProgress(built: {...built, id});

  Map<String, dynamic> toJson() => {'built': built.toList()};

  factory IslandProgress.fromJson(Map<String, dynamic> j) =>
      IslandProgress(built: (j['built'] as List).cast<String>().toSet());
}

abstract interface class IslandRepository {
  IslandProgress load();
  Future<void> save(IslandProgress progress);
  Future<void> clear();
}
