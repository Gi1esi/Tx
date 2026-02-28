import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/transactions/data/sms/parsers/sms_import_service.dart';

void main() {
  runApp(
    const ProviderScope(
      child: TransactlyApp(),
    ),
  );
}

class TransactlyApp extends ConsumerWidget {
  const TransactlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Start listening for incoming SMS in real time
    ref.watch(smsImportServiceProvider).startListening();

    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Transactly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: router,
    );
  }
}