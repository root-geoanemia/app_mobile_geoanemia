import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class WelcomeConnections {
  late final WelcomePage _welcomePage;
  WelcomePage get welcomePage => _welcomePage;

  String typeAccess = Get.arguments;

  WelcomeConnections() {
    _welcomePage = Get.find<WelcomePage>();
  }

  void goToNewMain() {
    Get.toNamed(AppRoutes.instance.newMain);
  }

  void goToMain() {
    Get.toNamed(AppRoutes.instance.main, arguments: typeAccess);
  }
}
