/// When hidden (mystery) nuts show their real colour.
enum MysteryRevealRule {
  /// A hidden nut is revealed when it becomes the top nut of its bolt.
  onTop,

  /// Colour-reveal mode: as [onTop], and every finished colour also reveals
  /// the next hidden nut on each bolt.
  gradual,
}

/// Level-specific rule switches consumed by the engine.
class PuzzleRules {
  const PuzzleRules({
    this.revealRule = MysteryRevealRule.onTop,
    this.moveLimit,
  });

  final MysteryRevealRule revealRule;

  /// Challenge levels: maximum number of moves, or null for unlimited.
  final int? moveLimit;

  static const standard = PuzzleRules();
}
