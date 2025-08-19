import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../features/splash/presentation/pages/splash_page.dart';
import '../../../features/products/presentation/pages/products_page.dart';
import '../../../features/products/presentation/pages/product_details_wrapper.dart';
import '../../../features/products/presentation/pages/product_not_found_page.dart';
import '../../../features/cart/presentation/pages/cart_page.dart';
import '../../../features/profile/presentation/pages/profile_page.dart';
import '../../../features/profile/presentation/pages/theme_settings_page.dart';
import '../../../features/in_app_purchase/presentation/pages/in_app_purchase_page.dart';
import '../../../features/profile/presentation/pages/coin_history_page.dart';
import '../../core/utils/logger/logger.dart';
import '../widgets/shell_scaffold.dart';

class AppRouter {
  static const String productsRoute = 'products';
  static const String productDetailsRoute = 'product-details';
  static const String productNotFoundRoute = 'product-not-found';
  static const String cartRoute = 'cart';
  static const String profileRoute = 'profile';
  static const String inAppPurchaseRoute = 'in-app-purchase';
  static const String themeSettingsRoute = 'theme-settings';
  static const String coinHistoryRoute = 'coin-history';
  static const String splashRoute = 'splash';

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> shellNavigatorKey =
      GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      Log.d('AppRouter', 'Redirecting to: ${state.matchedLocation}');
      return null;
    },
    errorBuilder: (context, state) {
      Log.w('AppRouter', 'Route error for: ${state.uri}');
      if (state.uri.scheme == 'myapp') {
        Log.d(
          'AppRouter',
          'Custom scheme routing error - showing loading state',
        );
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
          ),
        );
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Page Not Found')),
        body: const Center(
          child: Text('The requested page could not be found.'),
        ),
      );
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: splashRoute,
        builder: (context, state) => const SplashPage(),
      ),
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) => ShellScaffold(child: child),
        routes: [
          GoRoute(
            path: '/products',
            name: productsRoute,
            pageBuilder:
                (context, state) => NoTransitionPage<void>(
                  key: state.pageKey,
                  child: const ProductsPage(),
                ),
            routes: [
              GoRoute(
                path: ':id',
                name: productDetailsRoute,
                pageBuilder:
                    (context, state) => MaterialPage<void>(
                      key: ValueKey(
                        'product_details_${state.pathParameters['id']}',
                      ),
                      child: ProductDetailsWrapper(
                        key: ValueKey('wrapper_${state.pathParameters['id']}'),
                        productId: state.pathParameters['id']!,
                      ),
                    ),
              ),
              GoRoute(
                path: 'not-found',
                name: productNotFoundRoute,
                builder: (context, state) => const ProductNotFoundPage(),
              ),
            ],
          ),
          GoRoute(
            path: '/cart',
            name: cartRoute,
            pageBuilder:
                (context, state) => NoTransitionPage<void>(
                  key: state.pageKey,
                  child: const CartPage(),
                ),
          ),
          GoRoute(
            path: '/profile',
            name: profileRoute,
            pageBuilder:
                (context, state) => NoTransitionPage<void>(
                  key: state.pageKey,
                  child: const ProfilePage(),
                ),
            routes: [
              GoRoute(
                path: 'in-app-purchase',
                name: inAppPurchaseRoute,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const InAppPurchasePage(),
              ),
              GoRoute(
                path: 'theme-settings',
                name: themeSettingsRoute,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const ThemeSettingsPage(),
              ),
              GoRoute(
                path: 'coin-history',
                name: coinHistoryRoute,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const CoinHistoryPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
