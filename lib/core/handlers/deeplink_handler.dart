import 'package:go_router/go_router.dart';
import '../utils/logger/logger.dart';

class DeeplinkRoute {
  final String path;
  final String? productId;
  final bool isProductRoute;
  final Map<String, dynamic>? extra;
  final Map<String, String>? queryParameters;

  const DeeplinkRoute({
    required this.path,
    this.productId,
    this.isProductRoute = false,
    this.extra,
    this.queryParameters,
  });
}

enum DeeplinkType { product, unknown }

class DeeplinkHandler {
  static Future<void> handleDeeplink(Uri uri, GoRouter router) async {
    try {
      Log.i('Deeplink', 'Processing deeplink: $uri');

      final route = _parseRoute(uri);
      Log.i('Deeplink', 'Navigating to: ${route.path}');

      await Future.delayed(const Duration(milliseconds: 200));

      try {
        router.go(route.path, extra: route.extra);
      } catch (navigationError) {
        Log.e(
          'Deeplink',
          'Navigation error, trying fallback: $navigationError',
        );
        router.go('/products');
      }
    } catch (e) {
      Log.e('Deeplink', 'Error handling deeplink: $e');
      _handleDeeplinkError(e, router);
    }
  }

  static DeeplinkRoute _parseRoute(Uri uri) {
    final segments = uri.pathSegments;
    final queryParams = uri.queryParameters;
    final host = uri.host;
    final scheme = uri.scheme;

    Log.d('Deeplink', 'Parsing URI: $uri');
    Log.d('Deeplink', 'Scheme: $scheme, Host: $host, Segments: $segments');

    if (scheme == 'myapp') {
      if ((host == 'product') && segments.length == 1) {
        final productId = segments[0];
        return DeeplinkRoute(
          path: '/products/$productId',
          productId: productId,
          isProductRoute: true,
          queryParameters: queryParams,
        );
      }
    }
    throw UnsupportedError('Unsupported deeplink format: $uri');
  }

  static void _handleDeeplinkError(dynamic error, GoRouter router) {
    Log.e('Deeplink', 'Falling back to products page due to error: $error');
    router.go('/products');
  }

  static DeeplinkType getDeeplinkType(Uri uri) {
    final segments = uri.pathSegments;

    if (segments.isNotEmpty) {
      switch (segments[0]) {
        case 'product':
          return DeeplinkType.product;
      }
    }

    return DeeplinkType.unknown;
  }
}
