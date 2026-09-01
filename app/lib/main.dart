import 'package:app/theme/pallete.dart';
import 'package:flutter/material.dart';
import 'package:app/views/home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppPallete.backgroundColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppPallete.backgroundColor,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}
