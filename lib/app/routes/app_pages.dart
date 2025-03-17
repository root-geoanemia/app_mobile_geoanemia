import 'package:get/get.dart';

import '../util/exports.dart';
import 'app_routes.dart';

class AppPages {
  static final List<GetPage> pages = [
    GetPage(
      name: AppRoutes.instance.splash,
      page: () => const SplashPage(),
      binding: SplashBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.login,
      page: () {
        const lp = LoginPage();
        Get.put<LoginPage>(lp);
        return lp;
      },
      binding: LoginBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.preLogin,
      page: () {
        const plp = PreLoginPage();
        Get.put<PreLoginPage>(plp);
        return plp;
      },
      binding: PreLoginBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.welcome,
      page: () {
        const wp = WelcomePage();
        Get.put<WelcomePage>(wp);
        return wp;
      },
      binding: WelcomeBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.main,
      page: () {
        const mp = MainPage();
        Get.put<MainPage>(mp);
        return mp;
      },
      binding: MainBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.infoVideos,
      page: () {
        const ivp = InfoVideosPage();
        Get.put<InfoVideosPage>(ivp);
        return ivp;
      },
      binding: InfoVideosBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.profile,
      page: () {
        const pp = ProfilePage();
        Get.put<ProfilePage>(pp);
        return pp;
      },
      binding: ProfileBinding(),
    ),
  ];
}
