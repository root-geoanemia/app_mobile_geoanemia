import 'package:geo_anemia/app/data/connections/welcome_connections.dart';
import 'package:get/get.dart';

class WelcomeController extends GetxController {
  late WelcomeConnections _welcomeConnections;
  WelcomeConnections get welcomeConnections => _welcomeConnections;

  @override
  void onInit() {
    super.onInit();
    _welcomeConnections = WelcomeConnections();
  }

  @override
  void onReady() {
    super.onReady();

    Future.delayed(const Duration(seconds: 3), () {
      tapToMain();
    });
  }

  void tapToNewMain() {
    _welcomeConnections.goToNewMain();
    update();
  }

  void tapToMain() {
    _welcomeConnections.goToMain();
    update();
  }
}
