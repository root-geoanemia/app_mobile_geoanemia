import 'package:geo_anemia/app/data/connections/pre_login_connections.dart';
import 'package:get/get.dart';

class PreLoginController extends GetxController {
  late PreLoginConnections _preLoginConnections;
  PreLoginConnections get preLoginConnections => _preLoginConnections;

  @override
  void onInit() {
    super.onInit();
    _preLoginConnections = PreLoginConnections();
  }

  void tapToLoginUser() {
    _preLoginConnections.goToLoginUser();
    update();
  }

  void tapToWelcome() {
    _preLoginConnections.goToWelcome();
    update();
  }
}
