import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voicer/core/router/app_router.dart';
import 'package:voicer/core/theme/app_theme.dart';

void main() {
  runApp(
    const ProviderScope(
      child: VoicerApp(),
    ),
  );
}

class VoicerApp extends ConsumerWidget {
  const VoicerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Voicer',
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
