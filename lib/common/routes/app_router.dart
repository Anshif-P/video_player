import 'package:flutter/material.dart';

import '../../features/feed/presentation/screens/add_feed_screen.dart';
import '../../features/feed/presentation/screens/home_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/feed/presentation/screens/my_feeds_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String addFeed = '/add';
  static const String myFeeds = '/my-feeds';
}

Route<dynamic> onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.splash:
      return MaterialPageRoute(builder: (_) => const SplashScreen());
    case AppRoutes.login:
      return MaterialPageRoute(builder: (_) => const LoginScreen());
    case AppRoutes.home:
      return MaterialPageRoute(builder: (_) => const HomeScreen());
    case AppRoutes.addFeed:
      return MaterialPageRoute(builder: (_) => const AddFeedScreen());
    case AppRoutes.myFeeds:
      return MaterialPageRoute(builder: (_) => const MyFeedsScreen());
    default:
      return MaterialPageRoute(builder: (_) => const SplashScreen());
  }
}
