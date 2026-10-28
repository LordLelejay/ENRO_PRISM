import 'package:flutter/material.dart';

import 'models/procurement_record.dart';
import 'repositories/mock_procurement_repository.dart';
import 'screens/app_shell.dart';
import 'screens/login_screen.dart';

void main() => runApp(const EnroPrismApp());

class EnroPrismApp extends StatefulWidget {
  const EnroPrismApp({super.key});

  @override
  State<EnroPrismApp> createState() => _EnroPrismAppState();
}

class _EnroPrismAppState extends State<EnroPrismApp> {
  final repository = MockProcurementRepository();
  AppUser? user;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'ENRO-PRISM',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff006b68),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xfff8faf9),
          inputDecorationTheme: const InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(),
          ),
        ),
        home: user == null
            ? LoginScreen(onLogin: (account) => setState(() => user = account))
            : AppShell(
                user: user!,
                repository: repository,
                onLogout: () => setState(() => user = null),
              ),
      );
}
