import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../features/products/presentation/pages/products_page.dart';
import '../../../features/products/presentation/pages/product_details_page.dart';
import '../../../features/cart/presentation/pages/cart_page.dart';
import '../../../features/profile/presentation/pages/profile_page.dart';
import '../../../features/profile/presentation/pages/theme_settings_page.dart';
import '../../../features/in_app_purchase/presentation/pages/in_app_purchase_page.dart';
import '../../../features/profile/presentation/pages/coin_history_page.dart';
import '../widgets/shell_scaffold.dart';

class AppRouter {
  static const String productsRoute = 'products';
  static const String productDetailsRoute = 'product-details';
  static const String cartRoute = 'cart';
  static const String profileRoute = 'profile';
  static const String inAppPurchaseRoute = 'in-app-purchase';
  static const String themeSettingsRoute = 'theme-settings';
  static const String coinHistoryRoute = 'coin-history';

  static final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/products',
    debugLogDiagnostics: true,
    routes: [
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) => ShellScaffold(child: child),
        routes: [
          GoRoute(
            path: '/products',
            name: productsRoute,
            pageBuilder: (context, state) => NoTransitionPage<void>(key: state.pageKey, child: const ProductsPage()),
            routes: [GoRoute(path: ':id', name: productDetailsRoute, builder: (context, state) => ProductDetailsPage(productId: state.pathParameters['id']!))],
          ),
          GoRoute(path: '/cart', name: cartRoute, pageBuilder: (context, state) => NoTransitionPage<void>(key: state.pageKey, child: const CartPage())),
          GoRoute(
            path: '/profile',
            name: profileRoute,
            pageBuilder: (context, state) => NoTransitionPage<void>(key: state.pageKey, child: const ProfilePage()),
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
