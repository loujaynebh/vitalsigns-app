import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/root_screen.dart';
import 'services/vitals_provider.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const VitalSignsApp());
}

class VitalSignsApp extends StatelessWidget {
  const VitalSignsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VitalsDataProvider()..start(),
      child: MaterialApp(
        title: 'Vital Signs Monitor',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const RootScreen(),
      ),
    );
  }
}
