import 'package:flutter/material.dart';
import 'splash_screen.dart';

void main() {
  runApp(const LogicLensApp());
}

class LogicLensApp extends StatelessWidget {
  const LogicLensApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LogicLens',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3F51B5)),
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: PremiumPageTransitionsBuilder(),
            TargetPlatform.iOS: PremiumPageTransitionsBuilder(),
            TargetPlatform.windows: PremiumPageTransitionsBuilder(),
            TargetPlatform.macOS: PremiumPageTransitionsBuilder(),
            TargetPlatform.linux: PremiumPageTransitionsBuilder(),
            TargetPlatform.fuchsia: PremiumPageTransitionsBuilder(),
          },
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

class PremiumPageTransitionsBuilder extends PageTransitionsBuilder {
  const PremiumPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Entering screen slides in from right to left with a premium cubic curve and fades in
    final slideIn = Tween<Offset>(
      begin: const Offset(0.2, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ));

    final fadeIn = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    ));

    // Exiting screen (when pushing another screen on top) slides slightly to the left and fades out
    final slideOut = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.05, 0.0),
    ).animate(CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ));

    final fadeOut = Tween<double>(
      begin: 1.0,
      end: 0.7,
    ).animate(CurvedAnimation(
      parent: secondaryAnimation,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    ));

    return SlideTransition(
      position: slideIn,
      child: FadeTransition(
        opacity: fadeIn,
        child: SlideTransition(
          position: slideOut,
          child: FadeTransition(
            opacity: fadeOut,
            child: child,
          ),
        ),
      ),
    );
  }
}
