

import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/main/widgets/main_sign_off.dart';
import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class MainConnections {
  late final MainPage _mainPage;
  MainPage get mainPage => _mainPage;

  MainConnections() {
    _mainPage = Get.find<MainPage>();
  }

  void goToWelcome() {
    Get.until((route) => route.settings.name == AppRoutes.instance.welcome);
  }

  void goToInfoVideos() {
    Get.toNamed(AppRoutes.instance.infoVideos);
  }

  void goToProfile() {
    Get.toNamed(AppRoutes.instance.profile);
  }

  void goToSignOffDialog() {
    Get.dialog(barrierDismissible: false, const Center(child: MainSignOff()));
  }

  void tapSignOff() async {
    //Prefs.remove(AppHelpers.instance.rememberMe);
    Get.offAllNamed(AppRoutes.instance.splash);
  }

  
}
