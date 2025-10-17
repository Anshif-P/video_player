import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'common/network/api_client.dart';
import 'common/storage/token_storage.dart';
import 'features/auth/data/repository/auth_repository_impl.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/domain/usecases/login.dart';
import 'features/auth/presentation/provider/auth_provider.dart';
import 'common/routes/app_router.dart';
import 'common/style/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(
        LoginUseCase(AuthRepositoryImpl(AuthRemoteDataSource(ApiClient()))),
        TokenStorage(),
      )..loadToken(),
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
