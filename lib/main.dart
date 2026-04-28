import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tugastpm/providers/transaksi_provider.dart';
import 'pages/dashboard_page.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => TransaksiProvider())],
      child: MaterialApp(
        title: 'Smart Expense Tracker',
        theme: ThemeData.dark().copyWith(
          primaryColor: Colors.teal,
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.grey.shade900,
          colorScheme: const ColorScheme.dark(
            primary: Colors.teal,
            onPrimary: Colors.white,
          ),
        ),
        home: const DashboardPage(),
        debugShowCheckedModeBanner: false,
        locale: const Locale('id', 'ID'),
      ),
    );
  }
}
