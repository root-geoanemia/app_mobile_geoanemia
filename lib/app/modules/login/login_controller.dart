import 'package:geo_anemia/app/data/connections/login_connections.dart';
import 'package:get/get.dart';

class LoginController extends GetxController {
  late LoginConnections _loginConnections;
  LoginConnections get loginConnections => _loginConnections;

  @override
  void onInit() {
    super.onInit();
    _loginConnections = LoginConnections();
  }

  void tapViewPassw() {
    _loginConnections.tapVisiblePass();
    update();
  }

  void validateName(String value) {
    _loginConnections.validateName(value);
    update();
  }

  void validatePassword(String value) {
    _loginConnections.validatePassword(value);
    update();
  }

  void tapToWelcome() {
    _loginConnections.goToWelcome();
    update();
  }

  void setToLogin(){
    _loginConnections.setLogin();
    update();
  }
}
