import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/services/geofence_manager.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/hive_local_datasource.dart';
import 'presentation/providers/reminders_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Transparent status bar so gradient headers bleed through
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  await Hive.initFlutter();

  final datasource = HiveLocalDatasource();
  await datasource.init();

  await NotificationService.instance.initialize();

  runApp(
    ProviderScope(
      overrides: [
        hiveDatasourceProvider.overrideWithValue(datasource),
      ],
      child: const AvideEthiyooApp(),
    ),
  );
}

class AvideEthiyooApp extends ConsumerStatefulWidget {
  const AvideEthiyooApp({super.key});

  @override
  ConsumerState<AvideEthiyooApp> createState() => _AvideEthiyooAppState();
}

class _AvideEthiyooAppState extends ConsumerState<AvideEthiyooApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Delay until first frame so providers are ready
    WidgetsBinding.instance.addPostFrameCallback((_) => _startGeofencing());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    GeofenceManager.instance.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _startGeofencing();
  }

  Future<void> _startGeofencing() async {
    final reminders = ref.read(remindersProvider).valueOrNull ?? [];
    await GeofenceManager.instance.start(
      reminders: reminders,
      onTriggered: (reminder) async {
        await ref.read(remindersProvider.notifier).markTriggered(reminder.id);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(remindersProvider, (_, next) {
      GeofenceManager.instance.updateReminders(next.valueOrNull ?? []);
    });

    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
