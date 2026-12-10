import 'package:material_ui/material_ui.dart';

import 'atomic_theme.dart';

/// Creates a route that slides [page] up from the bottom of the screen.
Route<T> slideUpRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (_, _, _) => page,
    transitionDuration: AtomicMotion.defaultSlow,
    transitionsBuilder: (_, Animation<double> animation, _, Widget child) {
      final position = Tween<Offset>(
        begin: const Offset(0.0, 1.0),
        end: const Offset(0.0, 0.0),
      ).chain(CurveTween(curve: AtomicMotion.defaultStandard));
      return SlideTransition(
        position: position.animate(animation),
        child: child,
      );
    },
  );
}
