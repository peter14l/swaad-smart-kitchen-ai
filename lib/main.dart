import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await GeminiService.init();
  runApp(
    const ProviderScope(
      child: SwaadApp(),
    ),
  );
}

class SwaadApp extends ConsumerWidget {
  const SwaadApp({super.key});

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    GoRouter router = ref.watch(appRouterProvider);

    final themeMode = ref.watch(appStateProvider.select((state) => state.themeMode));

    return MaterialApp.router(
      title: 'Swaad - Smart Kitchen AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const <Locale>[
        Locale('en', ''),
        Locale('hi', ''),
        Locale('ta', ''),
        Locale('bn', ''),
        Locale('te', ''),
        Locale('mr', ''),
        Locale('gu', ''),
      ],
      routerConfig: router,
    );
  }
}
