import 'package:flutter/material.dart';
import 'package:chord_sense/app_shell.dart';
import 'package:chord_sense/services/storage_service.dart';
import 'package:chord_sense/theme/stage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  await StorageService.recordOpen();
  runApp(const ChordSenseApp());
}

class ChordSenseApp extends StatelessWidget {
  const ChordSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChordSense',
      debugShowCheckedModeBanner: false,
      theme: buildStageTheme(Brightness.light),
      darkTheme: buildStageTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const AppShell(),
    );
  }
}
