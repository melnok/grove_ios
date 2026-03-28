import 'package:flutter/material.dart';

/// Transición de página personalizada: slide horizontal + fade.
/// Reemplaza la transición default de Flutter en toda la app.
///
/// Uso:
///   Navigator.push(context, GroveRoute(builder: (_) => MiPantalla()));
class GroveRoute<T> extends PageRouteBuilder<T> {
  GroveRoute({required WidgetBuilder builder, super.settings})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Slide desde la derecha
            final slide = Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            ));

            // Fade sutil al entrar
            final fade = Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: animation,
                curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
              ),
            );

            // La pantalla anterior se oscurece ligeramente al salir
            final secondaryFade = Tween<double>(begin: 1.0, end: 0.92).animate(
              CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeIn),
            );

            return FadeTransition(
              opacity: secondaryFade,
              child: FadeTransition(
                opacity: fade,
                child: SlideTransition(position: slide, child: child),
              ),
            );
          },
        );
}

/// Extensión conveniente para navegar con transición Grove
extension GroveNavigator on BuildContext {
  Future<T?> grovePush<T>(Widget screen) {
    return Navigator.of(this).push<T>(
      GroveRoute(builder: (_) => screen),
    );
  }

  void grovePop<T>([T? result]) {
    Navigator.of(this).pop<T>(result);
  }
}
