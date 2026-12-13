import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/firebase/firebase_bootstrap.dart';
import 'core/l10n/l10n.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'features/auth/providers/auth_providers.dart';
import 'features/match_history/data/hive_initializer.dart';
import 'features/sync/presentation/cloud_sync_bootstrap.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await HiveInitializer.init();

  final prefs = await SharedPreferences.getInstance();

  await bootstrapFirebase();

  runApp(
    ProviderScope(
      // O Riverpod 3 refaz providers com erro automaticamente. Desligado para
      // manter o comportamento anterior: o erro aparece e o usuário escolhe
      // "Tentar novamente".
      retry: (retryCount, error) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const CloudSyncBootstrap(
        child: TurnWiseApp(),
      ),
    ),
  );
}

class TurnWiseApp extends ConsumerWidget {
  const TurnWiseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the GoRouter provider so it rebuilds correctly on auth state changes
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      locale: const Locale('pt', 'BR'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
