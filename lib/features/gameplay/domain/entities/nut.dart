/// A single hexagonal nut. Immutable; identity is [id].
class Nut {
  const Nut({
    required this.id,
    required this.colorId,
    this.isMystery = false,
    this.unlockAt = 0,
    bool? isLocked,
  }) : isLocked = isLocked ?? unlockAt > 0;

  final int id;

  /// Real colour. Rules always use this, even while [isMystery] hides it.
  final int colorId;

  /// When true the UI must show a question mark instead of the colour.
  final bool isMystery;

  /// A locked ("frozen") nut cannot be moved and blocks everything below it.
  final bool isLocked;

  /// Number of finished colours that thaws this nut (0 = never locked).
  final int unlockAt;

  Nut copyWith({bool? isMystery, bool? isLocked}) => Nut(
    id: id,
    colorId: colorId,
    isMystery: isMystery ?? this.isMystery,
    isLocked: isLocked ?? this.isLocked,
    unlockAt: unlockAt,
  );

  Map<String, dynamic> toJson() => {
    'i': id,
    'c': colorId,
    if (isMystery) 'm': 1,
    if (isLocked) 'l': 1,
    if (unlockAt > 0) 'u': unlockAt,
  };

  factory Nut.fromJson(Map<String, dynamic> j) => Nut(
    id: j['i'] as int,
    colorId: j['c'] as int,
    isMystery: j['m'] == 1,
    isLocked: j['l'] == 1,
    unlockAt: j['u'] as int? ?? 0,
  );

  @override
  bool operator ==(Object other) =>
      other is Nut &&
      other.id == id &&
      other.colorId == colorId &&
      other.isMystery == isMystery &&
      other.isLocked == isLocked &&
      other.unlockAt == unlockAt;

  @override
  int get hashCode => Object.hash(id, colorId, isMystery, isLocked, unlockAt);

  @override
  String toString() =>
      'Nut($id,c$colorId${isMystery ? ',?' : ''}${isLocked ? ',locked' : ''})';
}
