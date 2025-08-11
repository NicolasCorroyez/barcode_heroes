// main.dart
import 'package:flutter/material.dart';
import 'screens/game_home_screen.dart';

void main() {
  runApp(const BarcodeHeroesApp());
}

class BarcodeHeroesApp extends StatelessWidget {
  const BarcodeHeroesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Barcode Heroes',
      theme: ThemeData(primarySwatch: Colors.blue, fontFamily: 'Roboto'),
      home: const GameHomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
