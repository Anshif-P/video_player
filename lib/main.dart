import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'src/core/network/api_client.dart';
import 'src/core/storage/token_storage.dart';
import 'src/data/repositories/auth_repository.dart';
import 'src/presentation/providers/auth_provider.dart';
import 'src/routes/app_router.dart';
import 'src/design/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          AuthProvider(AuthRepository(ApiClient()), TokenStorage())
            ..loadToken(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Noviindus Task',
        theme: buildAppTheme(),
        initialRoute: AppRoutes.splash,
        onGenerateRoute: onGenerateRoute,
      ),
    );
  }
}
