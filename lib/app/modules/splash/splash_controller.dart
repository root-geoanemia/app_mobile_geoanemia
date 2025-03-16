import 'package:get/get.dart';

import '../../data/connections/splash_connections.dart';
import '../../util/exports.dart';

class SplashController extends GetxController {
  late SplashPage splashPage;
  late SplashConnections _splash;
  SplashConnections get splash => _splash;

  @override
  void onReady() async {
    super.onReady();
    _splash = SplashConnections(splashPage);
    delay();
  }

  Future<void> delay() async {
    await _splash.delay();
    update();
  }
}
