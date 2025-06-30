import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class NewWelcomeConnections {
  late final NewWelcomePage _newWelcomePage;
  NewWelcomePage get newWelcomePage => _newWelcomePage;

  NewWelcomeConnections() {
    _newWelcomePage = Get.find<NewWelcomePage>();
  }

  void goToWelcome() {
    Get.toNamed(AppRoutes.instance.welcome);
  }

  void goToNotifications() {
    Get.toNamed(AppRoutes.instance.notifications);
  }
}
