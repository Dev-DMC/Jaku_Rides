import 'package:app_prueba/src/presentation/pages/auth/login/login_content.dart';
import 'package:flutter/material.dart';

// CORRECCIÓN 1: snake_case → PascalCase en nombre de clase
// CORRECCIÓN 2: StatefulWidget → StatelessWidget (no hay estado que manejar)
// CORRECCIÓN 3: Scaffold eliminado de login_page para evitar Scaffold anidado
//               (LoginContent ya tiene su propio Scaffold internamente)

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoginContent();
  }
}
