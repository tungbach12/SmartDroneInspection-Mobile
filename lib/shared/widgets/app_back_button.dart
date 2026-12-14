import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Adaptive AppBar back button that pops when a prior route exists or navigates
/// to [fallbackRoute] so deep links, browser refreshes, and `context.go` entries
/// never leave a secondary screen without navigation.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, required this.fallbackRoute});

  final String fallbackRoute;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const BackButtonIcon(),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () {
        final router = GoRouter.maybeOf(context);
        if (router != null) {
          if (router.canPop()) {
            router.pop();
          } else if (Navigator.maybeOf(context)?.canPop() ?? false) {
            Navigator.of(context).pop();
          } else {
            router.go(fallbackRoute);
          }
          return;
        }
        Navigator.maybeOf(context)?.maybePop();
      },
    );
  }
}

/// Pushes [location] via [GoRouter] when present so web URLs and back history
/// stay synchronized, falling back to [Navigator.push] in standalone widget
/// tests without a router.
void pushRouteOrPage(
  BuildContext context, {
  required String location,
  required WidgetBuilder fallbackBuilder,
}) {
  final router = GoRouter.maybeOf(context);
  if (router != null) {
    router.push(location);
    return;
  }
  Navigator.of(context).push(MaterialPageRoute<void>(builder: fallbackBuilder));
}
