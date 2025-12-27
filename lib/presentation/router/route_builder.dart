import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class RouteTransition {
  const RouteTransition._(this.index);

  final int index;

  static const RouteTransition slideRight = RouteTransition._(0);
  static const RouteTransition slideLeft = RouteTransition._(1);
  static const RouteTransition slideUp = RouteTransition._(2);
  static const RouteTransition slideDown = RouteTransition._(3);
  static const RouteTransition fade = RouteTransition._(4);
  static const RouteTransition scale = RouteTransition._(5);
  static const RouteTransition none = RouteTransition._(6);

  static const List<RouteTransition> values = <RouteTransition>[
    slideRight,
    slideLeft,
    slideUp,
    slideDown,
    fade,
    scale,
    none,
  ];
}

abstract class RouteBuilder {
  static MaterialPageRoute<T> buildMaterialPageRoute<T>({
    required Widget page,
    RouteSettings? settings,
    RouteTransition transition = .slideRight,
    bool fullscreenDialog = false,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return MaterialPageRoute<T>(
      builder: (_) => page,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }

  static CupertinoPageRoute<T> buildCupertinoPageRoute<T>({
    required Widget page,
    RouteSettings? settings,
    RouteTransition transition = RouteTransition.slideRight,
    bool fullscreenDialog = false,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return CupertinoPageRoute<T>(
      builder: (_) => page,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
    );
  }
}
