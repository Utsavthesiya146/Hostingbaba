import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import 'config/app_config.dart';
import 'screens/home_shell.dart';
import 'services/session_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await InAppWebViewController.setWebContentsDebuggingEnabled(kDebugMode);
  }

  // Restore saved auth cookies & session before WebView mounts.
  await SessionService.instance.restoreSession();
  final initialUrl = await SessionService.instance.getInitialUrl();

  runApp(HostingBabaApp(initialUrl: initialUrl));
}

class HostingBabaApp extends StatelessWidget {
  const HostingBabaApp({
    super.key,
    this.initialUrl = AppConfig.baseUrl,
  });

  final String initialUrl;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppConfig.backgroundDark,
        colorScheme: const ColorScheme.dark(
          primary: AppConfig.primaryRed,
          surface: AppConfig.cardDark,
        ),
        useMaterial3: true,
      ),
      home: HomeShell(initialUrl: initialUrl),
    );
  }
}
