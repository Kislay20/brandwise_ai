import 'package:brandwise_flutter/screens/history_screen.dart';
import 'package:flutter/material.dart';
import 'screens/input_screen.dart';
import 'screens/results_screen.dart';

void main() => runApp(BrandWiseApp());

class BrandWiseApp extends StatelessWidget {
  const BrandWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BrandWise AI',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: InputScreen(),
      routes: {
        '/results': (_) => ResultsScreen(),
        '/history': (_) => const HistoryScreen(),
      },
    );
  }
}
