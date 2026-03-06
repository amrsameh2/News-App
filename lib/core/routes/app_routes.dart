
import 'package:flutter/material.dart';
import 'package:news_app/core/routes/routes.dart';
import 'package:news_app/features/main_home/main_home.dart';
import 'package:news_app/features/onBoarding/onBoarding_view.dart';

class AppRoutes {
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      // case Routes.Splash:
      //   return MaterialPageRoute(builder: (_) => const OnBoardingScreen());
      case Routes.onBoarding:
        return MaterialPageRoute(builder: (_) => const  OnboardingView());
      case Routes.mainHome:
        return MaterialPageRoute(builder: (_) => const mainHome());
      
      
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
