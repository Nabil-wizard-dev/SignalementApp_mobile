import 'package:flutter/material.dart';
import 'screens/login.dart';
import 'screens/citoyen/home_citoyen.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Communauté',
      debugShowCheckedModeBanner: false,
      home: const LoginPage(),
      routes: {
        '/login': (_) => const LoginPage(),

      },
    );
  }
}
