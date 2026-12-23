import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/ballboy_provider.dart';
import 'providers/booking_provider.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/customer/customer_shell.dart';
import 'screens/setup_required_screen.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  String? firebaseError;
  var firebaseReady = false;

  try {
    final options = DefaultFirebaseOptions.currentPlatform;
    if (!options.apiKey.startsWith('GANTI_')) {
      await Firebase.initializeApp(options: options);
      firebaseReady = true;
    }
  } catch (e) {
    firebaseError = e.toString();
  }

  runApp(
    BallboyApp(
      firebaseReady: firebaseReady,
      firebaseError: firebaseError,
    ),
  );
}

class BallboyApp extends StatelessWidget {
  final bool firebaseReady;
  final String? firebaseError;

  const BallboyApp({
    super.key,
    required this.firebaseReady,
    this.firebaseError,
  });

  @override
  Widget build(BuildContext context) {
    if (!firebaseReady) {
      return MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: SetupRequiredScreen(errorDetail: firebaseError),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BallboyProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Memuat aplikasi...'),
            ],
          ),
        ),
      );
    }

    if (!auth.isAuthenticated) {
      return const AuthScreen();
    }

    if (auth.isAdmin) {
      return const AdminShell();
    }

    return const CustomerShell();
  }
}
