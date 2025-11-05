import 'package:flutter/material.dart';
import 'package:mompos_escucha/core/config.dart';
import 'package:mompos_escucha/screens/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.initSupabase();
  runApp(const MomposEscuchaApp());
}

class MomposEscuchaApp extends StatelessWidget {
  const MomposEscuchaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mompos Escucha',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const WelcomeScreen(),
    );
  }
}
