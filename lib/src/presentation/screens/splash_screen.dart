import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../design/app_colors.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../routes/app_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _decideNext();
  }

  Future<void> _decideNext() async {
    final auth = context.read<AuthProvider>();
    // Ensure token is loaded from storage before navigating
    await auth.loadToken();
    // Print token for debugging
    // Note: this will appear in the debug console on app start
    // Avoid leaving this in production if the token is sensitive.
    // Use debugPrint to avoid truncation issues with long strings.
    debugPrint('Splash token: \\${auth.token ?? '(null)'}');
    // If token is already loaded and valid, go home; otherwise go to login
    final route = auth.isLoggedIn ? AppRoutes.home : AppRoutes.login;
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SizedBox(
          width: 36,
          height: 36,
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}
