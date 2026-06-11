// ignore: file_names
import 'package:app_prueba/src/presentation/pages/auth/login/login_page.dart';
import 'package:app_prueba/src/presentation/pages/home/HomePage.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
  ],
);
