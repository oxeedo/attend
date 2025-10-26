import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/qr_scanner_screen.dart';
import 'providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => AuthProvider(), child: const MyApp()),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().initAuth();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    final router = GoRouter(
      initialLocation: '/login',
      debugLogDiagnostics: false,
      refreshListenable: auth,
      redirect: (context, state) {
        // while auth is initializing, don't redirect
        if (auth.isLoading) return null;

        final loggedIn = auth.isAuthenticated;
        final path = state.uri.path;
        final loggingIn = path == '/login' || path == '/register';
        // allow query params if needed:
        // final loggingIn = path.startsWith('/login') || path.startsWith('/register');

        if (!loggedIn && !loggingIn) return '/login';
        if (loggedIn && path == '/login') return '/dashboard';
        return null;
      },
      routes: <GoRoute>[
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/scanner',
          builder: (context, state) => QRScannerScreen(),
        ),
      ],
    );

    return MaterialApp.router(
      title: 'Attend',
      theme: ThemeData(useMaterial3: true),
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
