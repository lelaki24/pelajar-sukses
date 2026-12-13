import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'utils/app_assets.dart';
import 'utils/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  var showOnboarding = true;
  try {
    final prefs = await SharedPreferences.getInstance();
    showOnboarding = !(prefs.getBool(PrefKeys.firstLaunchDone) ?? false);
  } catch (_) {
    showOnboarding = true;
  }

  runApp(PelajarSuksesApp(showOnboarding: showOnboarding));
}

class PelajarSuksesApp extends StatelessWidget {
  const PelajarSuksesApp({super.key, required this.showOnboarding});

  final bool showOnboarding;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pelajar Sukses',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      scrollBehavior: const _AppScrollBehavior(),
      home: showOnboarding ? const OnboardingScreen() : const MainShell(),
    );
  }
}

/// Mengizinkan scroll dengan mouse/trackpad saat dijalankan di Chrome.
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}
