import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../gameplay/presentation/providers/game_controller.dart';
import '../../../island/presentation/providers/island_providers.dart';
import '../../../levels/presentation/providers/level_providers.dart';
import '../../../powerups/presentation/providers/power_up_providers.dart';
import '../../../rewards/presentation/providers/reward_providers.dart';

/// Erases everything the player has earned. Settings are kept.
Future<void> resetAllProgress(WidgetRef ref) => Future.wait([
  ref.read(savedGameRepositoryProvider).clearAll(),
  ref.read(progressProvider.notifier).reset(),
  ref.read(walletProvider.notifier).reset(),
  ref.read(powerUpProvider.notifier).reset(),
  ref.read(islandProvider.notifier).reset(),
]);
