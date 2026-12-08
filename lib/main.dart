import 'package:flutter/material.dart';
import 'screens/admin_web_screen.dart';
import 'screens/login_screen.dart';
import 'screens/user_home_screen.dart';
import 'services/lab_storage_service.dart';
import 'theme/sipelab_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LabStorageService.loadAll();
  runApp(const SipelabApp());
}

class SipelabApp extends StatefulWidget {
  const SipelabApp({super.key});

  @override
  State<SipelabApp> createState() => _SipelabAppState();
}

class _SipelabAppState extends State<SipelabApp> {
  String? _activeRole; // null = belum login, 'admin', atau 'user'
  String? _borrowerName;

  void _logout() {
    setState(() {
      _activeRole = null;
      _borrowerName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget homePage;

    if (_activeRole == 'admin') {
      homePage = AdminWebScreen(
        key: const ValueKey('admin-screen'),
        onLogout: _logout,
        onSwitchToUser: () {
          setState(() {
            _activeRole = 'user';
            _borrowerName ??= 'Mahasiswa / Peneliti';
          });
        },
      );
    } else if (_activeRole == 'user') {
      homePage = UserHomeScreen(
        key: const ValueKey('user-screen'),
        borrowerName: _borrowerName,
        onLogout: _logout,
        onSwitchToAdmin: () {
          setState(() => _activeRole = 'admin');
        },
      );
    } else {
      homePage = LoginScreen(
        key: const ValueKey('login-screen'),
        onLoginAdmin: (_) {
          setState(() => _activeRole = 'admin');
        },
        onLoginUser: (name) {
          setState(() {
            _borrowerName = name;
            _activeRole = 'user';
          });
        },
      );
    }

    return MaterialApp(
      title: 'SIPELAB',
      debugShowCheckedModeBanner: false,
      theme: SipelabTheme.lightTheme,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        child: homePage,
      ),
    );
  }
}