import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/bootstrap.dart';
import 'core/theme/app_text.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge),
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
    AppText.preload(),
  ]);
  final preferences = await SharedPreferences.getInstance();
  final overrides = await createOverrides(
    store: await openStore(),
    preferences: preferences,
  );
  runApp(
    ProviderScope(
      overrides: [...overrides, ...createPlatformOverrides(preferences)],
      child: const NutSortApp(),
    ),
  );
}
