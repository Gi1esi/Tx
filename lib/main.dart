import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/notifications/budget_alert_watcher.dart';
import 'core/notifications/notification_service.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/transactions/data/sms/parsers/sms_import_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initNotifications();
  runApp(
    const ProviderScope(
      child: TransactlyApp(),
    ),
  );
}

class TransactlyApp extends ConsumerStatefulWidget {
  const TransactlyApp({super.key});

  @override
  ConsumerState<TransactlyApp> createState() => _TransactlyAppState();
}

class _TransactlyAppState extends ConsumerState<TransactlyApp>
    with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Import on cold start
    _backgroundImport();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Import whenever app comes back to foreground
    if (state == AppLifecycleState.resumed) {
      _backgroundImport();
    }
  }

  void _backgroundImport() {
    ref.read(smsImportServiceProvider).importSinceLastRun();
  }

  @override
  Widget build(BuildContext context) {
    // Start listening for incoming SMS in real time
    ref.watch(smsImportServiceProvider).startListening();

    // Start watching budgets and firing threshold alerts
    ref.watch(budgetAlertWatcherProvider);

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