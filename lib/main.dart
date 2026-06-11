import 'package:flutter/material.dart';
import 'theme.dart';
import 'screens/app_scaffold.dart';

void main() => runApp(const SubscriptionApp());

class SubscriptionApp extends StatelessWidget {
  const SubscriptionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Subscription Analytics',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const AppScaffold(),
    );
  }
}
