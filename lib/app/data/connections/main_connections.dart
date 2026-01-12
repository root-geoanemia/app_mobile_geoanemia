import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/main/widgets/main_sign_off.dart';
import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class MainConnections {
  late final MainPage _mainPage;
  MainPage get mainPage => _mainPage;

  String typeAccess = Get.arguments;

  MainConnections() {
    _mainPage = Get.find<MainPage>();
  }

  void goToWelcome() {
    Get.until((route) => Get.currentRoute == AppRoutes.instance.preLogin);
  }

  void goToAllInfoVideos() {
    Get.toNamed(AppRoutes.instance.infoVideos);
  }

  void goToCalendar() {
    Get.toNamed(AppRoutes.instance.calendar);
  }

  void goToRecipes() {
    Get.toNamed(AppRoutes.instance.infoRecipes);
  }

  void goToProfile() {
    Get.toNamed(AppRoutes.instance.profile);
  }

  void goToPsychologicalSurvey() {
    Get.toNamed(AppRoutes.instance.phychologicalSurvival);
  }

  void goToListSurveys() {
    Get.toNamed(AppRoutes.instance.listSurveys);
  }

  void goToDownload() {
    Get.toNamed(AppRoutes.instance.listDownload);
  }

  void goToSignOffDialog() {
    Get.dialog(barrierDismissible: false, const Center(child: MainSignOff()));
  }

  void tapSignOff() async {
    //Prefs.remove(AppHelpers.instance.rememberMe);
    Get.offAllNamed(AppRoutes.instance.splash);
  }
}
