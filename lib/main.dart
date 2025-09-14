import 'package:flutter/material.dart';
import 'package:rail_matrix/login_page.dart';
import 'package:rail_matrix/qr_details.dart';
import 'package:rail_matrix/raise_issue.dart';
import 'package:rail_matrix/scanner.dart';
import 'package:rail_matrix/splash_screen.dart';

void main(List<String> args) {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
      routes: {
        '/login': (context) => LoginScreen(),
        '/scanner': (context) => Scanner(),
      },
    );
  }
}
