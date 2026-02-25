import 'package:geo_anemia/app/data/connections/login_admin_connections.dart';

import 'package:get/get.dart';

class LoginAdminController extends GetxController {
  late LoginAdminConnections _loginAdminConnections;
  LoginAdminConnections get loginAdminConnections => _loginAdminConnections;

  @override
  void onInit() {
    super.onInit();
    _loginAdminConnections = LoginAdminConnections();
  }

  void tapViewPassw() {
    _loginAdminConnections.tapVisiblePass();
    update();
  }

  void validateName(String value) {
    _loginAdminConnections.validateName(value);
    update();
  }

  void validatePassword(String value) {
    _loginAdminConnections.validatePassword(value);
    update();
  }

  void tapToWelcome() {
    _loginAdminConnections.goToWelcome();
    update();
  }

  void setToLoginAdmin() {
    _loginAdminConnections.setLoginAdmin();
    update();
  }
}
