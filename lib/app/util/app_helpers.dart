class AppHelpers {
  AppHelpers._internal();
  static final AppHelpers _instance = AppHelpers._internal();
  static AppHelpers get instance => _instance;

  String envUrlDebug = "http://localhost:8000";
  String envUrlProd = "http://54.144.216.202";
  final String tokenKeyPrefs = "token";
  int currentTabIndex = 0;

  final String regexMail =
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
}
