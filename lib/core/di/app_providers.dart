import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:zpendr/core/providers/navigation_provider.dart';
import 'package:zpendr/core/providers/theme_provider.dart';
import 'package:zpendr/features/home/providers/home_provider.dart';
import 'package:zpendr/features/transactions/providers/transaction_provider.dart';

List<SingleChildWidget> get appProviders => [
      ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ChangeNotifierProvider(create: (_) => HomeProvider()),
      ChangeNotifierProvider(create: (_) => TransactionProvider()),
    ];
