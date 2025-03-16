class AppRoutes {
  AppRoutes._internal();
  static final AppRoutes _instance = AppRoutes._internal();
  static AppRoutes get instance => _instance;

  final splash = '/splash';
  final login = '/login';
  final preLogin = '/prelogin';
}
