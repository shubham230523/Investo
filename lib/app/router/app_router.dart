import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/main_shell/main_shell.dart';
import '../../features/home/home_screen.dart';
import '../../features/markets/markets_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/portfolio/portfolio_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/price_alerts_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/watchlist/watchlist_screen.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/orders/order_details_screen.dart';
import '../../features/transactions/transactions_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/markets/news_details_screen.dart';
import '../../features/markets/ipo_list_screen.dart';
import '../../features/markets/ipo_details_screen.dart';
import '../../features/markets/mutual_fund_list_screen.dart';
import '../../features/markets/mutual_fund_details_screen.dart';
import '../../features/stock_details/stock_details_screen.dart';
import '../../features/stock_details/buy_stock_screen.dart';
import '../../features/stock_details/sell_stock_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    navigatorKey: _rootNavigatorKey,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/markets',
                builder: (context, state) => const MarketsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/search',
                builder: (context, state) => const SearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/portfolio',
                builder: (context, state) => const PortfolioScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'settings',
                    builder: (context, state) => const SettingsScreen(),
                  ),
                  GoRoute(
                    path: 'watchlist',
                    builder: (context, state) => const WatchlistScreen(),
                  ),
                  GoRoute(
                    path: 'orders',
                    builder: (context, state) => const OrdersScreen(),
                  ),
                  GoRoute(
                    path: 'transactions',
                    builder: (context, state) => const TransactionsScreen(),
                  ),
                  GoRoute(
                    path: 'notifications',
                    builder: (context, state) => const NotificationsScreen(),
                  ),
                  GoRoute(
                    path: 'alerts',
                    builder: (context, state) => const PriceAlertsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/stock/:symbol',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final symbol = state.pathParameters['symbol'] ?? '';
          return StockDetailsScreen(stockSymbol: symbol);
        },
      ),
      GoRoute(
        path: '/orders/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return OrderDetailsScreen(orderId: id);
        },
      ),
      GoRoute(
        path: '/buy/:symbol',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final symbol = state.pathParameters['symbol'] ?? '';
          return BuyStockScreen(stockSymbol: symbol);
        },
      ),
      GoRoute(
        path: '/sell/:symbol',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final symbol = state.pathParameters['symbol'] ?? '';
          return SellStockScreen(stockSymbol: symbol);
        },
      ),
      GoRoute(
        path: '/news/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return NewsDetailsScreen(newsId: id);
        },
      ),
      GoRoute(
        path: '/ipo',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const IPOListScreen(),
      ),
      GoRoute(
        path: '/ipo/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return IPODetailsScreen(ipoId: id);
        },
      ),
      GoRoute(
        path: '/mutual-funds',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MutualFundListScreen(),
      ),
      GoRoute(
        path: '/mutual-fund/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return MutualFundDetailsScreen(fundId: id);
        },
      ),
    ],
  );
});
