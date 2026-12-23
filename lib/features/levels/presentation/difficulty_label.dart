import 'package:flutter/painting.dart';

import '../../../core/l10n/l10n.dart';
import '../domain/level_config.dart';

extension DifficultyLabel on Difficulty {
  String label(AppLocalizations l10n) => switch (this) {
    Difficulty.beginner => l10n.beginner,
    Difficulty.easy => l10n.easy,
    Difficulty.medium => l10n.medium,
    Difficulty.intermediate => l10n.intermediate,
    Difficulty.advanced => l10n.advanced,
    Difficulty.hard => l10n.hard,
    Difficulty.expert => l10n.expert,
    Difficulty.master => l10n.master,
    Difficulty.legend => l10n.legend,
    Difficulty.mythic => l10n.mythic,
    Difficulty.immortal => l10n.immortal,
  };

  Color get color => const [
    Color(0xFF7BEBAC),
    Color(0xFF59D6E8),
    Color(0xFF7FB2FF),
    Color(0xFFB79BFF),
    Color(0xFFFFC947),
    Color(0xFFFF9E62),
    Color(0xFFFF7A90),
    Color(0xFFFF8AD8),
    Color(0xFFFFE27A),
    Color(0xFF7DE3FF),
    Color(0xFFE3B8FF),
  ][index];
}
