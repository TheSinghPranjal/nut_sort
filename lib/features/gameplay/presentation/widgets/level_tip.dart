import '../../../../core/l10n/l10n.dart';
import '../../domain/usecases/tutorial_guide.dart';
import '../providers/game_session.dart';

/// Levels that introduce a mechanic. Tests check these against level data.
abstract final class IntroLevels {
  static const extraBolt = 21;
  static const lockedBolt = 28;
  static const limitedMoves = 30;
  static const tallBolts = 36;
  static const mystery = 51;
  static const frozenNuts = 56;
  static const colorReveal = 71;
}

/// Instruction shown above the board, or null when the level needs none.
String? levelTip(AppLocalizations l10n, GameSession s) {
  if (const TutorialGuide().nextTap(s.level, s.puzzle) != null) {
    return s.puzzle.selectedBoltId == null ? l10n.tipSelect : l10n.tipPlace;
  }
  return switch (s.level.id) {
    1 || 3 => l10n.tipGoal,
    2 => l10n.tipMatch,
    4 => l10n.tipEmpty,
    5 => l10n.tipUndo,
    6 => l10n.tipDrag,
    7 => l10n.tipHint,
    8 => l10n.tipPlan,
    9 => l10n.tipStars,
    10 => l10n.tipReady,
    IntroLevels.extraBolt => l10n.tipExtraBolt,
    IntroLevels.lockedBolt => l10n.tipLocked,
    IntroLevels.limitedMoves => l10n.tipLimit,
    IntroLevels.tallBolts => l10n.tipTall,
    IntroLevels.mystery => l10n.tipMystery,
    IntroLevels.frozenNuts => l10n.tipFrozen,
    IntroLevels.colorReveal => l10n.tipReveal,
    _ => null,
  };
}
