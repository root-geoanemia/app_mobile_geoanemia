import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:get/get.dart';

import '../../util/exports.dart';

class SplashConnections {
  late final SplashPage _splashPage;
  SplashPage get splashPage => _splashPage;

  SplashConnections(this._splashPage);

  Future<void> delay() async {
    await Future.delayed(const Duration(seconds: 3), () {
      Get.offAllNamed(AppRoutes.instance.newWelcome);
    });
  }
}
