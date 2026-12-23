import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nut_sort/core/theme/app_text.dart';

/// Loads the bundled fonts, so layouts are measured with the real typeface.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await AppText.preload();
  await testMain();
}
