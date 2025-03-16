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
  ];
}
