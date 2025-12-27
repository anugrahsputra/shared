import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:shared/shared.dart';

class RouteNavigation {
  static bool canPop(BuildContext context) => Navigator.of(context).canPop();

  static bool isCurrentPage(BuildContext context) {
    return ModalRoute.of(context)?.isCurrent ?? false;
  }

  static bool canNavigate(BuildContext context) {
    if (context.mounted) {
      return true;
    } else {
      return false;
    }
  }

  static void back<T>(BuildContext context, [T? result]) {
    if (canPop(context)) {
      Navigator.of(context).pop(result);
    }
  }

  static void push(
    BuildContext context,
    Widget page, {
    RouteTransition transition = RouteTransition.slideRight,
    bool fullscreenDialog = false,
    Object? arguments,
  }) {
    if (!canNavigate(context)) return;

    Navigator.of(context).push(
      Platform.isAndroid
          ? RouteBuilder.buildMaterialPageRoute(
              page: page,
              settings: RouteSettings(arguments: arguments),
              transition: transition,
              fullscreenDialog: fullscreenDialog,
            )
          : RouteBuilder.buildCupertinoPageRoute(
              page: page,
              settings: RouteSettings(arguments: arguments),
              transition: transition,
              fullscreenDialog: fullscreenDialog,
            ),
    );
  }
}
