import 'package:flutter/material.dart';
import 'views/matakuliah_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Akademik',
      home: MatakuliahView(),
    );
  }
}