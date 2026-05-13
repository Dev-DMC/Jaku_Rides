import 'package:app_prueba/src/presentation/pages/auth/login/login_page.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Prueba',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple), useMaterial3: true),
      locale: const Locale('es', 'ES'),
      supportedLocales: const [Locale('es', 'ES')],
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      routes: {'/login': (context) => const LoginPage()},
    );
  }
}
