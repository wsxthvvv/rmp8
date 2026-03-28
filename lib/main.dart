import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:prakt8_shop/firebase_options.dart';
import 'package:prakt8_shop/screens/auth_screen.dart';
import 'package:prakt8_shop/screens/home_shell.dart';
import 'package:prakt8_shop/services/shop_repository.dart';

const Color _kDarkLavender = Color(0xFF5D4E75);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const Prakt8ShopApp());
}

class Prakt8ShopApp extends StatelessWidget {
  const Prakt8ShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = ShopRepository();
    return MaterialApp(
      title: 'Практика 8 — магазин',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _kDarkLavender,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _kDarkLavender,
          foregroundColor: Color(0xFFF5F0FA),
          elevation: 0,
        ),
        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: const Color(0xFFE8E0F2),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                color: _kDarkLavender,
                fontWeight: FontWeight.w600,
              );
            }
            return const TextStyle(color: Color(0xFF6B5E7D));
          }),
        ),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snap.hasData) {
            return HomeShell(repository: repo);
          }
          return const AuthScreen();
        },
      ),
    );
  }
}
