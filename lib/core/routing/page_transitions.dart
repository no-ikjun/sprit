import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:sprit/widgets/ios/native_control.dart';

final spritPageTransitions = PageTransitionsTheme(builders: {
  ...const PageTransitionsTheme().builders,
  TargetPlatform.iOS: const _StationaryBackgroundTransitions(),
});

class _StationaryBackgroundTransitions extends CupertinoPageTransitionsBuilder {
  const _StationaryBackgroundTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Keep Cupertino's foreground motion and back gesture, without parallax.
    return super.buildTransitions(
      route,
      context,
      animation,
      kAlwaysDismissedAnimation,
      route.fullscreenDialog
          ? child
          : Stack(
              fit: StackFit.expand,
              children: [
                _TransitionBackdrop(animation: animation),
                child,
              ],
            ),
    );
  }
}

/// Flutter's iOS compositor splits drawing around underlying platform views.
/// Give the sliding route one continuous UIKit footprint so Flutter content
/// between its controls isn't clipped to the previous page's control bounds.
class _TransitionBackdrop extends StatusTransitionWidget {
  const _TransitionBackdrop({required super.animation});

  @override
  Widget build(BuildContext context) => Offstage(
        // Reuse the same view on pop so the first drag frame doesn't have
        // to wait for asynchronous platform view creation.
        offstage: !animation.status.isAnimating,
        child: const IgnorePointer(
          child: ExcludeSemantics(child: NativeControl('transitionBackdrop')),
        ),
      );
}
