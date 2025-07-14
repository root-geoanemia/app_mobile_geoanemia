import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class PreLoginConnections {
  late final PreLoginPage _preLoginPage;
  PreLoginPage get preLoginPage => _preLoginPage;

  PreLoginConnections() {
    _preLoginPage = Get.find<PreLoginPage>();
  }

  void goToLoginUser() {
    Get.toNamed(AppRoutes.instance.login);
  }

  void goToWelcome() {
    Get.toNamed(AppRoutes.instance.welcome, arguments: "PATIENT");
  }
}
