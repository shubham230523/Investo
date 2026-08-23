import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stockx/core/theme/app_theme.dart';
import 'package:stockx/core/storage/storage_service.dart';
import 'package:stockx/app/providers/startup_provider.dart';
import 'package:stockx/app/providers/stock_provider.dart';
import 'package:stockx/app/providers/news_provider.dart';
import 'package:stockx/app/providers/ipo_provider.dart';
import 'package:stockx/app/providers/mutual_fund_provider.dart';
import 'package:stockx/app/providers/watchlist_provider.dart';
import 'package:stockx/app/providers/notification_provider.dart';
import 'package:stockx/app/providers/auth_provider.dart';
import 'package:stockx/models/stock.dart';
import 'package:stockx/models/market_index.dart';
import 'package:stockx/models/user.dart';
import 'package:stockx/services/watchlist_repository.dart';
import 'package:stockx/models/watchlist.dart';
import 'package:stockx/services/notification_repository.dart';
import 'package:stockx/models/notification.dart';
import 'package:stockx/services/auth_repository.dart';

class MockStorageService implements StorageService {
  final Map<String, dynamic> _data = {};

  @override
  Future<void> init() async {}

  @override
  bool getBool(String key, {bool defaultValue = false}) => _data[key] ?? defaultValue;

  @override
  String? getString(String key) => _data[key];

  @override
  List<String> getStringList(String key, {List<String> defaultValue = const []}) => _data[key] ?? defaultValue;

  @override
  Future<void> setBool(String key, bool value) async => _data[key] = value;

  @override
  Future<void> setString(String key, String value) async => _data[key] = value;

  @override
  Future<void> setStringList(String key, List<String> value) async => _data[key] = value;
}

class DummyWatchlistRepository implements WatchlistRepository {
  @override
  Future<List<Watchlist>> getWatchlists() async => [];
  @override
  Future<void> saveWatchlists(List<Watchlist> watchlists) async {}
}

class DummyNotificationRepository implements NotificationRepository {
  @override
  Future<List<AppNotification>> getNotifications() async => [];
  @override
  Future<void> saveNotifications(List<AppNotification> notifications) async {}
}

class DummyAuthRepository implements AuthRepository {
  @override
  Future<User?> getCurrentUser() async => null;
  @override
  Future<bool> isLoggedIn() async => false;
  @override
  Future<bool> isOnboardingComplete() async => true;
  @override
  Future<User?> login(String email, String password) async => null;
  @override
  Future<void> logout() async {}
  @override
  Future<User?> register(String name, String email, String password) async => null;
  @override
  Future<void> setOnboardingComplete() async {}
}

class MockAuthNotifier extends AuthNotifier {
  final User? initialUser;
  MockAuthNotifier({this.initialUser}) : super(DummyAuthRepository()) {
    state = AsyncValue.data(initialUser);
  }
  @override
  Future<void> checkAuthStatus() async {}
}

final List<Stock> testStocks = [
  const Stock(
    symbol: 'TCS',
    name: 'Tata Consultancy Services',
    sector: 'IT',
    description: 'Tech Giant',
    currentPrice: 3800,
    change: 50,
    changePercentage: 1.5,
    marketCap: 1000000,
    peRatio: 30,
    pbRatio: 10,
    eps: 100,
    dividendYield: 1,
    roe: 20,
    roce: 25,
    debtToEquity: 0.1,
    volume: 1000000,
    high52Week: 4000,
    low52Week: 3000,
    faceValue: 1,
    openPrice: 3750,
    highPrice: 3820,
    lowPrice: 3740,
    prevClosePrice: 3750,
    priceHistory: [],
  ),
];

Widget wrapWithMaterial(Widget child, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: [
      storageServiceProvider.overrideWithValue(MockStorageService()),
      startupProvider.overrideWith((ref) => Future.value(null)),
      stocksProvider.overrideWith((ref) => Stream.value(testStocks)),
      stocksListProvider.overrideWith((ref) => Future.value(testStocks)),
      indicesProvider.overrideWith((ref) => Future.value(<MarketIndex>[])),
      newsListProvider.overrideWith((ref) => Future.value([])),
      ipoListProvider.overrideWith((ref) => Future.value([])),
      mutualFundListProvider.overrideWith((ref) => Future.value([])),
      watchlistRepositoryProvider.overrideWithValue(DummyWatchlistRepository()),
      notificationRepositoryProvider.overrideWithValue(DummyNotificationRepository()),
      ...overrides,
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: Scaffold(body: child),
    ),
  );
}
