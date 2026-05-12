import 'package:auto_trading_app/consts/servers/notification_service.dart';
import 'package:auto_trading_app/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'blocs/dashboard/dashboard_cubit.dart';
import 'blocs/trade/trade_cubit.dart';
import 'blocs/history/history_cubit.dart';
import 'blocs/bot/bot_cubit.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService().init();
  runApp(const AutoTradingApp());
}

class AutoTradingApp extends StatelessWidget {
  const AutoTradingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => DashboardCubit()..loadDashboard()),
        BlocProvider(create: (_) => TradeCubit()),
        BlocProvider(create: (_) => HistoryCubit()..loadHistory()),
        BlocProvider(create: (_) => BotCubit()),
      ],
      child: MaterialApp(
        title: 'AutoTrade',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}


// I can help you turn this into resume + LinkedIn killer post 🚀