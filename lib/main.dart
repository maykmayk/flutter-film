import 'package:flutter/material.dart';
import 'app.dart';
import 'theme/app-theme.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.dark,
      home: const AppShell(),
    );
  }
}