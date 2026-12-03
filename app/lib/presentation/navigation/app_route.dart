import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';
import 'screen_transitions.dart';

/// How a screen arrives, from the handoff's "Screen transitions" table.
///
/// Popping plays the same kind backwards, which gives the table's back and
/// down rows: the old screen leaves the way the new one came in, and the
/// screen beneath returns the way it left.
enum ScreenTransition {
  /// The first screen. No entrance.
  none(Duration.zero),

  /// Splash to Sign in or Home: incoming fades in 600 ms after 150 ms while
  /// the splash fades and grows to 1.05 over 550 ms.
  splash(Duration(milliseconds: 750)),

  /// Deeper screen (depth increases); pop gives "back".
  forward(AppDurations.screenSlide),

  /// Home or History to Camera; pop gives "down".
  up(AppDurations.screenUp),

  /// Same depth, or between the auth screens and the app.
  fade(AppDurations.screenFade);

  const ScreenTransition(this.duration);

  final Duration duration;
}

/// The one route type the app uses.
class AppRoute<T> extends PageRoute<T> {
  AppRoute({required this.builder, required this.transition, super.settings});

  final WidgetBuilder builder;
  final ScreenTransition transition;

  @override
  Duration get transitionDuration => transition.duration;

  @override
  Duration get reverseTransitionDuration => transition.duration;

  @override
  bool get opaque => true;

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final entering = ScreenTransitions.enter(transition, animation, child);
    return ScreenTransitions.exit(transition, secondaryAnimation, entering);
  }

  /// Tells the screen underneath how to leave, so its exit always matches the
  /// incoming screen's kind (e.g. the splash's own exit when Sign in arrives).
  @override
  DelegatedTransitionBuilder? get delegatedTransition => ScreenTransitions.delegateFor(transition);
}
