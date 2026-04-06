import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:zpendr/core/di/app_providers.dart';
import 'package:zpendr/core/routing/app_router.dart';
import 'package:zpendr/core/theme/app_theme.dart';
import 'package:zpendr/core/providers/theme_provider.dart';
import 'package:zpendr/features/goals/data/models/goal_model.dart';
import 'package:zpendr/features/transactions/data/models/transaction_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Hive.initFlutter();
  Hive.registerAdapter(TransactionModelAdapter());
  Hive.registerAdapter(GoalModelAdapter());

  await Hive.openBox<TransactionModel>('transactions');
  await Hive.openBox<GoalModel>('goals');
  await Hive.openBox('settings');

  setupRouter();

  runApp(
    MultiProvider(
      providers: appProviders,
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Zpendr',

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: context.watch<ThemeProvider>().themeMode,
      routerConfig: router, 
    );
  }
}