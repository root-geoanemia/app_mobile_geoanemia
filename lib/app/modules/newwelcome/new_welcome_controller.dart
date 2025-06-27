import 'package:geo_anemia/app/data/connections/new_welcome_connections.dart';
import 'package:get/get.dart';

class NewWelcomeController extends GetxController {
  late NewWelcomeConnections _newWelcomeConnections;
  NewWelcomeConnections get newWelcomeConnections => _newWelcomeConnections;

  @override
  void onInit() {
    super.onInit();
    _newWelcomeConnections = NewWelcomeConnections();
  }

  void tapToNewMain() {
    _newWelcomeConnections.goToNewMain();
    update();
  }

  void tapToNotifications() {
    _newWelcomeConnections.goToNotifications();
    update();
  }
}
