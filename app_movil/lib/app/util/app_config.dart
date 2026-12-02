import 'enums.dart';

class AppConfig {
  AppConfig._internal();
  static final AppConfig _instance = AppConfig._internal();
  static AppConfig get instance => _instance;

  late String _networkUrl;
  bool _debugMode = true;
  Environment _environment = Environment.dev;

  String get networkUrl => _networkUrl;
  bool get debugMode => _debugMode;
  Environment get enviroment => _environment;

  void init(
      {required String apiHost,
      bool debugMode = false,
      required Environment env}) {
    _networkUrl = apiHost;
    _debugMode = debugMode;
    _environment = env;
  }
}
