import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

import '../routes/app_routes.dart';

class DeepLinkHandler {
  final AppLinks _appLinks = AppLinks();
  final GlobalKey<NavigatorState> navigatorKey;

  DeepLinkHandler({required this.navigatorKey});

  void init() async {
    _appLinks.uriLinkStream.listen((uri) {
      _handleLink(uri);
    });

    final initialLink = await _appLinks.getInitialLink();
    if (initialLink != null) {
      _handleLink(initialLink);
    }
  }

  void _handleLink(Uri uri) {
    final path = uri.path;

    switch (path) {
      case AppRoutes.productDetails:
        final productId = uri.queryParameters['id'];
        if (productId != null) {
          navigatorKey.currentState?.pushNamed(
            AppRoutes.productDetails,
            arguments: productId,
          );
        }
        break;

      case AppRoutes.cart:
        navigatorKey.currentState?.pushNamed(AppRoutes.cart);
        break;

      case AppRoutes.myOrders:
        navigatorKey.currentState?.pushNamed(AppRoutes.myOrders);
        break;

      default:
        break;
    }
  }
}
