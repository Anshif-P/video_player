import 'package:flutter/material.dart';
import 'package:noviindus_machine_task/features/auth/presentation/provider/auth_provider.dart';
import 'package:provider/provider.dart';

import '../../../../common/style/app_colors.dart';

import '../../../../common/routes/app_router.dart';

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

    await auth.loadToken();

    debugPrint('Splash token: \\${auth.token ?? '(null)'}');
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
