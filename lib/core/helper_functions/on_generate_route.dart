import 'package:firebase_course/features/auth/presentation/views/sign_in_view.dart';
import 'package:firebase_course/features/auth/presentation/views/sign_up_view.dart';
import 'package:firebase_course/features/home/presentation/views/home_view.dart';
import 'package:firebase_course/features/on_boarding/presentation/views/on_boarding_view.dart';
import 'package:firebase_course/features/splash/presentation/views/splash_view.dart';
import 'package:flutter/material.dart';

Route<dynamic> onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case SplashView.routeName:
      return MaterialPageRoute(builder: (context) => const SplashView());
    case OnBoardingView.routeName:
      return MaterialPageRoute(builder: (context) => const OnBoardingView());
    case SigninView.routeName:
      return MaterialPageRoute(builder: (context) => const SigninView());
    case SignUpView.routeName:
      return MaterialPageRoute(builder: (context) => const SignUpView());
    case HomeView.routeName:
      return MaterialPageRoute(builder: (context) => const HomeView());

    default:
      return MaterialPageRoute(builder: (context) => const Scaffold());
  }
}
