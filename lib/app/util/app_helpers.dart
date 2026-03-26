class AppHelpers {
  AppHelpers._internal();
  static final AppHelpers _instance = AppHelpers._internal();
  static AppHelpers get instance => _instance;

  String envUrlDebug = "http://localhost:8000";
  String envUrlPreProd = "http://54.90.138.78";
  String envUrlProd = "https://service.back.geoanemia.com";
  final String tokenKeyPrefs = "token";
  int currentTabIndex = 0;

  final String regexMail =
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
}
