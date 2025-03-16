class AppHelpers {
  AppHelpers._internal();
  static final AppHelpers _instance = AppHelpers._internal();
  static AppHelpers get instance => _instance;

  String envUrlDebug = "https://desarrollo.masuno.pe/boost/api/public/api";
  String envUrlProd = "https://servicios.boostapps.net/api";

  final String regexMail =
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
}
