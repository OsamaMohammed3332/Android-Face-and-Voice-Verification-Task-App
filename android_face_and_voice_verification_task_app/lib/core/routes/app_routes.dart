import 'package:flutter/material.dart';
import '../../features/splash/views/splash_screen.dart';
import '../../features/verification/views/verification_screen.dart';
import '../../features/success/views/success_screen.dart';

class AppRoutes {
  static const String splashScreen = '/';
  static const String verificationScreen = '/verification_screen';
  static const String successScreen = '/success_screen';

  static Map<String, WidgetBuilder> routes = {
    splashScreen: (context) => const SplashScreen(),
    verificationScreen: (context) => const VerificationScreen(),
    successScreen: (context) => const SuccessScreen(),
  };
}
